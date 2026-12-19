import 'package:flutter/foundation.dart';

import '../local/app_database.dart';
import '../local/daos/inspection_consent_dao.dart';
import 'inspection_api_service.dart';

/// Texto de la autorización de datos: la versión guardada en el teléfono y
/// cómo actualizarla. Se guarda para poder firmar sin conexión.
class InspectionConsentService {
  InspectionConsentService(
    this._dao, {
    required Future<InspectionApiService> Function() api,
  }) : _api = api;

  final InspectionConsentDao _dao;
  final Future<InspectionApiService> Function() _api;

  /// La guardada, o null si la app nunca la ha podido traer.
  Future<InspectionConsent?> current() => _dao.current();

  /// Trae la vigente del servidor y la guarda. Sin red o sin sesión se
  /// queda con la que había. Retorna la que quedó.
  Future<InspectionConsent?> refresh() async {
    try {
      final text = await (await _api()).fetchCurrentConsent();
      await _dao.save(
        version: text.version,
        title: text.title,
        body: text.body,
        publishedAt: text.publishedAt,
      );
    } on InspectionApiException catch (e) {
      debugPrint('⚠️ No se pudo actualizar la autorización de datos: $e');
    }
    return _dao.current();
  }
}
