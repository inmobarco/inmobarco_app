import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/inspection_signoff.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/inspection_consent_service.dart';
import '../../data/services/inspection_media_service.dart';
import '../../domain/models/inspection_signer.dart';
import '../providers/inspection_provider.dart';
import 'inspection_signature_pad_screen.dart';

/// Toma la foto del firmante con la cámara frontal. Retorna la ruta del
/// archivo temporal, o null si se cancela.
typedef InspectionSignerPhotoPicker = Future<String?> Function();

/// Cierre de un inventario finalizado: el firmante lee la autorización, se
/// escriben sus datos, firma y, si acepta, se le toma una foto. O se indica
/// por qué no firma. Retorna true si se guardó.
///
/// Reglas en `docs/inspections/api_firma.md`.
class InspectionSignoffScreen extends StatefulWidget {
  const InspectionSignoffScreen({
    super.key,
    required this.reportId,
    this.pickPhoto,
  });

  final String reportId;

  /// Para las pruebas; por defecto, `image_picker` con la cámara frontal.
  final InspectionSignerPhotoPicker? pickPhoto;

  @override
  State<InspectionSignoffScreen> createState() =>
      _InspectionSignoffScreenState();
}

class _InspectionSignoffScreenState extends State<InspectionSignoffScreen> {
  late final InspectionProvider _provider;
  late final InspectionConsentService _consents;

  bool _signed = true;

  InspectionConsent? _consent;
  bool _loadingConsent = true;
  bool _consentAccepted = false;

  final _name = TextEditingController();
  final _document = TextEditingController();
  final _phone = TextEditingController();
  final _company = TextEditingController();
  final _nit = TextEditingController();
  final _notes = TextEditingController();
  InspectionDocumentType? _documentType = InspectionDocumentType.cc;
  InspectionSignerCapacity? _capacity = InspectionSignerCapacity.tenant;

  /// Errores por campo; se muestran después del primer "Guardar".
  Map<InspectionSignerField, String> _errors = const {};

  Uint8List? _signature;
  bool _photoAllowed = false;

  /// Foto temporal de la cámara, hasta guardarla o descartarla.
  String? _photoPath;

