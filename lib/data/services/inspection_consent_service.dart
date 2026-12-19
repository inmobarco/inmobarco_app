import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../local/app_database.dart';
import '../local/daos/inspection_consent_dao.dart';
import 'inspection_api_service.dart';

/// Texto de la autorización de datos: la versión guardada en el teléfono y
/// cómo actualizarla. Se guarda para poder firmar sin conexión.
///
/// Con [startListening] se actualiza solo: al arrancar, cuando el asesor
/// inicia sesión y, mientras el teléfono no tenga ninguna versión, cuando
/// vuelve la red. Así el asesor la tiene antes de salir a un inmueble sin
/// señal.
class InspectionConsentService {
  InspectionConsentService(
    this._dao, {
    required Future<InspectionApiService> Function() api,
    Future<bool> Function()? hasSession,
    Listenable? sessionChanges,
    bool Function()? isLoggedIn,
    Stream<List<ConnectivityResult>>? connectivity,
  }) : _api = api,
       _hasSession = hasSession,
       _sessionChanges = sessionChanges,
       _isLoggedIn = isLoggedIn,
       _connectivity = connectivity;

  final InspectionConsentDao _dao;
  final Future<InspectionApiService> Function() _api;
  final Future<bool> Function()? _hasSession;
  final Listenable? _sessionChanges;
  final bool Function()? _isLoggedIn;
  final Stream<List<ConnectivityResult>>? _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Future<InspectionConsent?>? _inFlight;
  bool _wasLoggedIn = false;

  /// La guardada, o null si la app nunca la ha podido traer.
  Future<InspectionConsent?> current() => _dao.current();

  /// Trae la vigente del servidor y la guarda. Sin red o sin sesión se
  /// queda con la que había. Retorna la que quedó. Si ya hay una en curso,
  /// espera esa.
  Future<InspectionConsent?> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<InspectionConsent?> _refresh() async {
    // Sin tokens la llamada terminaría la sesión: ni se intenta.
    if (_hasSession != null && !await _hasSession()) return _dao.current();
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

  void startListening() {
    if (_connectivitySub != null) return;
    _wasLoggedIn = _isLoggedIn?.call() ?? false;
    _sessionChanges?.addListener(_onSessionChanged);
    _connectivitySub = (_connectivity ?? Connectivity().onConnectivityChanged)
        .listen((results) {
          if (results.any((r) => r != ConnectivityResult.none)) {
            unawaited(_refreshIfMissing());
          }
        });
    unawaited(refresh());
  }

  void stopListening() {
    _sessionChanges?.removeListener(_onSessionChanged);
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }

  /// Solo al pasar de sin sesión a con sesión: la sesión avisa de muchos
  /// cambios que no son un inicio de sesión.
  void _onSessionChanged() {
    final loggedIn = _isLoggedIn?.call() ?? false;
    if (loggedIn && !_wasLoggedIn) unawaited(refresh());
    _wasLoggedIn = loggedIn;
  }

  Future<void> _refreshIfMissing() async {
    if (await _dao.current() == null) await refresh();
  }
}
