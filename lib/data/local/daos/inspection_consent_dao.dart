import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/inspection_tables.dart';

part 'inspection_consent_dao.g.dart';

/// Texto de la autorización de datos que se muestra antes de firmar.
@DriftAccessor(tables: [InspectionConsents])
class InspectionConsentDao extends DatabaseAccessor<AppDatabase>
    with _$InspectionConsentDaoMixin {
  InspectionConsentDao(super.db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// La última que trajo la app, o null si nunca ha tenido conexión.
  Future<InspectionConsent?> current() =>
      (select(inspectionConsents)
            ..orderBy([(c) => OrderingTerm.desc(c.fetchedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<InspectionConsent?> byVersion(int version) => (select(
    inspectionConsents,
  )..where((c) => c.version.equals(version))).getSingleOrNull();

  /// Guarda la vigente que respondió el servidor.
  Future<void> save({
    required int version,
    required String title,
    required String body,
    DateTime? publishedAt,
  }) => into(inspectionConsents).insertOnConflictUpdate(
    InspectionConsentsCompanion.insert(
      version: Value(version),
      title: title,
      body: body,
      publishedAt: Value(publishedAt?.toUtc()),
      fetchedAt: _clock().toUtc(),
    ),
  );
}
