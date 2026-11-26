import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../data/services/api_service.dart';
import '../../domain/models/advisor_route.dart';

/// Lo que el rutero debe hacer al volver de [RouteCheckInScreen].
class RouteCheckInResult {
  const RouteCheckInResult.visited({
    required DateTime this.visitedAt,
    this.checkInId,
    this.distanceM,
    this.alreadyRegistered = false,
  }) : reloadRoute = alreadyRegistered;

  /// La API rechazó el conjunto o la asignación: la ruta cambió en el
  /// servidor y hay que volver a descargarla.
  const RouteCheckInResult.reload()
    : visitedAt = null,
      checkInId = null,
      distanceM = null,
      alreadyRegistered = false,
      reloadRoute = true;

  /// Momento del check-in (UTC). Null si no se registró.
  final DateTime? visitedAt;
  final int? checkInId;

  /// Distancia informativa entre el teléfono y el conjunto. 0 = el conjunto
  /// no tiene coordenadas cargadas.
  final int? distanceM;

  /// 409: ya había check-in de hoy (p. ej. un reintento tras perder la
  /// respuesta). Cuenta como éxito.
  final bool alreadyRegistered;
  final bool reloadRoute;

  bool get visited => visitedAt != null;
}

/// Marca como visitado un conjunto de la ruta de hoy (`POST
/// /scheduling/check-ins`).
///
/// La foto es obligatoria y solo se toma con la cámara. Las coordenadas se
/// leen al tocar "Marcar visita", no al abrir la pantalla, para que
/// correspondan al momento del registro.
class RouteCheckInScreen extends StatefulWidget {
  const RouteCheckInScreen({
    super.key,
    required this.route,
    required this.complex,
  });

  final AdvisorRoute route;
  final RouteComplex complex;

  @override
  State<RouteCheckInScreen> createState() => _RouteCheckInScreenState();
}

enum _Step { idle, locating, sending }

class _RouteCheckInScreenState extends State<RouteCheckInScreen> {
  /// Límite de `notes` en la API. Nombre y celular del portero viajan dentro
  /// de las observaciones, así que el campo libre se recorta para que el
  /// total nunca lo pase.
  static const _notesLimit = 1000;
  static const _doormanNameMax = 80;
  static const _doormanPhoneMax = 10;
  static const _observationsMax = 850;

  /// La API rechaza fotos de más de 10 MB (413).
  static const _maxPhotoBytes = 10 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _doormanNameController = TextEditingController();
  final _doormanPhoneController = TextEditingController();
  final _observationsController = TextEditingController();
  final _picker = ImagePicker();

  Uint8List? _photoBytes;
  String? _photoFileName;
  String? _photoMimeType;
  bool _takingPhoto = false;
  _Step _step = _Step.idle;

  bool get _busy => _step != _Step.idle;

