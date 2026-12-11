import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/inspection_sender.dart';

/// Cola de envío de inventarios.
///
/// "Enviar" ([requestSend]) pone el inventario en cola y lo intenta ya. Lo
/// que quede en cola se reintenta solo, con WiFi o datos móviles:
/// 1. Al arrancar y cuando cambia la sesión ([sessionChanges]).
/// 2. Cuando vuelve la red.
/// 3. Cada 5 minutos mientras la app está en primer plano, y al volver a
///    ella.
///
/// Los reintentos automáticos respetan [InspectionSender.retryDelays]. Solo
/// se envían los inventarios del asesor de la sesión, de uno en uno.
class InspectionSendProvider extends ChangeNotifier
    with WidgetsBindingObserver {
  InspectionSendProvider({
    required InspectionDao dao,
    required InspectionSender sender,
    required int? Function() advisorId,
    required Future<bool> Function() hasSession,
    Listenable? sessionChanges,
    Stream<List<ConnectivityResult>>? connectivity,
    DateTime Function()? clock,
  }) : _dao = dao,
       _sender = sender,
       _advisorId = advisorId,
       _hasSession = hasSession,
       _sessionChanges = sessionChanges,
       _connectivity = connectivity,
       _clock = clock ?? DateTime.now;

  static const interval = Duration(minutes: 5);

  final InspectionDao _dao;
  final InspectionSender _sender;
  final int? Function() _advisorId;
  final Future<bool> Function() _hasSession;
  final Listenable? _sessionChanges;
  final Stream<List<ConnectivityResult>>? _connectivity;
  final DateTime Function() _clock;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _timer;
  bool _listening = false;
  bool _disposed = false;

  Future<void>? _run;
  bool _again = false;

  /// Pedidos con "Enviar": salen sin esperar el reintento.
  final _manual = <String>{};

  String? _sendingReportId;
  InspectionSendProgress? _progress;

  /// El inventario que se está enviando ahora, o null.
  String? get sendingReportId => _sendingReportId;

  /// Fotos que el servidor ya tiene del que se está enviando.
  InspectionSendProgress? get progress => _progress;

  bool isSending(String reportId) => _sendingReportId == reportId;

  /// "Enviar": lo pone en cola y arranca el envío, sin esperarlo ([idle]
  /// termina cuando la cola se detiene). Lanza [InspectionException] si no
  /// está finalizado o ya se entregó.
  Future<void> requestSend(String reportId) async {
    await _dao.queueForSend(reportId);
    _manual.add(reportId);
    unawaited(sendPending());
  }

  /// Termina cuando no hay envío en curso.
  Future<void> get idle => _run ?? Future.value();

  /// Envía lo que esté en cola y ya toque. Si ya hay un envío en curso,
  /// se vuelve a revisar la cola cuando termine.
  Future<void> sendPending() {
    _again = true;
    return _run ??= _loop().whenComplete(() => _run = null);
  }

  Future<void> _loop() async {
    while (_again && !_disposed) {
      _again = false;
      final advisorId = _advisorId();
      if (advisorId == null || !await _hasSession()) {
        _manual.clear();
        return;
      }
      final now = _clock();
      for (final report in await _dao.reportsToSync(advisorId)) {
        final manual = _manual.remove(report.id);
        if (!manual && !InspectionSender.isDue(report, now)) continue;
        if (_disposed || _advisorId() != advisorId) return;

        _setSending(report.id, null);
        final InspectionSendResult result;
        try {
          result = await _sender.send(
            report.id,
            advisorId: advisorId,
            isCancelled: () => _disposed || _advisorId() != advisorId,
            onProgress: (progress) => _setSending(report.id, progress),
          );
        } finally {
          _setSending(null, null);
        }
        if (result == InspectionSendResult.stopped) return;
        // Casi siempre es falta de red: los demás esperan al próximo aviso.
        if (result == InspectionSendResult.retryLater) break;
      }
    }
  }

  void _setSending(String? reportId, InspectionSendProgress? progress) {
    _sendingReportId = reportId;
    _progress = progress;
    if (!_disposed) notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Disparadores
  // ---------------------------------------------------------------------------

  /// Escucha red, ciclo de vida y timer, y revisa la cola ya.
  void startListening() {
    if (_listening) return;
    _listening = true;
    WidgetsBinding.instance.addObserver(this);
    _sessionChanges?.addListener(_onSessionChanged);
    _connectivitySub = (_connectivity ?? Connectivity().onConnectivityChanged)
        .listen((results) {
          if (results.any((r) => r != ConnectivityResult.none)) {
            sendPending();
          }
        });
    _startTimer();
    sendPending();
  }

  void stopListening() {
    if (!_listening) return;
    _listening = false;
    WidgetsBinding.instance.removeObserver(this);
    _sessionChanges?.removeListener(_onSessionChanged);
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _timer?.cancel();
    _timer = null;
  }

  /// La sesión guardada termina de cargar después del arranque.
  void _onSessionChanged() {
    if (_advisorId() != null) sendPending();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => sendPending());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _startTimer();
        sendPending();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        // Un envío en curso sigue mientras Android no cierre la app.
        _timer?.cancel();
        _timer = null;
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    stopListening();
    super.dispose();
  }
}
