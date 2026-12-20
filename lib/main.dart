import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/encription.dart';
import 'core/services/global_data_service.dart';
import 'core/services/image_cache_config.dart';
import 'core/services/notification_service.dart';
import 'data/local/app_database.dart';
import 'data/services/api_service.dart';
import 'data/services/cache_service.dart';
import 'data/services/inspection_api_service.dart';
import 'data/services/inspection_pdf_service.dart';
import 'data/services/inspection_consent_service.dart';
import 'data/services/inspection_media_service.dart';
import 'data/services/inspection_sender.dart';
import 'data/services/inspection_uploader.dart';
import 'data/services/wasi_api_service.dart';
import 'data/services/sync_service.dart';
import 'ui/providers/property_provider.dart';
import 'data/repositories/appointment_repository.dart';
import 'ui/providers/appointment_provider.dart';
import 'ui/providers/auth_provider.dart';
import 'ui/providers/client_provider.dart';
import 'ui/providers/inspection_provider.dart';
import 'ui/providers/inspection_send_provider.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/session_flow.dart';

final _navigatorKey = GlobalKey<NavigatorState>();
final _messengerKey = GlobalKey<ScaffoldMessengerState>();
bool _endingSession = false;

/// La API dio la sesión por terminada (refresh vencido o revocado, usuario
/// inactivo): se limpia lo del asesor y se manda al login.
Future<void> _onSessionEnded() async {
  final context = _navigatorKey.currentContext;
  if (_endingSession || context == null) return;
  _endingSession = true;
  try {
    await endSession(context, expired: true);
    final navigator = _navigatorKey.currentState;
    navigator?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen(initialTab: 0)),
      (route) => false,
    );
    navigator?.push(MaterialPageRoute(builder: (_) => const LoginScreen()));
    _messengerKey.currentState?.showSnackBar(const SnackBar(
      content: Text('Tu sesión terminó. Inicia sesión de nuevo.'),
    ));
  } finally {
    _endingSession = false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar variables de entorno
  await dotenv.load(fileName: "assets/config/.env");

  // Cargar versión desde pubspec.yaml (única fuente de verdad)
  final packageInfo = await PackageInfo.fromPlatform();
  AppConstants.appVersion = packageInfo.version;

  // Inicializar encriptación
  propertyEncryption.init();

  // Acotar el caché de imágenes en memoria
  ImageCacheConfig.apply();

  // Crear instancias de servicios
  final cacheService = CacheService();
  final globalDataService = GlobalDataService(cacheService: cacheService);
  final notificationService = NotificationService();
  final syncService = SyncService(notificationService: notificationService);
  // Base local (Drift): se abre al primer uso, no retrasa el arranque.
  final appDatabase = AppDatabase();
  final inspectionMedia = InspectionMediaService();

  // Verificar versión: si cambió, limpiar caché
  final cachedVersion = await cacheService.getAppVersion();
  if (cachedVersion != AppConstants.appVersion) {
    debugPrint('🔄 Versión cambió: $cachedVersion → ${AppConstants.appVersion}. Limpiando caché...');
    await cacheService.clearAllCache();
    await cacheService.saveAppVersion(AppConstants.appVersion);
  }

  // Datos globales desde disco: sin red, para no bloquear el primer frame.
  await globalDataService.hydrateFromCache();

  // Inicializar servicio de notificaciones
  await notificationService.initialize();

  // Inicializar localización para fechas en español
  try {
    await initializeDateFormatting('es_ES');
  } catch (e) {
    debugPrint('Error inicializando locale: $e');
  }

  runApp(InmobarcoApp(
    globalDataService: globalDataService,
    notificationService: notificationService,
    cacheService: cacheService,
    syncService: syncService,
    appDatabase: appDatabase,
    inspectionMedia: inspectionMedia,
  ));

  ApiService.onSessionEnded = _onSessionEnded;

  // Ya con la UI en pantalla: refrescar los catálogos vencidos y arrancar el
  // SyncService (escucha de red + timer cada 5 min + vaciado de la cola).
  globalDataService.refreshStale();
  syncService.startListening();
}

class InmobarcoApp extends StatelessWidget {
  final GlobalDataService globalDataService;
  final NotificationService notificationService;
  final CacheService cacheService;
  final SyncService syncService;
  final AppDatabase appDatabase;
  final InspectionMediaService inspectionMedia;

  const InmobarcoApp({
    super.key,
    required this.globalDataService,
    required this.notificationService,
    required this.cacheService,
    required this.syncService,
    required this.appDatabase,
    required this.inspectionMedia,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Servicios base (no-ChangeNotifier)
        ChangeNotifierProvider<GlobalDataService>.value(
            value: globalDataService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<CacheService>.value(value: cacheService),
        Provider<SyncService>.value(value: syncService),
        // Providers de estado
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = AuthProvider(cacheService: cacheService);
            // Cargar sesión guardada al iniciar
            authProvider.loadSession();
            return authProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (context) => PropertyProvider(
            apiService: WasiApiService(
              apiToken: AppConstants.wasiApiToken,
              companyId: AppConstants.wasiApiId,
              globalDataService: globalDataService,
            ),
            cacheService: cacheService,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AppointmentProvider(
            repository: AppointmentRepository(syncService: syncService),
            notificationService: notificationService,
          ),
        ),
        ChangeNotifierProvider(
          // La carga se dispara al abrir la pantalla de Clientes (ensureLoaded)
          create: (context) => ClientProvider(
            apiService: WasiApiService(
              apiToken: AppConstants.wasiApiToken,
              companyId: AppConstants.wasiApiId,
            ),
            cacheService: cacheService,
            syncService: syncService,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => InspectionProvider(
            dao: appDatabase.inspectionDao,
            media: inspectionMedia,
          ),
        ),
        Provider(
          // No es perezoso: trae la autorización al arrancar y al iniciar
          // sesión, para poder firmar luego sin conexión.
          lazy: false,
          create: (context) {
            final auth = context.read<AuthProvider>();
            return InspectionConsentService(
              appDatabase.inspectionConsentDao,
              api: InspectionApiService.create,
              hasSession: ApiService.hasSession,
              sessionChanges: auth,
              isLoggedIn: () => auth.user != null,
            )..startListening();
          },
          dispose: (_, service) => service.stopListening(),
        ),
        Provider(
          create: (context) =>
              InspectionPdfService(api: InspectionApiService.create),
        ),
        ChangeNotifierProvider(
          // No es perezoso: revisa la cola de envío al arrancar.
          lazy: false,
          create: (context) {
            final auth = context.read<AuthProvider>();
            return InspectionSendProvider(
              dao: appDatabase.inspectionDao,
              sender: InspectionSender(
                dao: appDatabase.inspectionDao,
                api: InspectionApiService.create,
                uploader: InspectionUploader(),
                media: inspectionMedia,
              ),
              advisorId: () => auth.user?.id,
              hasSession: ApiService.hasSession,
              sessionChanges: auth,
            )..startListening();
          },
        ),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        title: 'Inmobarco',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return DefaultTextStyle(
            style: GoogleFonts.quicksand(
              fontWeight: AppTheme.defaultFontWeight,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