  @override
  void dispose() {
    _doormanNameController.dispose();
    _doormanPhoneController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Foto
  // ---------------------------------------------------------------------------

  Future<void> _takePhoto() async {
    if (_takingPhoto || _busy) return;
    final camera = await Permission.camera.request();
    if (!camera.isGranted) {
      _showMessage(
        camera.isPermanentlyDenied
            ? 'El permiso de cámara está bloqueado. Habilítalo en '
                  'Configuración > Permisos.'
            : 'Debes permitir el uso de la cámara para tomar la foto.',
      );
      return;
    }

    setState(() => _takingPhoto = true);
    try {
      // Redimensionada a 1600 px y comprimida en JPEG, como recomienda la API:
      // sube rápido con datos móviles y nunca llega al límite de 10 MB.
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _showMessage('La foto quedó vacía. Tómala de nuevo.');
        return;
      }
      if (bytes.length > _maxPhotoBytes) {
        _showMessage('La foto es demasiado pesada. Tómala de nuevo.');
        return;
      }
      final mime = _mimeTypeFor(file.name);
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoMimeType = mime;
        _photoFileName =
            'checkin_${widget.complex.complexId}_'
            '${DateTime.now().millisecondsSinceEpoch}.${_extensionFor(mime)}';
      });
    } catch (e) {
      debugPrint('⚠️ Error tomando la foto del check-in: $e');
      _showMessage('No se pudo abrir la cámara.');
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  /// La API rechaza `application/octet-stream`: el tipo se deduce de la
  /// extensión. Con `imageQuality` el picker entrega JPEG.
  static String _mimeTypeFor(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'heif':
        return 'image/heif';
      default:
        return 'image/jpeg';
    }
  }

  static String _extensionFor(String mime) =>
      mime == 'image/jpeg' ? 'jpg' : mime.split('/').last;

  // ---------------------------------------------------------------------------
  // Ubicación
  // ---------------------------------------------------------------------------

  /// Posición actual, o null (ya avisada al asesor) si no se pudo obtener.
  Future<Position?> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await _askToEnableGps();
      return null;
    }
    final permission = await Permission.locationWhenInUse.request();
    if (!permission.isGranted && !permission.isLimited) {
      _showMessage(
        permission.isPermanentlyDenied
            ? 'El permiso de ubicación está bloqueado. Habilítalo en '
                  'Configuración > Permisos.'
            : 'Debes permitir el acceso a la ubicación para marcar la visita.',
      );
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      // Sin señal GPS (p. ej. bajo techo): la última posición conocida es
      // mejor que no poder registrar la visita. `accuracy_m` refleja su
      // calidad y la distancia es solo informativa.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) {
        _showMessage(
          'No se pudo obtener tu ubicación. Sal a un lugar '
          'despejado e intenta de nuevo.',
        );
      }
      return last;
    } catch (e) {
      debugPrint('⚠️ Error obteniendo la ubicación del check-in: $e');
      _showMessage('No se pudo obtener tu ubicación. Intenta de nuevo.');
      return null;
    }
  }

  Future<void> _askToEnableGps() async {
    if (!mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubicación desactivada'),
        content: const Text(
          'Activa la ubicación (GPS) del teléfono para marcar la visita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Activar'),
          ),
        ],
      ),
    );
    if (open == true) await Geolocator.openLocationSettings();
  }

  // ---------------------------------------------------------------------------
  // Envío
  // ---------------------------------------------------------------------------

  /// Nombre y celular del portero no tienen campo propio en la API: viajan
  /// en `notes`, una línea por dato.
  String? _composeNotes() {
    final name = _doormanNameController.text.trim();
    final phone = _doormanPhoneController.text.trim();
    final observations = _observationsController.text.trim();
    final notes = [
      if (name.isNotEmpty) 'Portero: $name',
      if (phone.isNotEmpty) 'Celular portero: $phone',
      if (observations.isNotEmpty) 'Observaciones: $observations',
    ].join('\n');
    if (notes.isEmpty) return null;
    return notes.length <= _notesLimit
        ? notes
        : notes.substring(0, _notesLimit);
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final photo = _photoBytes;
    if (photo == null) {
      _showMessage('La foto es obligatoria. Toca "Tomar foto".');
      return;
    }

    setState(() => _step = _Step.locating);
    final position = await _currentPosition();
    if (!mounted) return;
    if (position == null) {
      setState(() => _step = _Step.idle);
      return;
    }

    setState(() => _step = _Step.sending);
    try {
      final data = await ApiService.createCheckIn(
        assignmentId: widget.route.assignmentId!,
        complexId: widget.complex.complexId!,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyM: position.accuracy > 0 ? position.accuracy : null,
        notes: _composeNotes(),
        photoBytes: photo,
        photoFileName: _photoFileName!,
        photoMimeType: _photoMimeType!,
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        RouteCheckInResult.visited(
          visitedAt:
              DateTime.tryParse(
                data['visited_at']?.toString() ?? '',
              )?.toUtc() ??
              DateTime.now().toUtc(),
          checkInId: (data['id'] as num?)?.toInt(),
          distanceM: (data['distance_m'] as num?)?.round(),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _step = _Step.idle);
      await _handleApiError(e);
    } catch (e) {
      debugPrint('⚠️ Error registrando el check-in: $e');
      if (!mounted) return;
      setState(() => _step = _Step.idle);
      _showMessage('No se pudo registrar la visita. Intenta de nuevo.');
    }
  }

  Future<void> _handleApiError(DioException e) async {
    final status = e.response?.statusCode;
    final detail = _detailOf(e.response?.data);
    debugPrint('⚠️ Check-in rechazado: $status $detail');

    switch (status) {
      case 409:
        // Ya quedó registrado (p. ej. un reintento tras perder la respuesta).
        Navigator.pop(
          context,
          RouteCheckInResult.visited(
            visitedAt: DateTime.now().toUtc(),
            alreadyRegistered: true,
          ),
        );
      case 400:
        if (detail != null && detail.toLowerCase().contains('foto')) {
          setState(_clearPhoto);
          await _showDialog('Foto no válida', '$detail\n\nTómala de nuevo.');
          return;
        }
        await _showDialog(
          'No se pudo marcar la visita',
          detail ?? 'La API rechazó el registro.',
        );
        if (mounted) Navigator.pop(context, const RouteCheckInResult.reload());
      case 404:
        await _showDialog(
          'Ruta no disponible',
          detail ?? 'Esta asignación ya no está disponible.',
        );
        if (mounted) Navigator.pop(context, const RouteCheckInResult.reload());
      case 413:
        setState(_clearPhoto);
        await _showDialog(
          'Foto demasiado pesada',
          'La foto supera el tamaño permitido. Tómala de nuevo.',
        );
      case 401:
        _showMessage('Tu sesión expiró. Vuelve a iniciar sesión.');
      case 422:
        await _showDialog(
          'Error de datos',
          'No se pudo registrar la visita por un error en los datos '
              'enviados. Avísale a soporte.'
              '${detail == null ? '' : '\n\n$detail'}',
        );
      case 503:
        await _showDialog(
          'Error del servidor',
          detail ??
              'El servidor no puede guardar fotos en este momento. '
                  'Avísale a soporte.',
        );
      case null:
        // Sin respuesta: reintentar es seguro, la API responde 409 si el
        // primer envío sí se guardó.
        _showMessage(
          'No se pudo enviar por falta de conexión. Intenta de '
          'nuevo: si ya se había registrado, no se duplica.',
        );
      default:
        _showMessage(detail ?? 'No se pudo registrar la visita.');
    }
  }

  void _clearPhoto() {
    _photoBytes = null;
    _photoFileName = null;
    _photoMimeType = null;
  }

  /// `detail` es texto en los errores de la API, pero una lista en los 422
  /// de validación de FastAPI.
  static String? _detailOf(Object? data) {
    if (data is! Map) return null;
    final detail = data['detail'];
    if (detail is String && detail.trim().isNotEmpty) return detail.trim();
    if (detail is List) {
      final messages = detail
          .whereType<Map>()
          .map((d) => d['msg']?.toString())
          .whereType<String>();
      if (messages.isNotEmpty) return messages.join('\n');
    }
    return null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showDialog(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Mientras se envía no se sale: el asesor no sabría si quedó registrado.
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Marcar visita')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _buildComplexHeader(),
                const SizedBox(height: 20),
                _buildPhotoSection(),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _doormanNameController,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: _doormanNameMax,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del portero (opcional)',
                    prefixIcon: Icon(Icons.person_outline),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _doormanPhoneController,
                  enabled: !_busy,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  maxLength: _doormanPhoneMax,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Celular del portero (opcional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                    counterText: '',
                  ),
                  validator: (value) {
                    final phone = value?.trim() ?? '';
                    if (phone.isEmpty || phone.length == 10) return null;
                    return 'El celular debe tener 10 dígitos';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _observationsController,
                  enabled: !_busy,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: _observationsMax,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones (opcional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Al marcar la visita se registra la ubicación actual del '
                  'teléfono. Una vez marcada no se puede editar.',
                  style: TextStyle(fontSize: 12, color: AppColors.textColor2),
                ),
                const SizedBox(height: 16),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComplexHeader() {
    final complex = widget.complex;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.apartment, color: AppColors.primaryColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                complex.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              if (complex.address != null) ...[
                const SizedBox(height: 2),
                Text(
                  complex.address!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textColor2,
                  ),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                widget.route.name,
                style: const TextStyle(fontSize: 12, color: AppColors.info),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoSection() {
    final photo = _photoBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Foto de la visita',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(width: 6),
            Text(
              '(obligatoria)',
              style: TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: photo == null
                ? Material(
                    color: AppColors.backgroundLevel2,
                    child: InkWell(
                      onTap: _busy ? null : _takePhoto,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: _takingPhoto
                              ? const CircularProgressIndicator()
                              : const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.photo_camera_outlined,
                                      size: 44,
                                      color: AppColors.primaryColor,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Tomar foto',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  )
                : Image.memory(photo, fit: BoxFit.cover),
          ),
        ),
        if (photo != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _busy || _takingPhoto ? null : _takePhoto,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Tomar otra'),
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final label = switch (_step) {
      _Step.idle => 'Marcar visita',
      _Step.locating => 'Obteniendo ubicación…',
      _Step.sending => 'Enviando…',
    };
    return SizedBox(
      height: 50,
      child: FilledButton.icon(
        onPressed: _busy || _takingPhoto ? null : _submit,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.pureWhite,
                ),
              )
            : const Icon(Icons.check_circle_outline),
        label: Text(label),
      ),
    );
  }
}
