// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inspection_consent_dao.dart';

// ignore_for_file: type=lint
mixin _$InspectionConsentDaoMixin on DatabaseAccessor<AppDatabase> {
  $InspectionConsentsTable get inspectionConsents =>
      attachedDatabase.inspectionConsents;
  InspectionConsentDaoManager get managers => InspectionConsentDaoManager(this);
}

class InspectionConsentDaoManager {
  final _$InspectionConsentDaoMixin _db;
  InspectionConsentDaoManager(this._db);
  $$InspectionConsentsTableTableManager get inspectionConsents =>
      $$InspectionConsentsTableTableManager(
        _db.attachedDatabase,
        _db.inspectionConsents,
      );
}
