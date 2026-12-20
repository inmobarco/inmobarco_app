// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inspection_dao.dart';

// ignore_for_file: type=lint
mixin _$InspectionDaoMixin on DatabaseAccessor<AppDatabase> {
  $InspectionReportsTable get inspectionReports =>
      attachedDatabase.inspectionReports;
  $InspectionAreasTable get inspectionAreas => attachedDatabase.inspectionAreas;
  $InspectionItemsTable get inspectionItems => attachedDatabase.inspectionItems;
  $InspectionMediaItemsTable get inspectionMediaItems =>
      attachedDatabase.inspectionMediaItems;
  $InspectionSignoffsTable get inspectionSignoffs =>
      attachedDatabase.inspectionSignoffs;
  $InspectionSignoffFilesTable get inspectionSignoffFiles =>
      attachedDatabase.inspectionSignoffFiles;
  InspectionDaoManager get managers => InspectionDaoManager(this);
}

class InspectionDaoManager {
  final _$InspectionDaoMixin _db;
  InspectionDaoManager(this._db);
  $$InspectionReportsTableTableManager get inspectionReports =>
      $$InspectionReportsTableTableManager(
        _db.attachedDatabase,
        _db.inspectionReports,
      );
  $$InspectionAreasTableTableManager get inspectionAreas =>
      $$InspectionAreasTableTableManager(
        _db.attachedDatabase,
        _db.inspectionAreas,
      );
  $$InspectionItemsTableTableManager get inspectionItems =>
      $$InspectionItemsTableTableManager(
        _db.attachedDatabase,
        _db.inspectionItems,
      );
  $$InspectionMediaItemsTableTableManager get inspectionMediaItems =>
      $$InspectionMediaItemsTableTableManager(
        _db.attachedDatabase,
        _db.inspectionMediaItems,
      );
  $$InspectionSignoffsTableTableManager get inspectionSignoffs =>
      $$InspectionSignoffsTableTableManager(
        _db.attachedDatabase,
        _db.inspectionSignoffs,
      );
  $$InspectionSignoffFilesTableTableManager get inspectionSignoffFiles =>
      $$InspectionSignoffFilesTableTableManager(
        _db.attachedDatabase,
        _db.inspectionSignoffFiles,
      );
}