  InspectionUnsignedReason? _reason;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _provider = context.read<InspectionProvider>();
    _consents = context.read<InspectionConsentService>();
    _prefill();
    _loadConsent();
  }

  @override
  void dispose() {
    _discardPhoto();
    for (final c in [_name, _document, _phone, _company, _nit, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Al cambiar una firma ya guardada, sus datos vuelven a aparecer (la
  /// firma y la foto no: se toman de nuevo).
  Future<void> _prefill() async {
    final signoff = (await _provider.getSnapshot(widget.reportId))?.signoff;
    if (signoff == null || !mounted) return;
    setState(() {
      if (signoff.fullName == null) {
        _signed = false;
        _reason = InspectionUnsignedReason.fromValue(signoff.unsignedReason);
        _notes.text = signoff.unsignedNotes;
        return;
      }
      _name.text = signoff.fullName!;
      _documentType = InspectionDocumentType.fromValue(signoff.documentType);
      _document.text = signoff.documentNumber ?? '';
      _phone.text = signoff.phone ?? '';
      _capacity = InspectionSignerCapacity.fromValue(signoff.capacity);
      _company.text = signoff.companyName ?? '';
      _nit.text = signoff.companyNit ?? '';
    });
  }

  /// La guardada al momento; luego la vigente del servidor, si hay red.
  Future<void> _loadConsent() async {
    setState(() => _loadingConsent = true);
    final saved = await _consents.current();
    if (mounted && saved != null) setState(() => _consent = saved);
    final fresh = await _consents.refresh();
    if (!mounted) return;
    setState(() {
      // Si el texto cambió, hay que aceptarlo otra vez.
      if (fresh?.version != _consent?.version) _consentAccepted = false;
      _consent = fresh;
      _loadingConsent = false;
    });
  }

  InspectionSignerInput get _signer => InspectionSignerInput(
    fullName: _name.text,
    documentType: _documentType,
    documentNumber: _document.text,
    phone: _phone.text,
    capacity: _capacity,
    companyName: _company.text,
    companyNit: _nit.text,
  );

  Future<void> _sign() async {
    final name = _signer.normalized().fullName;
    final png = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => InspectionSignaturePadScreen(
          signerName: name.isEmpty ? 'Firma del arrendatario' : name,
        ),
      ),
    );
    if (png != null && mounted) setState(() => _signature = png);
  }

  Future<void> _takePhoto() async {
    final pick = widget.pickPhoto ?? _pickWithFrontCamera;
    final path = await pick();
    if (path == null || !mounted) return;
    _discardPhoto();
    setState(() => _photoPath = path);
  }

  static Future<String?> _pickWithFrontCamera() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 95,
    );
    return file?.path;
  }

  void _discardPhoto() {
    final path = _photoPath;
    _photoPath = null;
    if (path == null) return;
    File(path).delete().ignore();
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_signed) {
      await _saveSignature();
    } else {
      await _saveUnsigned();
    }
  }

  Future<void> _saveSignature() async {
    final errors = _signer.errors();
    setState(() => _errors = errors);
    final consent = _consent;
    final problem = errors.isNotEmpty
        ? 'Revisa los datos del firmante.'
        : consent == null
        ? 'Falta el texto de la autorización: conéctate a internet.'
        : !_consentAccepted
        ? 'El firmante debe aceptar la autorización.'
        : _signature == null
        ? 'Falta la firma.'
        : _photoAllowed && _photoPath == null
        ? 'Toma la foto o quita la autorización de la foto.'
        : null;
    if (problem != null) return _showMessage(problem);

    final photoPath = _photoAllowed ? _photoPath : null;
    // El provider borra la foto temporal al terminar.
    if (photoPath != null) _photoPath = null;
    await _run(
      () => _provider.signReport(
        widget.reportId,
        signer: _signer,
        signaturePng: _signature!,
        photoPath: photoPath,
        consentVersion: consent!.version,
      ),
    );
  }

  Future<void> _saveUnsigned() async {
    final reason = _reason;
    if (reason == null) return _showMessage('Elige por qué no firma.');
    await _run(
      () => _provider.markUnsigned(
        widget.reportId,
        reason: reason,
        notes: _notes.text,
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) Navigator.pop(context, true);
      return;
    } on InspectionException catch (e) {
      _showMessage(InspectionProvider.describe(e));
    } on InspectionMediaException catch (e) {
      debugPrint('⚠️ No se pudo guardar la firma: $e');
      _showMessage('No se pudo guardar la imagen. Intenta de nuevo.');
    } catch (e) {
      debugPrint('⚠️ No se pudo guardar la firma: $e');
      _showMessage('No se pudo guardar. Intenta de nuevo.');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firma del inventario')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.draw_outlined),
                  label: Text('Firma'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.person_off_outlined),
                  label: Text('Sin firma'),
                ),
              ],
              selected: {_signed},
              onSelectionChanged: (value) =>
                  setState(() => _signed = value.single),
            ),
            const SizedBox(height: 16),
            if (_signed) ..._buildSigned() else ..._buildUnsigned(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(_signed ? 'Guardar firma' : 'Guardar sin firma'),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSigned() {
    final company = _capacity?.needsCompany ?? false;
    return [
      _buildConsent(),
      const SizedBox(height: 20),
      const _SectionTitle('Datos del firmante'),
      _field(
        _name,
        InspectionSignerField.fullName,
        'Nombre completo',
        maxLength: InspectionSignoffLimits.fullNameMax,
        capitalization: TextCapitalization.words,
      ),
      DropdownButtonFormField<InspectionDocumentType>(
        initialValue: _documentType,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Tipo de documento',
          errorText: _errors[InspectionSignerField.documentType],
        ),
        items: [
          for (final t in InspectionDocumentType.values)
            DropdownMenuItem(value: t, child: Text(t.label)),
        ],
        onChanged: (value) => setState(() => _documentType = value),
      ),
      const SizedBox(height: 12),
      _field(
        _document,
        InspectionSignerField.documentNumber,
        'Número de documento',
        maxLength: 30,
        capitalization: TextCapitalization.characters,
      ),
      _field(
        _phone,
        InspectionSignerField.phone,
        'Teléfono',
        maxLength: 20,
        keyboard: TextInputType.phone,
      ),
      DropdownButtonFormField<InspectionSignerCapacity>(
        initialValue: _capacity,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Firma en calidad de',
          errorText: _errors[InspectionSignerField.capacity],
        ),
        items: [
          for (final c in InspectionSignerCapacity.values)
            DropdownMenuItem(
              value: c,
              child: Text(c.label, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) => setState(() => _capacity = value),
      ),
      const SizedBox(height: 12),
      if (company) ...[
        _field(
          _company,
          InspectionSignerField.companyName,
          'Empresa arrendataria',
          maxLength: InspectionSignoffLimits.companyNameMax,
          capitalization: TextCapitalization.words,
        ),
        _field(
          _nit,
          InspectionSignerField.companyNit,
          'NIT de la empresa',
          maxLength: 14,
          keyboard: TextInputType.phone,
          hint: 'Ej. 900123456-7',
        ),
      ],
      const SizedBox(height: 8),
      const _SectionTitle('Firma'),
      _buildSignature(),
      const SizedBox(height: 20),
      const _SectionTitle('Foto del firmante (opcional)'),
      _buildPhoto(),
    ];
  }

  Widget _field(
    TextEditingController controller,
    InspectionSignerField field,
    String label, {
    required int maxLength,
    TextCapitalization capitalization = TextCapitalization.none,
    TextInputType? keyboard,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: TextField(
      controller: controller,
      maxLength: maxLength,
      textCapitalization: capitalization,
      keyboardType: keyboard,
      onChanged: (_) {
        if (_errors.containsKey(field)) {
          setState(() => _errors = Map.of(_errors)..remove(field));
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: _errors[field],
        counterText: '',
      ),
    ),
  );

  Widget _buildConsent() {
    final consent = _consent;
    if (consent == null) {
      return _Notice(
        icon: Icons.cloud_off_outlined,
        color: AppColors.warning,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _loadingConsent
                  ? 'Cargando el texto de la autorización…'
                  : 'No hay texto de autorización en el teléfono. Conéctate '
                        'a internet para descargarlo, o guarda el inventario '
                        'sin firma.',
            ),
            if (!_loadingConsent)
              TextButton.icon(
                onPressed: _loadConsent,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(maxHeight: 260),
          decoration: BoxDecoration(
            color: AppColors.backgroundLevel1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Scrollbar(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    consent.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final paragraph in consent.body.split('\n\n'))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        paragraph.trim(),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        CheckboxListTile(
          value: _consentAccepted,
          onChanged: (value) =>
              setState(() => _consentAccepted = value ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('El firmante leyó y acepta la autorización'),
        ),
      ],
    );
  }

  Widget _buildSignature() {
    final signature = _signature;
    if (signature == null) {
      return OutlinedButton.icon(
        onPressed: _sign,
        icon: const Icon(Icons.draw_outlined),
        label: const Text('Firmar'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Image.memory(
            signature,
            fit: BoxFit.contain,
            semanticLabel: 'Firma',
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _sign,
            icon: const Icon(Icons.refresh),
            label: const Text('Firmar de nuevo'),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoto() {
    final path = _photoPath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          value: _photoAllowed,
          onChanged: (value) {
            setState(() => _photoAllowed = value);
            if (!value) setState(_discardPhoto);
          },
          contentPadding: EdgeInsets.zero,
          title: const Text('El firmante autoriza que se le tome una foto'),
          subtitle: const Text(
            'Es un dato sensible: solo con su permiso.',
            style: TextStyle(fontSize: 12),
          ),
        ),
        if (_photoAllowed) ...[
          if (path != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(path),
                height: 200,
                fit: BoxFit.cover,
                semanticLabel: 'Foto del firmante',
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 80,
                  child: Center(child: Text('Foto tomada')),
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _takePhoto,
            icon: const Icon(Icons.photo_camera_front_outlined),
            label: Text(path == null ? 'Tomar foto' : 'Tomar otra'),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildUnsigned() => [
    const _SectionTitle('¿Por qué no firma?'),
    RadioGroup<InspectionUnsignedReason>(
      groupValue: _reason,
      onChanged: (value) => setState(() => _reason = value),
      child: Column(
        children: [
          for (final reason in InspectionUnsignedReason.values)
            RadioListTile<InspectionUnsignedReason>(
              value: reason,
              contentPadding: EdgeInsets.zero,
              title: Text(reason.label),
            ),
        ],
      ),
    ),
    const SizedBox(height: 8),
    TextField(
      controller: _notes,
      minLines: 2,
      maxLines: 5,
      maxLength: InspectionSignoffLimits.unsignedNotesMax,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Nota (opcional)',
        hintText: 'Ej. Dijo que lo revisaría con su abogado',
        alignLabelWithHint: true,
      ),
    ),
  ];
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.color, required this.child});

  final IconData icon;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    ),
  );
}
