import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/models/apartment.dart';
import '../../domain/models/inspection_property.dart';
import '../providers/property_provider.dart';

/// Abre el selector de inmueble. Null si el asesor canceló.
Future<InspectionPropertySelection?> pickInspectionProperty(
  BuildContext context,
) => Navigator.push<InspectionPropertySelection>(
  context,
  MaterialPageRoute(builder: (_) => const InspectionPropertyPicker()),
);

/// Busca sobre la caché de propiedades de Wasi (funciona sin conexión), con
/// opción de escribir a mano un inmueble que no está en Wasi.
class InspectionPropertyPicker extends StatefulWidget {
  const InspectionPropertyPicker({super.key});

  @override
  State<InspectionPropertyPicker> createState() =>
      _InspectionPropertyPickerState();
}

class _InspectionPropertyPickerState extends State<InspectionPropertyPicker> {
  final _searchController = TextEditingController();
  late final List<({Apartment apartment, String haystack})> _all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _all = [
      for (final a in context.read<PropertyProvider>().cachedProperties)
        (
          apartment: a,
          haystack: _normalize(
            [
              a.reference,
              a.id,
              a.titulo,
              a.direccion,
              a.barrio,
              a.municipio,
            ].join(' '),
          ),
        ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Minúsculas y sin tildes, para que "envigado" encuentre "Envigado" y
  /// "itagui" encuentre "Itagüí".
  static String _normalize(String text) {
    const from = 'áéíóúüñ';
    const to = 'aeiouun';
    final lower = text.toLowerCase();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final i = from.indexOf(char);
      buffer.write(i == -1 ? char : to[i]);
    }
    return buffer.toString();
  }

  List<Apartment> get _results {
    final terms = _normalize(_query).split(RegExp(r'\s+'))
      ..removeWhere((t) => t.isEmpty);
    if (terms.isEmpty) return [for (final e in _all) e.apartment];
    return [
      for (final e in _all)
        if (terms.every(e.haystack.contains)) e.apartment,
    ];
  }

  Future<void> _enterFreeText() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Inmueble fuera de Wasi'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Nombre y dirección',
            hintText: 'Ej. Apartamento Cra 43 #12-34, Envigado',
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Usar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || text == null || text.trim().isEmpty) return;
    Navigator.pop(context, InspectionPropertySelection.freeText(text));
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Elegir inmueble')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar por código, título o dirección',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.edit_note, color: AppColors.primaryColor),
            title: const Text('Escribir el inmueble a mano'),
            subtitle: const Text(
              'Para inmuebles que no están en Wasi',
              style: TextStyle(fontSize: 12),
            ),
            onTap: _enterFreeText,
          ),
          const Divider(height: 1),
          Expanded(
            child: _all.isEmpty
                ? const _EmptyMessage(
                    'No hay propiedades guardadas en el teléfono. Abre la '
                    'pestaña Propiedades con conexión, o escribe el inmueble '
                    'a mano.',
                  )
                : results.isEmpty
                ? const _EmptyMessage(
                    'Ningún inmueble coincide con la búsqueda.',
                  )
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 16),
                    itemBuilder: (context, index) {
                      final a = results[index];
                      return ListTile(
                        title: Text(
                          a.titulo.isEmpty ? 'Sin título' : a.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          [
                            if (a.reference.isNotEmpty) a.reference,
                            if (a.direccion.isNotEmpty) a.direccion,
                            if (a.barrio.isNotEmpty || a.municipio.isNotEmpty)
                              a.ubicacion,
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onTap: () => Navigator.pop(
                          context,
                          InspectionPropertySelection.fromApartment(a),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textColor2),
      ),
    ),
  );
}
