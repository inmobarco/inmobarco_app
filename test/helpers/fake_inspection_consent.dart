import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/services/inspection_consent_service.dart';

/// Texto de autorización en memoria. [saved] es lo guardado en el teléfono
/// y [server] lo que respondería el servidor (null: sin conexión).
class FakeInspectionConsent implements InspectionConsentService {
  FakeInspectionConsent({this.saved, this.server});

  InspectionConsent? saved;
  InspectionConsent? server;
  int refreshes = 0;

  static InspectionConsent text({int version = 1}) => InspectionConsent(
    version: version,
    title: 'Autorización de tratamiento de datos',
    body: 'Autorizo a Inmobarco a tratar mis datos.\n\nSegundo párrafo.',
    publishedAt: DateTime.utc(2026, 12, 19),
    fetchedAt: DateTime.utc(2026, 12, 19),
  );

  @override
  Future<InspectionConsent?> current() async => saved;

  @override
  Future<InspectionConsent?> refresh() async {
    refreshes++;
    if (server != null) saved = server;
    return saved;
  }

  @override
  void startListening() {}

  @override
  void stopListening() {}
}
