// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $InspectionReportsTable extends InspectionReports
    with TableInfo<$InspectionReportsTable, InspectionReport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportTypeMeta = const VerificationMeta(
    'reportType',
  );
  @override
  late final GeneratedColumn<String> reportType = GeneratedColumn<String>(
    'report_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('move_in'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _propertyIdWasiMeta = const VerificationMeta(
    'propertyIdWasi',
  );
  @override
  late final GeneratedColumn<String> propertyIdWasi = GeneratedColumn<String>(
    'property_id_wasi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _propertyReferenceMeta = const VerificationMeta(
    'propertyReference',
  );
  @override
  late final GeneratedColumn<String> propertyReference =
      GeneratedColumn<String>(
        'property_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _propertyLabelMeta = const VerificationMeta(
    'propertyLabel',
  );
  @override
  late final GeneratedColumn<String> propertyLabel = GeneratedColumn<String>(
    'property_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelMeta = const VerificationMeta(
    'unitLabel',
  );
  @override
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
    'unit_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generalNotesMeta = const VerificationMeta(
    'generalNotes',
  );
  @override
  late final GeneratedColumn<String> generalNotes = GeneratedColumn<String>(
    'general_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _advisorIdMeta = const VerificationMeta(
    'advisorId',
  );
  @override
  late final GeneratedColumn<int> advisorId = GeneratedColumn<int>(
    'advisor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contractNumberMeta = const VerificationMeta(
    'contractNumber',
  );
  @override
  late final GeneratedColumn<String> contractNumber = GeneratedColumn<String>(
    'contract_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checklistVersionMeta = const VerificationMeta(
    'checklistVersion',
  );
  @override
  late final GeneratedColumn<int> checklistVersion = GeneratedColumn<int>(
    'checklist_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _keysCountMeta = const VerificationMeta(
    'keysCount',
  );
  @override
  late final GeneratedColumn<int> keysCount = GeneratedColumn<int>(
    'keys_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remotesCountMeta = const VerificationMeta(
    'remotesCount',
  );
  @override
  late final GeneratedColumn<int> remotesCount = GeneratedColumn<int>(
    'remotes_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardsCountMeta = const VerificationMeta(
    'cardsCount',
  );
  @override
  late final GeneratedColumn<int> cardsCount = GeneratedColumn<int>(
    'cards_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessNotesMeta = const VerificationMeta(
    'accessNotes',
  );
  @override
  late final GeneratedColumn<String> accessNotes = GeneratedColumn<String>(
    'access_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hasWaterMeta = const VerificationMeta(
    'hasWater',
  );
  @override
  late final GeneratedColumn<bool> hasWater = GeneratedColumn<bool>(
    'has_water',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_water" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasEnergyMeta = const VerificationMeta(
    'hasEnergy',
  );
  @override
  late final GeneratedColumn<bool> hasEnergy = GeneratedColumn<bool>(
    'has_energy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_energy" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasGasMeta = const VerificationMeta('hasGas');
  @override
  late final GeneratedColumn<bool> hasGas = GeneratedColumn<bool>(
    'has_gas',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_gas" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<int> remoteRevision = GeneratedColumn<int>(
    'remote_revision',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncAttemptsMeta = const VerificationMeta(
    'syncAttempts',
  );
  @override
  late final GeneratedColumn<int> syncAttempts = GeneratedColumn<int>(
    'sync_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSyncAttemptAtMeta = const VerificationMeta(
    'lastSyncAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAttemptAt =
      GeneratedColumn<DateTime>(
        'last_sync_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta(
    'syncError',
  );
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportType,
    status,
    propertyIdWasi,
    propertyReference,
    propertyLabel,
    unitLabel,
    generalNotes,
    advisorId,
    createdAt,
    updatedAt,
    completedAt,
    syncedAt,
    contractNumber,
    checklistVersion,
    keysCount,
    remotesCount,
    cardsCount,
    accessNotes,
    hasWater,
    hasEnergy,
    hasGas,
    syncStatus,
    remoteRevision,
    syncAttempts,
    lastSyncAttemptAt,
    syncError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionReport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_type')) {
      context.handle(
        _reportTypeMeta,
        reportType.isAcceptableOrUnknown(data['report_type']!, _reportTypeMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('property_id_wasi')) {
      context.handle(
        _propertyIdWasiMeta,
        propertyIdWasi.isAcceptableOrUnknown(
          data['property_id_wasi']!,
          _propertyIdWasiMeta,
        ),
      );
    }
    if (data.containsKey('property_reference')) {
      context.handle(
        _propertyReferenceMeta,
        propertyReference.isAcceptableOrUnknown(
          data['property_reference']!,
          _propertyReferenceMeta,
        ),
      );
    }
    if (data.containsKey('property_label')) {
      context.handle(
        _propertyLabelMeta,
        propertyLabel.isAcceptableOrUnknown(
          data['property_label']!,
          _propertyLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_propertyLabelMeta);
    }
    if (data.containsKey('unit_label')) {
      context.handle(
        _unitLabelMeta,
        unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta),
      );
    }
    if (data.containsKey('general_notes')) {
      context.handle(
        _generalNotesMeta,
        generalNotes.isAcceptableOrUnknown(
          data['general_notes']!,
          _generalNotesMeta,
        ),
      );
    }
    if (data.containsKey('advisor_id')) {
      context.handle(
        _advisorIdMeta,
        advisorId.isAcceptableOrUnknown(data['advisor_id']!, _advisorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_advisorIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('contract_number')) {
      context.handle(
        _contractNumberMeta,
        contractNumber.isAcceptableOrUnknown(
          data['contract_number']!,
          _contractNumberMeta,
        ),
      );
    }
    if (data.containsKey('checklist_version')) {
      context.handle(
        _checklistVersionMeta,
        checklistVersion.isAcceptableOrUnknown(
          data['checklist_version']!,
          _checklistVersionMeta,
        ),
      );
    }
    if (data.containsKey('keys_count')) {
      context.handle(
        _keysCountMeta,
        keysCount.isAcceptableOrUnknown(data['keys_count']!, _keysCountMeta),
      );
    }
    if (data.containsKey('remotes_count')) {
      context.handle(
        _remotesCountMeta,
        remotesCount.isAcceptableOrUnknown(
          data['remotes_count']!,
          _remotesCountMeta,
        ),
      );
    }
    if (data.containsKey('cards_count')) {
      context.handle(
        _cardsCountMeta,
        cardsCount.isAcceptableOrUnknown(data['cards_count']!, _cardsCountMeta),
      );
    }
    if (data.containsKey('access_notes')) {
      context.handle(
        _accessNotesMeta,
        accessNotes.isAcceptableOrUnknown(
          data['access_notes']!,
          _accessNotesMeta,
        ),
      );
    }
    if (data.containsKey('has_water')) {
      context.handle(
        _hasWaterMeta,
        hasWater.isAcceptableOrUnknown(data['has_water']!, _hasWaterMeta),
      );
    }
    if (data.containsKey('has_energy')) {
      context.handle(
        _hasEnergyMeta,
        hasEnergy.isAcceptableOrUnknown(data['has_energy']!, _hasEnergyMeta),
      );
    }
    if (data.containsKey('has_gas')) {
      context.handle(
        _hasGasMeta,
        hasGas.isAcceptableOrUnknown(data['has_gas']!, _hasGasMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('sync_attempts')) {
      context.handle(
        _syncAttemptsMeta,
        syncAttempts.isAcceptableOrUnknown(
          data['sync_attempts']!,
          _syncAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_attempt_at')) {
      context.handle(
        _lastSyncAttemptAtMeta,
        lastSyncAttemptAt.isAcceptableOrUnknown(
          data['last_sync_attempt_at']!,
          _lastSyncAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InspectionReport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionReport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      propertyIdWasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}property_id_wasi'],
      ),
      propertyReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}property_reference'],
      ),
      propertyLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}property_label'],
      )!,
      unitLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label'],
      ),
      generalNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}general_notes'],
      )!,
      advisorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}advisor_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      contractNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_number'],
      ),
      checklistVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checklist_version'],
      )!,
      keysCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}keys_count'],
      ),
      remotesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remotes_count'],
      ),
      cardsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cards_count'],
      ),
      accessNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_notes'],
      )!,
      hasWater: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_water'],
      )!,
      hasEnergy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_energy'],
      )!,
      hasGas: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_gas'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_revision'],
      ),
      syncAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_attempts'],
      )!,
      lastSyncAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_attempt_at'],
      ),
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
    );
  }

  @override
  $InspectionReportsTable createAlias(String alias) {
    return $InspectionReportsTable(attachedDatabase, alias);
  }
}

class InspectionReport extends DataClass
    implements Insertable<InspectionReport> {
  final String id;

  /// `InspectionReportType`: lo elige el asesor al crear el inventario.
  final String reportType;

  /// `draft` / `completed`.
  final String status;

  /// `Apartment.id` de la caché de Wasi. Null si el inmueble se escribió a mano.
  final String? propertyIdWasi;

  /// `Apartment.reference`.
  final String? propertyReference;

  /// Título y dirección tal como estaban al elegir el inmueble.
  final String propertyLabel;

  /// Apartamento o torre.
  final String? unitLabel;
  final String generalNotes;
  final int advisorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? syncedAt;

  /// Número del contrato de arrendamiento, en mayúsculas.
  final String? contractNumber;

  /// Versión del catálogo de `inspection_checklist.dart` con la que se hizo.
  final int checklistVersion;

  /// Llaves, controles remotos y tarjetas o tags entregados. Null hasta que
  /// el asesor los diligencia; 0 es un valor válido.
  final int? keysCount;
  final int? remotesCount;
  final int? cardsCount;
  final String accessNotes;
  final bool hasWater;
  final bool hasEnergy;
  final bool hasGas;

  /// `InspectionSyncStatus` (`local`, `queued`, `receiving`, `submitted`,
  /// `withdrawn`).
  final String syncStatus;

  /// `revision` del último `PUT` aceptado.
  final int? remoteRevision;

  /// Intentos de envío desde el último éxito, para espaciar los reintentos.
  final int syncAttempts;
  final DateTime? lastSyncAttemptAt;

  /// Último error del envío, para mostrarlo; null si el último paso salió
  /// bien. Nunca lleva URLs firmadas ni tokens.
  final String? syncError;
  const InspectionReport({
    required this.id,
    required this.reportType,
    required this.status,
    this.propertyIdWasi,
    this.propertyReference,
    required this.propertyLabel,
    this.unitLabel,
    required this.generalNotes,
    required this.advisorId,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.syncedAt,
    this.contractNumber,
    required this.checklistVersion,
    this.keysCount,
    this.remotesCount,
    this.cardsCount,
    required this.accessNotes,
    required this.hasWater,
    required this.hasEnergy,
    required this.hasGas,
    required this.syncStatus,
    this.remoteRevision,
    required this.syncAttempts,
    this.lastSyncAttemptAt,
    this.syncError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_type'] = Variable<String>(reportType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || propertyIdWasi != null) {
      map['property_id_wasi'] = Variable<String>(propertyIdWasi);
    }
    if (!nullToAbsent || propertyReference != null) {
      map['property_reference'] = Variable<String>(propertyReference);
    }
    map['property_label'] = Variable<String>(propertyLabel);
    if (!nullToAbsent || unitLabel != null) {
      map['unit_label'] = Variable<String>(unitLabel);
    }
    map['general_notes'] = Variable<String>(generalNotes);
    map['advisor_id'] = Variable<int>(advisorId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    if (!nullToAbsent || contractNumber != null) {
      map['contract_number'] = Variable<String>(contractNumber);
    }
    map['checklist_version'] = Variable<int>(checklistVersion);
    if (!nullToAbsent || keysCount != null) {
      map['keys_count'] = Variable<int>(keysCount);
    }
    if (!nullToAbsent || remotesCount != null) {
      map['remotes_count'] = Variable<int>(remotesCount);
    }
    if (!nullToAbsent || cardsCount != null) {
      map['cards_count'] = Variable<int>(cardsCount);
    }
    map['access_notes'] = Variable<String>(accessNotes);
    map['has_water'] = Variable<bool>(hasWater);
    map['has_energy'] = Variable<bool>(hasEnergy);
    map['has_gas'] = Variable<bool>(hasGas);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || remoteRevision != null) {
      map['remote_revision'] = Variable<int>(remoteRevision);
    }
    map['sync_attempts'] = Variable<int>(syncAttempts);
    if (!nullToAbsent || lastSyncAttemptAt != null) {
      map['last_sync_attempt_at'] = Variable<DateTime>(lastSyncAttemptAt);
    }
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  InspectionReportsCompanion toCompanion(bool nullToAbsent) {
    return InspectionReportsCompanion(
      id: Value(id),
      reportType: Value(reportType),
      status: Value(status),
      propertyIdWasi: propertyIdWasi == null && nullToAbsent
          ? const Value.absent()
          : Value(propertyIdWasi),
      propertyReference: propertyReference == null && nullToAbsent
          ? const Value.absent()
          : Value(propertyReference),
      propertyLabel: Value(propertyLabel),
      unitLabel: unitLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(unitLabel),
      generalNotes: Value(generalNotes),
      advisorId: Value(advisorId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      contractNumber: contractNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(contractNumber),
      checklistVersion: Value(checklistVersion),
      keysCount: keysCount == null && nullToAbsent
          ? const Value.absent()
          : Value(keysCount),
      remotesCount: remotesCount == null && nullToAbsent
          ? const Value.absent()
          : Value(remotesCount),
      cardsCount: cardsCount == null && nullToAbsent
          ? const Value.absent()
          : Value(cardsCount),
      accessNotes: Value(accessNotes),
      hasWater: Value(hasWater),
      hasEnergy: Value(hasEnergy),
      hasGas: Value(hasGas),
      syncStatus: Value(syncStatus),
      remoteRevision: remoteRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteRevision),
      syncAttempts: Value(syncAttempts),
      lastSyncAttemptAt: lastSyncAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAttemptAt),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory InspectionReport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionReport(
      id: serializer.fromJson<String>(json['id']),
      reportType: serializer.fromJson<String>(json['reportType']),
      status: serializer.fromJson<String>(json['status']),
      propertyIdWasi: serializer.fromJson<String?>(json['propertyIdWasi']),
      propertyReference: serializer.fromJson<String?>(
        json['propertyReference'],
      ),
      propertyLabel: serializer.fromJson<String>(json['propertyLabel']),
      unitLabel: serializer.fromJson<String?>(json['unitLabel']),
      generalNotes: serializer.fromJson<String>(json['generalNotes']),
      advisorId: serializer.fromJson<int>(json['advisorId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      contractNumber: serializer.fromJson<String?>(json['contractNumber']),
      checklistVersion: serializer.fromJson<int>(json['checklistVersion']),
      keysCount: serializer.fromJson<int?>(json['keysCount']),
      remotesCount: serializer.fromJson<int?>(json['remotesCount']),
      cardsCount: serializer.fromJson<int?>(json['cardsCount']),
      accessNotes: serializer.fromJson<String>(json['accessNotes']),
      hasWater: serializer.fromJson<bool>(json['hasWater']),
      hasEnergy: serializer.fromJson<bool>(json['hasEnergy']),
      hasGas: serializer.fromJson<bool>(json['hasGas']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      remoteRevision: serializer.fromJson<int?>(json['remoteRevision']),
      syncAttempts: serializer.fromJson<int>(json['syncAttempts']),
      lastSyncAttemptAt: serializer.fromJson<DateTime?>(
        json['lastSyncAttemptAt'],
      ),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportType': serializer.toJson<String>(reportType),
      'status': serializer.toJson<String>(status),
      'propertyIdWasi': serializer.toJson<String?>(propertyIdWasi),
      'propertyReference': serializer.toJson<String?>(propertyReference),
      'propertyLabel': serializer.toJson<String>(propertyLabel),
      'unitLabel': serializer.toJson<String?>(unitLabel),
      'generalNotes': serializer.toJson<String>(generalNotes),
      'advisorId': serializer.toJson<int>(advisorId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'contractNumber': serializer.toJson<String?>(contractNumber),
      'checklistVersion': serializer.toJson<int>(checklistVersion),
      'keysCount': serializer.toJson<int?>(keysCount),
      'remotesCount': serializer.toJson<int?>(remotesCount),
      'cardsCount': serializer.toJson<int?>(cardsCount),
      'accessNotes': serializer.toJson<String>(accessNotes),
      'hasWater': serializer.toJson<bool>(hasWater),
      'hasEnergy': serializer.toJson<bool>(hasEnergy),
      'hasGas': serializer.toJson<bool>(hasGas),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'remoteRevision': serializer.toJson<int?>(remoteRevision),
      'syncAttempts': serializer.toJson<int>(syncAttempts),
      'lastSyncAttemptAt': serializer.toJson<DateTime?>(lastSyncAttemptAt),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  InspectionReport copyWith({
    String? id,
    String? reportType,
    String? status,
    Value<String?> propertyIdWasi = const Value.absent(),
    Value<String?> propertyReference = const Value.absent(),
    String? propertyLabel,
    Value<String?> unitLabel = const Value.absent(),
    String? generalNotes,
    int? advisorId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> syncedAt = const Value.absent(),
    Value<String?> contractNumber = const Value.absent(),
    int? checklistVersion,
    Value<int?> keysCount = const Value.absent(),
    Value<int?> remotesCount = const Value.absent(),
    Value<int?> cardsCount = const Value.absent(),
    String? accessNotes,
    bool? hasWater,
    bool? hasEnergy,
    bool? hasGas,
    String? syncStatus,
    Value<int?> remoteRevision = const Value.absent(),
    int? syncAttempts,
    Value<DateTime?> lastSyncAttemptAt = const Value.absent(),
    Value<String?> syncError = const Value.absent(),
  }) => InspectionReport(
    id: id ?? this.id,
    reportType: reportType ?? this.reportType,
    status: status ?? this.status,
    propertyIdWasi: propertyIdWasi.present
        ? propertyIdWasi.value
        : this.propertyIdWasi,
    propertyReference: propertyReference.present
        ? propertyReference.value
        : this.propertyReference,
    propertyLabel: propertyLabel ?? this.propertyLabel,
    unitLabel: unitLabel.present ? unitLabel.value : this.unitLabel,
    generalNotes: generalNotes ?? this.generalNotes,
    advisorId: advisorId ?? this.advisorId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    contractNumber: contractNumber.present
        ? contractNumber.value
        : this.contractNumber,
    checklistVersion: checklistVersion ?? this.checklistVersion,
    keysCount: keysCount.present ? keysCount.value : this.keysCount,
    remotesCount: remotesCount.present ? remotesCount.value : this.remotesCount,
    cardsCount: cardsCount.present ? cardsCount.value : this.cardsCount,
    accessNotes: accessNotes ?? this.accessNotes,
    hasWater: hasWater ?? this.hasWater,
    hasEnergy: hasEnergy ?? this.hasEnergy,
    hasGas: hasGas ?? this.hasGas,
    syncStatus: syncStatus ?? this.syncStatus,
    remoteRevision: remoteRevision.present
        ? remoteRevision.value
        : this.remoteRevision,
    syncAttempts: syncAttempts ?? this.syncAttempts,
    lastSyncAttemptAt: lastSyncAttemptAt.present
        ? lastSyncAttemptAt.value
        : this.lastSyncAttemptAt,
    syncError: syncError.present ? syncError.value : this.syncError,
  );
  InspectionReport copyWithCompanion(InspectionReportsCompanion data) {
    return InspectionReport(
      id: data.id.present ? data.id.value : this.id,
      reportType: data.reportType.present
          ? data.reportType.value
          : this.reportType,
      status: data.status.present ? data.status.value : this.status,
      propertyIdWasi: data.propertyIdWasi.present
          ? data.propertyIdWasi.value
          : this.propertyIdWasi,
      propertyReference: data.propertyReference.present
          ? data.propertyReference.value
          : this.propertyReference,
      propertyLabel: data.propertyLabel.present
          ? data.propertyLabel.value
          : this.propertyLabel,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      generalNotes: data.generalNotes.present
          ? data.generalNotes.value
          : this.generalNotes,
      advisorId: data.advisorId.present ? data.advisorId.value : this.advisorId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      contractNumber: data.contractNumber.present
          ? data.contractNumber.value
          : this.contractNumber,
      checklistVersion: data.checklistVersion.present
          ? data.checklistVersion.value
          : this.checklistVersion,
      keysCount: data.keysCount.present ? data.keysCount.value : this.keysCount,
      remotesCount: data.remotesCount.present
          ? data.remotesCount.value
          : this.remotesCount,
      cardsCount: data.cardsCount.present
          ? data.cardsCount.value
          : this.cardsCount,
      accessNotes: data.accessNotes.present
          ? data.accessNotes.value
          : this.accessNotes,
      hasWater: data.hasWater.present ? data.hasWater.value : this.hasWater,
      hasEnergy: data.hasEnergy.present ? data.hasEnergy.value : this.hasEnergy,
      hasGas: data.hasGas.present ? data.hasGas.value : this.hasGas,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      syncAttempts: data.syncAttempts.present
          ? data.syncAttempts.value
          : this.syncAttempts,
      lastSyncAttemptAt: data.lastSyncAttemptAt.present
          ? data.lastSyncAttemptAt.value
          : this.lastSyncAttemptAt,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionReport(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('status: $status, ')
          ..write('propertyIdWasi: $propertyIdWasi, ')
          ..write('propertyReference: $propertyReference, ')
          ..write('propertyLabel: $propertyLabel, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('generalNotes: $generalNotes, ')
          ..write('advisorId: $advisorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('contractNumber: $contractNumber, ')
          ..write('checklistVersion: $checklistVersion, ')
          ..write('keysCount: $keysCount, ')
          ..write('remotesCount: $remotesCount, ')
          ..write('cardsCount: $cardsCount, ')
          ..write('accessNotes: $accessNotes, ')
          ..write('hasWater: $hasWater, ')
          ..write('hasEnergy: $hasEnergy, ')
          ..write('hasGas: $hasGas, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('lastSyncAttemptAt: $lastSyncAttemptAt, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    reportType,
    status,
    propertyIdWasi,
    propertyReference,
    propertyLabel,
    unitLabel,
    generalNotes,
    advisorId,
    createdAt,
    updatedAt,
    completedAt,
    syncedAt,
    contractNumber,
    checklistVersion,
    keysCount,
    remotesCount,
    cardsCount,
    accessNotes,
    hasWater,
    hasEnergy,
    hasGas,
    syncStatus,
    remoteRevision,
    syncAttempts,
    lastSyncAttemptAt,
    syncError,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionReport &&
          other.id == this.id &&
          other.reportType == this.reportType &&
          other.status == this.status &&
          other.propertyIdWasi == this.propertyIdWasi &&
          other.propertyReference == this.propertyReference &&
          other.propertyLabel == this.propertyLabel &&
          other.unitLabel == this.unitLabel &&
          other.generalNotes == this.generalNotes &&
          other.advisorId == this.advisorId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.syncedAt == this.syncedAt &&
          other.contractNumber == this.contractNumber &&
          other.checklistVersion == this.checklistVersion &&
          other.keysCount == this.keysCount &&
          other.remotesCount == this.remotesCount &&
          other.cardsCount == this.cardsCount &&
          other.accessNotes == this.accessNotes &&
          other.hasWater == this.hasWater &&
          other.hasEnergy == this.hasEnergy &&
          other.hasGas == this.hasGas &&
          other.syncStatus == this.syncStatus &&
          other.remoteRevision == this.remoteRevision &&
          other.syncAttempts == this.syncAttempts &&
          other.lastSyncAttemptAt == this.lastSyncAttemptAt &&
          other.syncError == this.syncError);
}

class InspectionReportsCompanion extends UpdateCompanion<InspectionReport> {
  final Value<String> id;
  final Value<String> reportType;
  final Value<String> status;
  final Value<String?> propertyIdWasi;
  final Value<String?> propertyReference;
  final Value<String> propertyLabel;
  final Value<String?> unitLabel;
  final Value<String> generalNotes;
  final Value<int> advisorId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> syncedAt;
  final Value<String?> contractNumber;
  final Value<int> checklistVersion;
  final Value<int?> keysCount;
  final Value<int?> remotesCount;
  final Value<int?> cardsCount;
  final Value<String> accessNotes;
  final Value<bool> hasWater;
  final Value<bool> hasEnergy;
  final Value<bool> hasGas;
  final Value<String> syncStatus;
  final Value<int?> remoteRevision;
  final Value<int> syncAttempts;
  final Value<DateTime?> lastSyncAttemptAt;
  final Value<String?> syncError;
  final Value<int> rowid;
  const InspectionReportsCompanion({
    this.id = const Value.absent(),
    this.reportType = const Value.absent(),
    this.status = const Value.absent(),
    this.propertyIdWasi = const Value.absent(),
    this.propertyReference = const Value.absent(),
    this.propertyLabel = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.generalNotes = const Value.absent(),
    this.advisorId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.contractNumber = const Value.absent(),
    this.checklistVersion = const Value.absent(),
    this.keysCount = const Value.absent(),
    this.remotesCount = const Value.absent(),
    this.cardsCount = const Value.absent(),
    this.accessNotes = const Value.absent(),
    this.hasWater = const Value.absent(),
    this.hasEnergy = const Value.absent(),
    this.hasGas = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.lastSyncAttemptAt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionReportsCompanion.insert({
    required String id,
    this.reportType = const Value.absent(),
    this.status = const Value.absent(),
    this.propertyIdWasi = const Value.absent(),
    this.propertyReference = const Value.absent(),
    required String propertyLabel,
    this.unitLabel = const Value.absent(),
    this.generalNotes = const Value.absent(),
    required int advisorId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.contractNumber = const Value.absent(),
    this.checklistVersion = const Value.absent(),
    this.keysCount = const Value.absent(),
    this.remotesCount = const Value.absent(),
    this.cardsCount = const Value.absent(),
    this.accessNotes = const Value.absent(),
    this.hasWater = const Value.absent(),
    this.hasEnergy = const Value.absent(),
    this.hasGas = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.lastSyncAttemptAt = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       propertyLabel = Value(propertyLabel),
       advisorId = Value(advisorId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InspectionReport> custom({
    Expression<String>? id,
    Expression<String>? reportType,
    Expression<String>? status,
    Expression<String>? propertyIdWasi,
    Expression<String>? propertyReference,
    Expression<String>? propertyLabel,
    Expression<String>? unitLabel,
    Expression<String>? generalNotes,
    Expression<int>? advisorId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? syncedAt,
    Expression<String>? contractNumber,
    Expression<int>? checklistVersion,
    Expression<int>? keysCount,
    Expression<int>? remotesCount,
    Expression<int>? cardsCount,
    Expression<String>? accessNotes,
    Expression<bool>? hasWater,
    Expression<bool>? hasEnergy,
    Expression<bool>? hasGas,
    Expression<String>? syncStatus,
    Expression<int>? remoteRevision,
    Expression<int>? syncAttempts,
    Expression<DateTime>? lastSyncAttemptAt,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportType != null) 'report_type': reportType,
      if (status != null) 'status': status,
      if (propertyIdWasi != null) 'property_id_wasi': propertyIdWasi,
      if (propertyReference != null) 'property_reference': propertyReference,
      if (propertyLabel != null) 'property_label': propertyLabel,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (generalNotes != null) 'general_notes': generalNotes,
      if (advisorId != null) 'advisor_id': advisorId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (contractNumber != null) 'contract_number': contractNumber,
      if (checklistVersion != null) 'checklist_version': checklistVersion,
      if (keysCount != null) 'keys_count': keysCount,
      if (remotesCount != null) 'remotes_count': remotesCount,
      if (cardsCount != null) 'cards_count': cardsCount,
      if (accessNotes != null) 'access_notes': accessNotes,
      if (hasWater != null) 'has_water': hasWater,
      if (hasEnergy != null) 'has_energy': hasEnergy,
      if (hasGas != null) 'has_gas': hasGas,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (syncAttempts != null) 'sync_attempts': syncAttempts,
      if (lastSyncAttemptAt != null) 'last_sync_attempt_at': lastSyncAttemptAt,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionReportsCompanion copyWith({
    Value<String>? id,
    Value<String>? reportType,
    Value<String>? status,
    Value<String?>? propertyIdWasi,
    Value<String?>? propertyReference,
    Value<String>? propertyLabel,
    Value<String?>? unitLabel,
    Value<String>? generalNotes,
    Value<int>? advisorId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? syncedAt,
    Value<String?>? contractNumber,
    Value<int>? checklistVersion,
    Value<int?>? keysCount,
    Value<int?>? remotesCount,
    Value<int?>? cardsCount,
    Value<String>? accessNotes,
    Value<bool>? hasWater,
    Value<bool>? hasEnergy,
    Value<bool>? hasGas,
    Value<String>? syncStatus,
    Value<int?>? remoteRevision,
    Value<int>? syncAttempts,
    Value<DateTime?>? lastSyncAttemptAt,
    Value<String?>? syncError,
    Value<int>? rowid,
  }) {
    return InspectionReportsCompanion(
      id: id ?? this.id,
      reportType: reportType ?? this.reportType,
      status: status ?? this.status,
      propertyIdWasi: propertyIdWasi ?? this.propertyIdWasi,
      propertyReference: propertyReference ?? this.propertyReference,
      propertyLabel: propertyLabel ?? this.propertyLabel,
      unitLabel: unitLabel ?? this.unitLabel,
      generalNotes: generalNotes ?? this.generalNotes,
      advisorId: advisorId ?? this.advisorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      contractNumber: contractNumber ?? this.contractNumber,
      checklistVersion: checklistVersion ?? this.checklistVersion,
      keysCount: keysCount ?? this.keysCount,
      remotesCount: remotesCount ?? this.remotesCount,
      cardsCount: cardsCount ?? this.cardsCount,
      accessNotes: accessNotes ?? this.accessNotes,
      hasWater: hasWater ?? this.hasWater,
      hasEnergy: hasEnergy ?? this.hasEnergy,
      hasGas: hasGas ?? this.hasGas,
      syncStatus: syncStatus ?? this.syncStatus,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      lastSyncAttemptAt: lastSyncAttemptAt ?? this.lastSyncAttemptAt,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportType.present) {
      map['report_type'] = Variable<String>(reportType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (propertyIdWasi.present) {
      map['property_id_wasi'] = Variable<String>(propertyIdWasi.value);
    }
    if (propertyReference.present) {
      map['property_reference'] = Variable<String>(propertyReference.value);
    }
    if (propertyLabel.present) {
      map['property_label'] = Variable<String>(propertyLabel.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (generalNotes.present) {
      map['general_notes'] = Variable<String>(generalNotes.value);
    }
    if (advisorId.present) {
      map['advisor_id'] = Variable<int>(advisorId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (contractNumber.present) {
      map['contract_number'] = Variable<String>(contractNumber.value);
    }
    if (checklistVersion.present) {
      map['checklist_version'] = Variable<int>(checklistVersion.value);
    }
    if (keysCount.present) {
      map['keys_count'] = Variable<int>(keysCount.value);
    }
    if (remotesCount.present) {
      map['remotes_count'] = Variable<int>(remotesCount.value);
    }
    if (cardsCount.present) {
      map['cards_count'] = Variable<int>(cardsCount.value);
    }
    if (accessNotes.present) {
      map['access_notes'] = Variable<String>(accessNotes.value);
    }
    if (hasWater.present) {
      map['has_water'] = Variable<bool>(hasWater.value);
    }
    if (hasEnergy.present) {
      map['has_energy'] = Variable<bool>(hasEnergy.value);
    }
    if (hasGas.present) {
      map['has_gas'] = Variable<bool>(hasGas.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<int>(remoteRevision.value);
    }
    if (syncAttempts.present) {
      map['sync_attempts'] = Variable<int>(syncAttempts.value);
    }
    if (lastSyncAttemptAt.present) {
      map['last_sync_attempt_at'] = Variable<DateTime>(lastSyncAttemptAt.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionReportsCompanion(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('status: $status, ')
          ..write('propertyIdWasi: $propertyIdWasi, ')
          ..write('propertyReference: $propertyReference, ')
          ..write('propertyLabel: $propertyLabel, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('generalNotes: $generalNotes, ')
          ..write('advisorId: $advisorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('contractNumber: $contractNumber, ')
          ..write('checklistVersion: $checklistVersion, ')
          ..write('keysCount: $keysCount, ')
          ..write('remotesCount: $remotesCount, ')
          ..write('cardsCount: $cardsCount, ')
          ..write('accessNotes: $accessNotes, ')
          ..write('hasWater: $hasWater, ')
          ..write('hasEnergy: $hasEnergy, ')
          ..write('hasGas: $hasGas, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('lastSyncAttemptAt: $lastSyncAttemptAt, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionAreasTable extends InspectionAreas
    with TableInfo<$InspectionAreasTable, InspectionArea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionAreasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_reports (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _areaTypeMeta = const VerificationMeta(
    'areaType',
  );
  @override
  late final GeneratedColumn<String> areaType = GeneratedColumn<String>(
    'area_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instanceNumberMeta = const VerificationMeta(
    'instanceNumber',
  );
  @override
  late final GeneratedColumn<int> instanceNumber = GeneratedColumn<int>(
    'instance_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportId,
    areaType,
    instanceNumber,
    displayName,
    position,
    isRequired,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_areas';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionArea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reportIdMeta);
    }
    if (data.containsKey('area_type')) {
      context.handle(
        _areaTypeMeta,
        areaType.isAcceptableOrUnknown(data['area_type']!, _areaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_areaTypeMeta);
    }
    if (data.containsKey('instance_number')) {
      context.handle(
        _instanceNumberMeta,
        instanceNumber.isAcceptableOrUnknown(
          data['instance_number']!,
          _instanceNumberMeta,
        ),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InspectionArea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionArea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      )!,
      areaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_type'],
      )!,
      instanceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instance_number'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InspectionAreasTable createAlias(String alias) {
    return $InspectionAreasTable(attachedDatabase, alias);
  }
}

class InspectionArea extends DataClass implements Insertable<InspectionArea> {
  final String id;
  final String reportId;

  /// Slug del catálogo (`general`, `cocina`, `bano`…).
  final String areaType;

  /// 1, 2, 3… para secciones del mismo tipo.
  final int instanceNumber;
  final String displayName;
  final int position;
  final bool isRequired;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const InspectionArea({
    required this.id,
    required this.reportId,
    required this.areaType,
    required this.instanceNumber,
    required this.displayName,
    required this.position,
    required this.isRequired,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_id'] = Variable<String>(reportId);
    map['area_type'] = Variable<String>(areaType);
    map['instance_number'] = Variable<int>(instanceNumber);
    map['display_name'] = Variable<String>(displayName);
    map['position'] = Variable<int>(position);
    map['is_required'] = Variable<bool>(isRequired);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InspectionAreasCompanion toCompanion(bool nullToAbsent) {
    return InspectionAreasCompanion(
      id: Value(id),
      reportId: Value(reportId),
      areaType: Value(areaType),
      instanceNumber: Value(instanceNumber),
      displayName: Value(displayName),
      position: Value(position),
      isRequired: Value(isRequired),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InspectionArea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionArea(
      id: serializer.fromJson<String>(json['id']),
      reportId: serializer.fromJson<String>(json['reportId']),
      areaType: serializer.fromJson<String>(json['areaType']),
      instanceNumber: serializer.fromJson<int>(json['instanceNumber']),
      displayName: serializer.fromJson<String>(json['displayName']),
      position: serializer.fromJson<int>(json['position']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportId': serializer.toJson<String>(reportId),
      'areaType': serializer.toJson<String>(areaType),
      'instanceNumber': serializer.toJson<int>(instanceNumber),
      'displayName': serializer.toJson<String>(displayName),
      'position': serializer.toJson<int>(position),
      'isRequired': serializer.toJson<bool>(isRequired),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InspectionArea copyWith({
    String? id,
    String? reportId,
    String? areaType,
    int? instanceNumber,
    String? displayName,
    int? position,
    bool? isRequired,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => InspectionArea(
    id: id ?? this.id,
    reportId: reportId ?? this.reportId,
    areaType: areaType ?? this.areaType,
    instanceNumber: instanceNumber ?? this.instanceNumber,
    displayName: displayName ?? this.displayName,
    position: position ?? this.position,
    isRequired: isRequired ?? this.isRequired,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InspectionArea copyWithCompanion(InspectionAreasCompanion data) {
    return InspectionArea(
      id: data.id.present ? data.id.value : this.id,
      reportId: data.reportId.present ? data.reportId.value : this.reportId,
      areaType: data.areaType.present ? data.areaType.value : this.areaType,
      instanceNumber: data.instanceNumber.present
          ? data.instanceNumber.value
          : this.instanceNumber,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      position: data.position.present ? data.position.value : this.position,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionArea(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaType: $areaType, ')
          ..write('instanceNumber: $instanceNumber, ')
          ..write('displayName: $displayName, ')
          ..write('position: $position, ')
          ..write('isRequired: $isRequired, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reportId,
    areaType,
    instanceNumber,
    displayName,
    position,
    isRequired,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionArea &&
          other.id == this.id &&
          other.reportId == this.reportId &&
          other.areaType == this.areaType &&
          other.instanceNumber == this.instanceNumber &&
          other.displayName == this.displayName &&
          other.position == this.position &&
          other.isRequired == this.isRequired &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InspectionAreasCompanion extends UpdateCompanion<InspectionArea> {
  final Value<String> id;
  final Value<String> reportId;
  final Value<String> areaType;
  final Value<int> instanceNumber;
  final Value<String> displayName;
  final Value<int> position;
  final Value<bool> isRequired;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InspectionAreasCompanion({
    this.id = const Value.absent(),
    this.reportId = const Value.absent(),
    this.areaType = const Value.absent(),
    this.instanceNumber = const Value.absent(),
    this.displayName = const Value.absent(),
    this.position = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionAreasCompanion.insert({
    required String id,
    required String reportId,
    required String areaType,
    this.instanceNumber = const Value.absent(),
    required String displayName,
    required int position,
    this.isRequired = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportId = Value(reportId),
       areaType = Value(areaType),
       displayName = Value(displayName),
       position = Value(position),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InspectionArea> custom({
    Expression<String>? id,
    Expression<String>? reportId,
    Expression<String>? areaType,
    Expression<int>? instanceNumber,
    Expression<String>? displayName,
    Expression<int>? position,
    Expression<bool>? isRequired,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportId != null) 'report_id': reportId,
      if (areaType != null) 'area_type': areaType,
      if (instanceNumber != null) 'instance_number': instanceNumber,
      if (displayName != null) 'display_name': displayName,
      if (position != null) 'position': position,
      if (isRequired != null) 'is_required': isRequired,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionAreasCompanion copyWith({
    Value<String>? id,
    Value<String>? reportId,
    Value<String>? areaType,
    Value<int>? instanceNumber,
    Value<String>? displayName,
    Value<int>? position,
    Value<bool>? isRequired,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InspectionAreasCompanion(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      areaType: areaType ?? this.areaType,
      instanceNumber: instanceNumber ?? this.instanceNumber,
      displayName: displayName ?? this.displayName,
      position: position ?? this.position,
      isRequired: isRequired ?? this.isRequired,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    if (areaType.present) {
      map['area_type'] = Variable<String>(areaType.value);
    }
    if (instanceNumber.present) {
      map['instance_number'] = Variable<int>(instanceNumber.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionAreasCompanion(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaType: $areaType, ')
          ..write('instanceNumber: $instanceNumber, ')
          ..write('displayName: $displayName, ')
          ..write('position: $position, ')
          ..write('isRequired: $isRequired, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionItemsTable extends InspectionItems
    with TableInfo<$InspectionItemsTable, InspectionItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_reports (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_areas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemSlugMeta = const VerificationMeta(
    'itemSlug',
  );
  @override
  late final GeneratedColumn<String> itemSlug = GeneratedColumn<String>(
    'item_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conditionMeta = const VerificationMeta(
    'condition',
  );
  @override
  late final GeneratedColumn<String> condition = GeneratedColumn<String>(
    'condition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportId,
    areaId,
    itemSlug,
    position,
    condition,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reportIdMeta);
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_areaIdMeta);
    }
    if (data.containsKey('item_slug')) {
      context.handle(
        _itemSlugMeta,
        itemSlug.isAcceptableOrUnknown(data['item_slug']!, _itemSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_itemSlugMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('condition')) {
      context.handle(
        _conditionMeta,
        condition.isAcceptableOrUnknown(data['condition']!, _conditionMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {areaId, itemSlug},
  ];
  @override
  InspectionItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      )!,
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      )!,
      itemSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_slug'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      condition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InspectionItemsTable createAlias(String alias) {
    return $InspectionItemsTable(attachedDatabase, alias);
  }
}

class InspectionItem extends DataClass implements Insertable<InspectionItem> {
  final String id;
  final String reportId;
  final String areaId;

  /// Slug del catálogo (`InspectionChecklist`).
  final String itemSlug;
  final int position;

  /// `InspectionCondition`; null = sin revisar.
  final String? condition;

  /// Obligatoria en Regular y Malo.
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const InspectionItem({
    required this.id,
    required this.reportId,
    required this.areaId,
    required this.itemSlug,
    required this.position,
    this.condition,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_id'] = Variable<String>(reportId);
    map['area_id'] = Variable<String>(areaId);
    map['item_slug'] = Variable<String>(itemSlug);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || condition != null) {
      map['condition'] = Variable<String>(condition);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InspectionItemsCompanion toCompanion(bool nullToAbsent) {
    return InspectionItemsCompanion(
      id: Value(id),
      reportId: Value(reportId),
      areaId: Value(areaId),
      itemSlug: Value(itemSlug),
      position: Value(position),
      condition: condition == null && nullToAbsent
          ? const Value.absent()
          : Value(condition),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InspectionItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionItem(
      id: serializer.fromJson<String>(json['id']),
      reportId: serializer.fromJson<String>(json['reportId']),
      areaId: serializer.fromJson<String>(json['areaId']),
      itemSlug: serializer.fromJson<String>(json['itemSlug']),
      position: serializer.fromJson<int>(json['position']),
      condition: serializer.fromJson<String?>(json['condition']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportId': serializer.toJson<String>(reportId),
      'areaId': serializer.toJson<String>(areaId),
      'itemSlug': serializer.toJson<String>(itemSlug),
      'position': serializer.toJson<int>(position),
      'condition': serializer.toJson<String?>(condition),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InspectionItem copyWith({
    String? id,
    String? reportId,
    String? areaId,
    String? itemSlug,
    int? position,
    Value<String?> condition = const Value.absent(),
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => InspectionItem(
    id: id ?? this.id,
    reportId: reportId ?? this.reportId,
    areaId: areaId ?? this.areaId,
    itemSlug: itemSlug ?? this.itemSlug,
    position: position ?? this.position,
    condition: condition.present ? condition.value : this.condition,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InspectionItem copyWithCompanion(InspectionItemsCompanion data) {
    return InspectionItem(
      id: data.id.present ? data.id.value : this.id,
      reportId: data.reportId.present ? data.reportId.value : this.reportId,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      itemSlug: data.itemSlug.present ? data.itemSlug.value : this.itemSlug,
      position: data.position.present ? data.position.value : this.position,
      condition: data.condition.present ? data.condition.value : this.condition,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionItem(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaId: $areaId, ')
          ..write('itemSlug: $itemSlug, ')
          ..write('position: $position, ')
          ..write('condition: $condition, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reportId,
    areaId,
    itemSlug,
    position,
    condition,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionItem &&
          other.id == this.id &&
          other.reportId == this.reportId &&
          other.areaId == this.areaId &&
          other.itemSlug == this.itemSlug &&
          other.position == this.position &&
          other.condition == this.condition &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InspectionItemsCompanion extends UpdateCompanion<InspectionItem> {
  final Value<String> id;
  final Value<String> reportId;
  final Value<String> areaId;
  final Value<String> itemSlug;
  final Value<int> position;
  final Value<String?> condition;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InspectionItemsCompanion({
    this.id = const Value.absent(),
    this.reportId = const Value.absent(),
    this.areaId = const Value.absent(),
    this.itemSlug = const Value.absent(),
    this.position = const Value.absent(),
    this.condition = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionItemsCompanion.insert({
    required String id,
    required String reportId,
    required String areaId,
    required String itemSlug,
    required int position,
    this.condition = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportId = Value(reportId),
       areaId = Value(areaId),
       itemSlug = Value(itemSlug),
       position = Value(position),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InspectionItem> custom({
    Expression<String>? id,
    Expression<String>? reportId,
    Expression<String>? areaId,
    Expression<String>? itemSlug,
    Expression<int>? position,
    Expression<String>? condition,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportId != null) 'report_id': reportId,
      if (areaId != null) 'area_id': areaId,
      if (itemSlug != null) 'item_slug': itemSlug,
      if (position != null) 'position': position,
      if (condition != null) 'condition': condition,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? reportId,
    Value<String>? areaId,
    Value<String>? itemSlug,
    Value<int>? position,
    Value<String?>? condition,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InspectionItemsCompanion(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      areaId: areaId ?? this.areaId,
      itemSlug: itemSlug ?? this.itemSlug,
      position: position ?? this.position,
      condition: condition ?? this.condition,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (itemSlug.present) {
      map['item_slug'] = Variable<String>(itemSlug.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(condition.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionItemsCompanion(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaId: $areaId, ')
          ..write('itemSlug: $itemSlug, ')
          ..write('position: $position, ')
          ..write('condition: $condition, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionMediaItemsTable extends InspectionMediaItems
    with TableInfo<$InspectionMediaItemsTable, InspectionMedia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionMediaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_reports (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_areas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('photo'),
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tzOffsetMinutesMeta = const VerificationMeta(
    'tzOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> tzOffsetMinutes = GeneratedColumn<int>(
    'tz_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadStatusMeta = const VerificationMeta(
    'uploadStatus',
  );
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
    'upload_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _remoteKeyMeta = const VerificationMeta(
    'remoteKey',
  );
  @override
  late final GeneratedColumn<String> remoteKey = GeneratedColumn<String>(
    'remote_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_items (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _shotSlotMeta = const VerificationMeta(
    'shotSlot',
  );
  @override
  late final GeneratedColumn<String> shotSlot = GeneratedColumn<String>(
    'shot_slot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportId,
    areaId,
    kind,
    localPath,
    mime,
    width,
    height,
    sizeBytes,
    sha256,
    position,
    label,
    caption,
    capturedAt,
    tzOffsetMinutes,
    latitude,
    longitude,
    accuracyM,
    uploadStatus,
    remoteKey,
    uploadedAt,
    attempts,
    lastError,
    itemId,
    shotSlot,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionMedia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reportIdMeta);
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_areaIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('tz_offset_minutes')) {
      context.handle(
        _tzOffsetMinutesMeta,
        tzOffsetMinutes.isAcceptableOrUnknown(
          data['tz_offset_minutes']!,
          _tzOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tzOffsetMinutesMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    }
    if (data.containsKey('upload_status')) {
      context.handle(
        _uploadStatusMeta,
        uploadStatus.isAcceptableOrUnknown(
          data['upload_status']!,
          _uploadStatusMeta,
        ),
      );
    }
    if (data.containsKey('remote_key')) {
      context.handle(
        _remoteKeyMeta,
        remoteKey.isAcceptableOrUnknown(data['remote_key']!, _remoteKeyMeta),
      );
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('shot_slot')) {
      context.handle(
        _shotSlotMeta,
        shotSlot.isAcceptableOrUnknown(data['shot_slot']!, _shotSlotMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {areaId, shotSlot},
  ];
  @override
  InspectionMedia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionMedia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      )!,
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      tzOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tz_offset_minutes'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      ),
      uploadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_status'],
      )!,
      remoteKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_key'],
      ),
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
      shotSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shot_slot'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InspectionMediaItemsTable createAlias(String alias) {
    return $InspectionMediaItemsTable(attachedDatabase, alias);
  }
}

class InspectionMedia extends DataClass implements Insertable<InspectionMedia> {
  /// También es el nombre del archivo.
  final String id;
  final String reportId;
  final String areaId;

  /// `photo`; más adelante `video`.
  final String kind;

  /// Relativa a los documentos de la app: `inspections/{report}/{id}.jpg`.
  final String localPath;
  final String mime;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;

  /// Orden dentro de la sección, sin huecos (1, 2, 3…).
  final int position;

  /// Etiqueta (`foto_1`, `cocina_2`…). Solo se guarda al finalizar; en
  /// borrador se calcula a partir de [position].
  final String? label;
  final String caption;
  final DateTime capturedAt;
  final int tzOffsetMinutes;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;

  /// Siempre `local` en las etapas 1 y 2.
  final String uploadStatus;
  final String? remoteKey;
  final DateTime? uploadedAt;
  final int attempts;
  final String? lastError;

  /// Elemento de la misma sección que la foto respalda (Regular o Malo).
  final String? itemId;

  /// `InspectionShotSlot`: toma guiada de la sección.
  final String? shotSlot;
  final DateTime createdAt;
  final DateTime updatedAt;
  const InspectionMedia({
    required this.id,
    required this.reportId,
    required this.areaId,
    required this.kind,
    required this.localPath,
    required this.mime,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
    required this.position,
    this.label,
    required this.caption,
    required this.capturedAt,
    required this.tzOffsetMinutes,
    this.latitude,
    this.longitude,
    this.accuracyM,
    required this.uploadStatus,
    this.remoteKey,
    this.uploadedAt,
    required this.attempts,
    this.lastError,
    this.itemId,
    this.shotSlot,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_id'] = Variable<String>(reportId);
    map['area_id'] = Variable<String>(areaId);
    map['kind'] = Variable<String>(kind);
    map['local_path'] = Variable<String>(localPath);
    map['mime'] = Variable<String>(mime);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['caption'] = Variable<String>(caption);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    map['upload_status'] = Variable<String>(uploadStatus);
    if (!nullToAbsent || remoteKey != null) {
      map['remote_key'] = Variable<String>(remoteKey);
    }
    if (!nullToAbsent || uploadedAt != null) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    if (!nullToAbsent || shotSlot != null) {
      map['shot_slot'] = Variable<String>(shotSlot);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InspectionMediaItemsCompanion toCompanion(bool nullToAbsent) {
    return InspectionMediaItemsCompanion(
      id: Value(id),
      reportId: Value(reportId),
      areaId: Value(areaId),
      kind: Value(kind),
      localPath: Value(localPath),
      mime: Value(mime),
      width: Value(width),
      height: Value(height),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      position: Value(position),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      caption: Value(caption),
      capturedAt: Value(capturedAt),
      tzOffsetMinutes: Value(tzOffsetMinutes),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      uploadStatus: Value(uploadStatus),
      remoteKey: remoteKey == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteKey),
      uploadedAt: uploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      shotSlot: shotSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(shotSlot),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InspectionMedia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionMedia(
      id: serializer.fromJson<String>(json['id']),
      reportId: serializer.fromJson<String>(json['reportId']),
      areaId: serializer.fromJson<String>(json['areaId']),
      kind: serializer.fromJson<String>(json['kind']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mime: serializer.fromJson<String>(json['mime']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      position: serializer.fromJson<int>(json['position']),
      label: serializer.fromJson<String?>(json['label']),
      caption: serializer.fromJson<String>(json['caption']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      tzOffsetMinutes: serializer.fromJson<int>(json['tzOffsetMinutes']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      uploadStatus: serializer.fromJson<String>(json['uploadStatus']),
      remoteKey: serializer.fromJson<String?>(json['remoteKey']),
      uploadedAt: serializer.fromJson<DateTime?>(json['uploadedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      shotSlot: serializer.fromJson<String?>(json['shotSlot']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportId': serializer.toJson<String>(reportId),
      'areaId': serializer.toJson<String>(areaId),
      'kind': serializer.toJson<String>(kind),
      'localPath': serializer.toJson<String>(localPath),
      'mime': serializer.toJson<String>(mime),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'position': serializer.toJson<int>(position),
      'label': serializer.toJson<String?>(label),
      'caption': serializer.toJson<String>(caption),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'tzOffsetMinutes': serializer.toJson<int>(tzOffsetMinutes),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'uploadStatus': serializer.toJson<String>(uploadStatus),
      'remoteKey': serializer.toJson<String?>(remoteKey),
      'uploadedAt': serializer.toJson<DateTime?>(uploadedAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'itemId': serializer.toJson<String?>(itemId),
      'shotSlot': serializer.toJson<String?>(shotSlot),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InspectionMedia copyWith({
    String? id,
    String? reportId,
    String? areaId,
    String? kind,
    String? localPath,
    String? mime,
    int? width,
    int? height,
    int? sizeBytes,
    String? sha256,
    int? position,
    Value<String?> label = const Value.absent(),
    String? caption,
    DateTime? capturedAt,
    int? tzOffsetMinutes,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyM = const Value.absent(),
    String? uploadStatus,
    Value<String?> remoteKey = const Value.absent(),
    Value<DateTime?> uploadedAt = const Value.absent(),
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<String?> itemId = const Value.absent(),
    Value<String?> shotSlot = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => InspectionMedia(
    id: id ?? this.id,
    reportId: reportId ?? this.reportId,
    areaId: areaId ?? this.areaId,
    kind: kind ?? this.kind,
    localPath: localPath ?? this.localPath,
    mime: mime ?? this.mime,
    width: width ?? this.width,
    height: height ?? this.height,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    position: position ?? this.position,
    label: label.present ? label.value : this.label,
    caption: caption ?? this.caption,
    capturedAt: capturedAt ?? this.capturedAt,
    tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
    uploadStatus: uploadStatus ?? this.uploadStatus,
    remoteKey: remoteKey.present ? remoteKey.value : this.remoteKey,
    uploadedAt: uploadedAt.present ? uploadedAt.value : this.uploadedAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    itemId: itemId.present ? itemId.value : this.itemId,
    shotSlot: shotSlot.present ? shotSlot.value : this.shotSlot,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InspectionMedia copyWithCompanion(InspectionMediaItemsCompanion data) {
    return InspectionMedia(
      id: data.id.present ? data.id.value : this.id,
      reportId: data.reportId.present ? data.reportId.value : this.reportId,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      kind: data.kind.present ? data.kind.value : this.kind,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mime: data.mime.present ? data.mime.value : this.mime,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      position: data.position.present ? data.position.value : this.position,
      label: data.label.present ? data.label.value : this.label,
      caption: data.caption.present ? data.caption.value : this.caption,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      tzOffsetMinutes: data.tzOffsetMinutes.present
          ? data.tzOffsetMinutes.value
          : this.tzOffsetMinutes,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      remoteKey: data.remoteKey.present ? data.remoteKey.value : this.remoteKey,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      shotSlot: data.shotSlot.present ? data.shotSlot.value : this.shotSlot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionMedia(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaId: $areaId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('position: $position, ')
          ..write('label: $label, ')
          ..write('caption: $caption, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('remoteKey: $remoteKey, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('itemId: $itemId, ')
          ..write('shotSlot: $shotSlot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    reportId,
    areaId,
    kind,
    localPath,
    mime,
    width,
    height,
    sizeBytes,
    sha256,
    position,
    label,
    caption,
    capturedAt,
    tzOffsetMinutes,
    latitude,
    longitude,
    accuracyM,
    uploadStatus,
    remoteKey,
    uploadedAt,
    attempts,
    lastError,
    itemId,
    shotSlot,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionMedia &&
          other.id == this.id &&
          other.reportId == this.reportId &&
          other.areaId == this.areaId &&
          other.kind == this.kind &&
          other.localPath == this.localPath &&
          other.mime == this.mime &&
          other.width == this.width &&
          other.height == this.height &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.position == this.position &&
          other.label == this.label &&
          other.caption == this.caption &&
          other.capturedAt == this.capturedAt &&
          other.tzOffsetMinutes == this.tzOffsetMinutes &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.uploadStatus == this.uploadStatus &&
          other.remoteKey == this.remoteKey &&
          other.uploadedAt == this.uploadedAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.itemId == this.itemId &&
          other.shotSlot == this.shotSlot &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InspectionMediaItemsCompanion extends UpdateCompanion<InspectionMedia> {
  final Value<String> id;
  final Value<String> reportId;
  final Value<String> areaId;
  final Value<String> kind;
  final Value<String> localPath;
  final Value<String> mime;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<int> position;
  final Value<String?> label;
  final Value<String> caption;
  final Value<DateTime> capturedAt;
  final Value<int> tzOffsetMinutes;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyM;
  final Value<String> uploadStatus;
  final Value<String?> remoteKey;
  final Value<DateTime?> uploadedAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String?> itemId;
  final Value<String?> shotSlot;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InspectionMediaItemsCompanion({
    this.id = const Value.absent(),
    this.reportId = const Value.absent(),
    this.areaId = const Value.absent(),
    this.kind = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mime = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.position = const Value.absent(),
    this.label = const Value.absent(),
    this.caption = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.tzOffsetMinutes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.remoteKey = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.itemId = const Value.absent(),
    this.shotSlot = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionMediaItemsCompanion.insert({
    required String id,
    required String reportId,
    required String areaId,
    this.kind = const Value.absent(),
    required String localPath,
    required String mime,
    required int width,
    required int height,
    required int sizeBytes,
    required String sha256,
    required int position,
    this.label = const Value.absent(),
    this.caption = const Value.absent(),
    required DateTime capturedAt,
    required int tzOffsetMinutes,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.remoteKey = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.itemId = const Value.absent(),
    this.shotSlot = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportId = Value(reportId),
       areaId = Value(areaId),
       localPath = Value(localPath),
       mime = Value(mime),
       width = Value(width),
       height = Value(height),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       position = Value(position),
       capturedAt = Value(capturedAt),
       tzOffsetMinutes = Value(tzOffsetMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InspectionMedia> custom({
    Expression<String>? id,
    Expression<String>? reportId,
    Expression<String>? areaId,
    Expression<String>? kind,
    Expression<String>? localPath,
    Expression<String>? mime,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<int>? position,
    Expression<String>? label,
    Expression<String>? caption,
    Expression<DateTime>? capturedAt,
    Expression<int>? tzOffsetMinutes,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<String>? uploadStatus,
    Expression<String>? remoteKey,
    Expression<DateTime>? uploadedAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? itemId,
    Expression<String>? shotSlot,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportId != null) 'report_id': reportId,
      if (areaId != null) 'area_id': areaId,
      if (kind != null) 'kind': kind,
      if (localPath != null) 'local_path': localPath,
      if (mime != null) 'mime': mime,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (position != null) 'position': position,
      if (label != null) 'label': label,
      if (caption != null) 'caption': caption,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (tzOffsetMinutes != null) 'tz_offset_minutes': tzOffsetMinutes,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (remoteKey != null) 'remote_key': remoteKey,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (itemId != null) 'item_id': itemId,
      if (shotSlot != null) 'shot_slot': shotSlot,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionMediaItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? reportId,
    Value<String>? areaId,
    Value<String>? kind,
    Value<String>? localPath,
    Value<String>? mime,
    Value<int>? width,
    Value<int>? height,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<int>? position,
    Value<String?>? label,
    Value<String>? caption,
    Value<DateTime>? capturedAt,
    Value<int>? tzOffsetMinutes,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyM,
    Value<String>? uploadStatus,
    Value<String?>? remoteKey,
    Value<DateTime?>? uploadedAt,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String?>? itemId,
    Value<String?>? shotSlot,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InspectionMediaItemsCompanion(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      areaId: areaId ?? this.areaId,
      kind: kind ?? this.kind,
      localPath: localPath ?? this.localPath,
      mime: mime ?? this.mime,
      width: width ?? this.width,
      height: height ?? this.height,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      position: position ?? this.position,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      capturedAt: capturedAt ?? this.capturedAt,
      tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      remoteKey: remoteKey ?? this.remoteKey,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      itemId: itemId ?? this.itemId,
      shotSlot: shotSlot ?? this.shotSlot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (tzOffsetMinutes.present) {
      map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (remoteKey.present) {
      map['remote_key'] = Variable<String>(remoteKey.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (shotSlot.present) {
      map['shot_slot'] = Variable<String>(shotSlot.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionMediaItemsCompanion(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('areaId: $areaId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('position: $position, ')
          ..write('label: $label, ')
          ..write('caption: $caption, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('remoteKey: $remoteKey, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('itemId: $itemId, ')
          ..write('shotSlot: $shotSlot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionSignoffsTable extends InspectionSignoffs
    with TableInfo<$InspectionSignoffsTable, InspectionSignoff> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionSignoffsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_reports (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _unsignedReasonMeta = const VerificationMeta(
    'unsignedReason',
  );
  @override
  late final GeneratedColumn<String> unsignedReason = GeneratedColumn<String>(
    'unsigned_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unsignedNotesMeta = const VerificationMeta(
    'unsignedNotes',
  );
  @override
  late final GeneratedColumn<String> unsignedNotes = GeneratedColumn<String>(
    'unsigned_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentTypeMeta = const VerificationMeta(
    'documentType',
  );
  @override
  late final GeneratedColumn<String> documentType = GeneratedColumn<String>(
    'document_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentNumberMeta = const VerificationMeta(
    'documentNumber',
  );
  @override
  late final GeneratedColumn<String> documentNumber = GeneratedColumn<String>(
    'document_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<String> capacity = GeneratedColumn<String>(
    'capacity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _companyNitMeta = const VerificationMeta(
    'companyNit',
  );
  @override
  late final GeneratedColumn<String> companyNit = GeneratedColumn<String>(
    'company_nit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signedAtMeta = const VerificationMeta(
    'signedAt',
  );
  @override
  late final GeneratedColumn<DateTime> signedAt = GeneratedColumn<DateTime>(
    'signed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tzOffsetMinutesMeta = const VerificationMeta(
    'tzOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> tzOffsetMinutes = GeneratedColumn<int>(
    'tz_offset_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consentVersionMeta = const VerificationMeta(
    'consentVersion',
  );
  @override
  late final GeneratedColumn<int> consentVersion = GeneratedColumn<int>(
    'consent_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    reportId,
    unsignedReason,
    unsignedNotes,
    fullName,
    documentType,
    documentNumber,
    phone,
    capacity,
    companyName,
    companyNit,
    signedAt,
    tzOffsetMinutes,
    latitude,
    longitude,
    accuracyM,
    consentVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_signoffs';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionSignoff> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reportIdMeta);
    }
    if (data.containsKey('unsigned_reason')) {
      context.handle(
        _unsignedReasonMeta,
        unsignedReason.isAcceptableOrUnknown(
          data['unsigned_reason']!,
          _unsignedReasonMeta,
        ),
      );
    }
    if (data.containsKey('unsigned_notes')) {
      context.handle(
        _unsignedNotesMeta,
        unsignedNotes.isAcceptableOrUnknown(
          data['unsigned_notes']!,
          _unsignedNotesMeta,
        ),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    }
    if (data.containsKey('document_type')) {
      context.handle(
        _documentTypeMeta,
        documentType.isAcceptableOrUnknown(
          data['document_type']!,
          _documentTypeMeta,
        ),
      );
    }
    if (data.containsKey('document_number')) {
      context.handle(
        _documentNumberMeta,
        documentNumber.isAcceptableOrUnknown(
          data['document_number']!,
          _documentNumberMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    }
    if (data.containsKey('company_nit')) {
      context.handle(
        _companyNitMeta,
        companyNit.isAcceptableOrUnknown(data['company_nit']!, _companyNitMeta),
      );
    }
    if (data.containsKey('signed_at')) {
      context.handle(
        _signedAtMeta,
        signedAt.isAcceptableOrUnknown(data['signed_at']!, _signedAtMeta),
      );
    }
    if (data.containsKey('tz_offset_minutes')) {
      context.handle(
        _tzOffsetMinutesMeta,
        tzOffsetMinutes.isAcceptableOrUnknown(
          data['tz_offset_minutes']!,
          _tzOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    }
    if (data.containsKey('consent_version')) {
      context.handle(
        _consentVersionMeta,
        consentVersion.isAcceptableOrUnknown(
          data['consent_version']!,
          _consentVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {reportId};
  @override
  InspectionSignoff map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionSignoff(
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      )!,
      unsignedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unsigned_reason'],
      ),
      unsignedNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unsigned_notes'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      ),
      documentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_type'],
      ),
      documentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_number'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capacity'],
      ),
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      ),
      companyNit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_nit'],
      ),
      signedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}signed_at'],
      ),
      tzOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tz_offset_minutes'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      ),
      consentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consent_version'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InspectionSignoffsTable createAlias(String alias) {
    return $InspectionSignoffsTable(attachedDatabase, alias);
  }
}

class InspectionSignoff extends DataClass
    implements Insertable<InspectionSignoff> {
  final String reportId;

  /// `InspectionUnsignedReason`. Null si hay firmante.
  final String? unsignedReason;
  final String unsignedNotes;
  final String? fullName;

  /// `InspectionDocumentType`.
  final String? documentType;
  final String? documentNumber;
  final String? phone;

  /// `InspectionSignerCapacity`.
  final String? capacity;

  /// Solo con `legal_representative`.
  final String? companyName;
  final String? companyNit;
  final DateTime? signedAt;
  final int? tzOffsetMinutes;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;

  /// Versión del texto de autorización que se mostró.
  final int? consentVersion;
  final DateTime createdAt;
  const InspectionSignoff({
    required this.reportId,
    this.unsignedReason,
    required this.unsignedNotes,
    this.fullName,
    this.documentType,
    this.documentNumber,
    this.phone,
    this.capacity,
    this.companyName,
    this.companyNit,
    this.signedAt,
    this.tzOffsetMinutes,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.consentVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['report_id'] = Variable<String>(reportId);
    if (!nullToAbsent || unsignedReason != null) {
      map['unsigned_reason'] = Variable<String>(unsignedReason);
    }
    map['unsigned_notes'] = Variable<String>(unsignedNotes);
    if (!nullToAbsent || fullName != null) {
      map['full_name'] = Variable<String>(fullName);
    }
    if (!nullToAbsent || documentType != null) {
      map['document_type'] = Variable<String>(documentType);
    }
    if (!nullToAbsent || documentNumber != null) {
      map['document_number'] = Variable<String>(documentNumber);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || capacity != null) {
      map['capacity'] = Variable<String>(capacity);
    }
    if (!nullToAbsent || companyName != null) {
      map['company_name'] = Variable<String>(companyName);
    }
    if (!nullToAbsent || companyNit != null) {
      map['company_nit'] = Variable<String>(companyNit);
    }
    if (!nullToAbsent || signedAt != null) {
      map['signed_at'] = Variable<DateTime>(signedAt);
    }
    if (!nullToAbsent || tzOffsetMinutes != null) {
      map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    if (!nullToAbsent || consentVersion != null) {
      map['consent_version'] = Variable<int>(consentVersion);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InspectionSignoffsCompanion toCompanion(bool nullToAbsent) {
    return InspectionSignoffsCompanion(
      reportId: Value(reportId),
      unsignedReason: unsignedReason == null && nullToAbsent
          ? const Value.absent()
          : Value(unsignedReason),
      unsignedNotes: Value(unsignedNotes),
      fullName: fullName == null && nullToAbsent
          ? const Value.absent()
          : Value(fullName),
      documentType: documentType == null && nullToAbsent
          ? const Value.absent()
          : Value(documentType),
      documentNumber: documentNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(documentNumber),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      capacity: capacity == null && nullToAbsent
          ? const Value.absent()
          : Value(capacity),
      companyName: companyName == null && nullToAbsent
          ? const Value.absent()
          : Value(companyName),
      companyNit: companyNit == null && nullToAbsent
          ? const Value.absent()
          : Value(companyNit),
      signedAt: signedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(signedAt),
      tzOffsetMinutes: tzOffsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(tzOffsetMinutes),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      consentVersion: consentVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(consentVersion),
      createdAt: Value(createdAt),
    );
  }

  factory InspectionSignoff.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionSignoff(
      reportId: serializer.fromJson<String>(json['reportId']),
      unsignedReason: serializer.fromJson<String?>(json['unsignedReason']),
      unsignedNotes: serializer.fromJson<String>(json['unsignedNotes']),
      fullName: serializer.fromJson<String?>(json['fullName']),
      documentType: serializer.fromJson<String?>(json['documentType']),
      documentNumber: serializer.fromJson<String?>(json['documentNumber']),
      phone: serializer.fromJson<String?>(json['phone']),
      capacity: serializer.fromJson<String?>(json['capacity']),
      companyName: serializer.fromJson<String?>(json['companyName']),
      companyNit: serializer.fromJson<String?>(json['companyNit']),
      signedAt: serializer.fromJson<DateTime?>(json['signedAt']),
      tzOffsetMinutes: serializer.fromJson<int?>(json['tzOffsetMinutes']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      consentVersion: serializer.fromJson<int?>(json['consentVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'reportId': serializer.toJson<String>(reportId),
      'unsignedReason': serializer.toJson<String?>(unsignedReason),
      'unsignedNotes': serializer.toJson<String>(unsignedNotes),
      'fullName': serializer.toJson<String?>(fullName),
      'documentType': serializer.toJson<String?>(documentType),
      'documentNumber': serializer.toJson<String?>(documentNumber),
      'phone': serializer.toJson<String?>(phone),
      'capacity': serializer.toJson<String?>(capacity),
      'companyName': serializer.toJson<String?>(companyName),
      'companyNit': serializer.toJson<String?>(companyNit),
      'signedAt': serializer.toJson<DateTime?>(signedAt),
      'tzOffsetMinutes': serializer.toJson<int?>(tzOffsetMinutes),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'consentVersion': serializer.toJson<int?>(consentVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InspectionSignoff copyWith({
    String? reportId,
    Value<String?> unsignedReason = const Value.absent(),
    String? unsignedNotes,
    Value<String?> fullName = const Value.absent(),
    Value<String?> documentType = const Value.absent(),
    Value<String?> documentNumber = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> capacity = const Value.absent(),
    Value<String?> companyName = const Value.absent(),
    Value<String?> companyNit = const Value.absent(),
    Value<DateTime?> signedAt = const Value.absent(),
    Value<int?> tzOffsetMinutes = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyM = const Value.absent(),
    Value<int?> consentVersion = const Value.absent(),
    DateTime? createdAt,
  }) => InspectionSignoff(
    reportId: reportId ?? this.reportId,
    unsignedReason: unsignedReason.present
        ? unsignedReason.value
        : this.unsignedReason,
    unsignedNotes: unsignedNotes ?? this.unsignedNotes,
    fullName: fullName.present ? fullName.value : this.fullName,
    documentType: documentType.present ? documentType.value : this.documentType,
    documentNumber: documentNumber.present
        ? documentNumber.value
        : this.documentNumber,
    phone: phone.present ? phone.value : this.phone,
    capacity: capacity.present ? capacity.value : this.capacity,
    companyName: companyName.present ? companyName.value : this.companyName,
    companyNit: companyNit.present ? companyNit.value : this.companyNit,
    signedAt: signedAt.present ? signedAt.value : this.signedAt,
    tzOffsetMinutes: tzOffsetMinutes.present
        ? tzOffsetMinutes.value
        : this.tzOffsetMinutes,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
    consentVersion: consentVersion.present
        ? consentVersion.value
        : this.consentVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  InspectionSignoff copyWithCompanion(InspectionSignoffsCompanion data) {
    return InspectionSignoff(
      reportId: data.reportId.present ? data.reportId.value : this.reportId,
      unsignedReason: data.unsignedReason.present
          ? data.unsignedReason.value
          : this.unsignedReason,
      unsignedNotes: data.unsignedNotes.present
          ? data.unsignedNotes.value
          : this.unsignedNotes,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      documentType: data.documentType.present
          ? data.documentType.value
          : this.documentType,
      documentNumber: data.documentNumber.present
          ? data.documentNumber.value
          : this.documentNumber,
      phone: data.phone.present ? data.phone.value : this.phone,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      companyNit: data.companyNit.present
          ? data.companyNit.value
          : this.companyNit,
      signedAt: data.signedAt.present ? data.signedAt.value : this.signedAt,
      tzOffsetMinutes: data.tzOffsetMinutes.present
          ? data.tzOffsetMinutes.value
          : this.tzOffsetMinutes,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      consentVersion: data.consentVersion.present
          ? data.consentVersion.value
          : this.consentVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionSignoff(')
          ..write('reportId: $reportId, ')
          ..write('unsignedReason: $unsignedReason, ')
          ..write('unsignedNotes: $unsignedNotes, ')
          ..write('fullName: $fullName, ')
          ..write('documentType: $documentType, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('phone: $phone, ')
          ..write('capacity: $capacity, ')
          ..write('companyName: $companyName, ')
          ..write('companyNit: $companyNit, ')
          ..write('signedAt: $signedAt, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    reportId,
    unsignedReason,
    unsignedNotes,
    fullName,
    documentType,
    documentNumber,
    phone,
    capacity,
    companyName,
    companyNit,
    signedAt,
    tzOffsetMinutes,
    latitude,
    longitude,
    accuracyM,
    consentVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionSignoff &&
          other.reportId == this.reportId &&
          other.unsignedReason == this.unsignedReason &&
          other.unsignedNotes == this.unsignedNotes &&
          other.fullName == this.fullName &&
          other.documentType == this.documentType &&
          other.documentNumber == this.documentNumber &&
          other.phone == this.phone &&
          other.capacity == this.capacity &&
          other.companyName == this.companyName &&
          other.companyNit == this.companyNit &&
          other.signedAt == this.signedAt &&
          other.tzOffsetMinutes == this.tzOffsetMinutes &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.consentVersion == this.consentVersion &&
          other.createdAt == this.createdAt);
}

class InspectionSignoffsCompanion extends UpdateCompanion<InspectionSignoff> {
  final Value<String> reportId;
  final Value<String?> unsignedReason;
  final Value<String> unsignedNotes;
  final Value<String?> fullName;
  final Value<String?> documentType;
  final Value<String?> documentNumber;
  final Value<String?> phone;
  final Value<String?> capacity;
  final Value<String?> companyName;
  final Value<String?> companyNit;
  final Value<DateTime?> signedAt;
  final Value<int?> tzOffsetMinutes;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyM;
  final Value<int?> consentVersion;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const InspectionSignoffsCompanion({
    this.reportId = const Value.absent(),
    this.unsignedReason = const Value.absent(),
    this.unsignedNotes = const Value.absent(),
    this.fullName = const Value.absent(),
    this.documentType = const Value.absent(),
    this.documentNumber = const Value.absent(),
    this.phone = const Value.absent(),
    this.capacity = const Value.absent(),
    this.companyName = const Value.absent(),
    this.companyNit = const Value.absent(),
    this.signedAt = const Value.absent(),
    this.tzOffsetMinutes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionSignoffsCompanion.insert({
    required String reportId,
    this.unsignedReason = const Value.absent(),
    this.unsignedNotes = const Value.absent(),
    this.fullName = const Value.absent(),
    this.documentType = const Value.absent(),
    this.documentNumber = const Value.absent(),
    this.phone = const Value.absent(),
    this.capacity = const Value.absent(),
    this.companyName = const Value.absent(),
    this.companyNit = const Value.absent(),
    this.signedAt = const Value.absent(),
    this.tzOffsetMinutes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.consentVersion = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : reportId = Value(reportId),
       createdAt = Value(createdAt);
  static Insertable<InspectionSignoff> custom({
    Expression<String>? reportId,
    Expression<String>? unsignedReason,
    Expression<String>? unsignedNotes,
    Expression<String>? fullName,
    Expression<String>? documentType,
    Expression<String>? documentNumber,
    Expression<String>? phone,
    Expression<String>? capacity,
    Expression<String>? companyName,
    Expression<String>? companyNit,
    Expression<DateTime>? signedAt,
    Expression<int>? tzOffsetMinutes,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<int>? consentVersion,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (reportId != null) 'report_id': reportId,
      if (unsignedReason != null) 'unsigned_reason': unsignedReason,
      if (unsignedNotes != null) 'unsigned_notes': unsignedNotes,
      if (fullName != null) 'full_name': fullName,
      if (documentType != null) 'document_type': documentType,
      if (documentNumber != null) 'document_number': documentNumber,
      if (phone != null) 'phone': phone,
      if (capacity != null) 'capacity': capacity,
      if (companyName != null) 'company_name': companyName,
      if (companyNit != null) 'company_nit': companyNit,
      if (signedAt != null) 'signed_at': signedAt,
      if (tzOffsetMinutes != null) 'tz_offset_minutes': tzOffsetMinutes,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (consentVersion != null) 'consent_version': consentVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionSignoffsCompanion copyWith({
    Value<String>? reportId,
    Value<String?>? unsignedReason,
    Value<String>? unsignedNotes,
    Value<String?>? fullName,
    Value<String?>? documentType,
    Value<String?>? documentNumber,
    Value<String?>? phone,
    Value<String?>? capacity,
    Value<String?>? companyName,
    Value<String?>? companyNit,
    Value<DateTime?>? signedAt,
    Value<int?>? tzOffsetMinutes,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyM,
    Value<int?>? consentVersion,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return InspectionSignoffsCompanion(
      reportId: reportId ?? this.reportId,
      unsignedReason: unsignedReason ?? this.unsignedReason,
      unsignedNotes: unsignedNotes ?? this.unsignedNotes,
      fullName: fullName ?? this.fullName,
      documentType: documentType ?? this.documentType,
      documentNumber: documentNumber ?? this.documentNumber,
      phone: phone ?? this.phone,
      capacity: capacity ?? this.capacity,
      companyName: companyName ?? this.companyName,
      companyNit: companyNit ?? this.companyNit,
      signedAt: signedAt ?? this.signedAt,
      tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      consentVersion: consentVersion ?? this.consentVersion,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    if (unsignedReason.present) {
      map['unsigned_reason'] = Variable<String>(unsignedReason.value);
    }
    if (unsignedNotes.present) {
      map['unsigned_notes'] = Variable<String>(unsignedNotes.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (documentType.present) {
      map['document_type'] = Variable<String>(documentType.value);
    }
    if (documentNumber.present) {
      map['document_number'] = Variable<String>(documentNumber.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<String>(capacity.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (companyNit.present) {
      map['company_nit'] = Variable<String>(companyNit.value);
    }
    if (signedAt.present) {
      map['signed_at'] = Variable<DateTime>(signedAt.value);
    }
    if (tzOffsetMinutes.present) {
      map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (consentVersion.present) {
      map['consent_version'] = Variable<int>(consentVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionSignoffsCompanion(')
          ..write('reportId: $reportId, ')
          ..write('unsignedReason: $unsignedReason, ')
          ..write('unsignedNotes: $unsignedNotes, ')
          ..write('fullName: $fullName, ')
          ..write('documentType: $documentType, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('phone: $phone, ')
          ..write('capacity: $capacity, ')
          ..write('companyName: $companyName, ')
          ..write('companyNit: $companyNit, ')
          ..write('signedAt: $signedAt, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionSignoffFilesTable extends InspectionSignoffFiles
    with TableInfo<$InspectionSignoffFilesTable, InspectionSignoffFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionSignoffFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inspection_signoffs (report_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadStatusMeta = const VerificationMeta(
    'uploadStatus',
  );
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
    'upload_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportId,
    role,
    localPath,
    mime,
    width,
    height,
    sizeBytes,
    sha256,
    uploadStatus,
    uploadedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_signoff_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionSignoffFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reportIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('upload_status')) {
      context.handle(
        _uploadStatusMeta,
        uploadStatus.isAcceptableOrUnknown(
          data['upload_status']!,
          _uploadStatusMeta,
        ),
      );
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reportId, role},
  ];
  @override
  InspectionSignoffFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionSignoffFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      uploadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_status'],
      )!,
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InspectionSignoffFilesTable createAlias(String alias) {
    return $InspectionSignoffFilesTable(attachedDatabase, alias);
  }
}

class InspectionSignoffFile extends DataClass
    implements Insertable<InspectionSignoffFile> {
  /// UUID que se envía a la API; también el nombre del archivo.
  final String id;
  final String reportId;

  /// `InspectionSignoffFileRole` (`signature` o `photo`).
  final String role;

  /// `inspections/{report}/signoff/{id}.jpg`.
  final String localPath;
  final String mime;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;

  /// `InspectionUploadStatus`, igual que las fotos.
  final String uploadStatus;
  final DateTime? uploadedAt;
  final DateTime createdAt;
  const InspectionSignoffFile({
    required this.id,
    required this.reportId,
    required this.role,
    required this.localPath,
    required this.mime,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
    required this.uploadStatus,
    this.uploadedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_id'] = Variable<String>(reportId);
    map['role'] = Variable<String>(role);
    map['local_path'] = Variable<String>(localPath);
    map['mime'] = Variable<String>(mime);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['upload_status'] = Variable<String>(uploadStatus);
    if (!nullToAbsent || uploadedAt != null) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InspectionSignoffFilesCompanion toCompanion(bool nullToAbsent) {
    return InspectionSignoffFilesCompanion(
      id: Value(id),
      reportId: Value(reportId),
      role: Value(role),
      localPath: Value(localPath),
      mime: Value(mime),
      width: Value(width),
      height: Value(height),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      uploadStatus: Value(uploadStatus),
      uploadedAt: uploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedAt),
      createdAt: Value(createdAt),
    );
  }

  factory InspectionSignoffFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionSignoffFile(
      id: serializer.fromJson<String>(json['id']),
      reportId: serializer.fromJson<String>(json['reportId']),
      role: serializer.fromJson<String>(json['role']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mime: serializer.fromJson<String>(json['mime']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      uploadStatus: serializer.fromJson<String>(json['uploadStatus']),
      uploadedAt: serializer.fromJson<DateTime?>(json['uploadedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportId': serializer.toJson<String>(reportId),
      'role': serializer.toJson<String>(role),
      'localPath': serializer.toJson<String>(localPath),
      'mime': serializer.toJson<String>(mime),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'uploadStatus': serializer.toJson<String>(uploadStatus),
      'uploadedAt': serializer.toJson<DateTime?>(uploadedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InspectionSignoffFile copyWith({
    String? id,
    String? reportId,
    String? role,
    String? localPath,
    String? mime,
    int? width,
    int? height,
    int? sizeBytes,
    String? sha256,
    String? uploadStatus,
    Value<DateTime?> uploadedAt = const Value.absent(),
    DateTime? createdAt,
  }) => InspectionSignoffFile(
    id: id ?? this.id,
    reportId: reportId ?? this.reportId,
    role: role ?? this.role,
    localPath: localPath ?? this.localPath,
    mime: mime ?? this.mime,
    width: width ?? this.width,
    height: height ?? this.height,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    uploadStatus: uploadStatus ?? this.uploadStatus,
    uploadedAt: uploadedAt.present ? uploadedAt.value : this.uploadedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  InspectionSignoffFile copyWithCompanion(
    InspectionSignoffFilesCompanion data,
  ) {
    return InspectionSignoffFile(
      id: data.id.present ? data.id.value : this.id,
      reportId: data.reportId.present ? data.reportId.value : this.reportId,
      role: data.role.present ? data.role.value : this.role,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mime: data.mime.present ? data.mime.value : this.mime,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionSignoffFile(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('role: $role, ')
          ..write('localPath: $localPath, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reportId,
    role,
    localPath,
    mime,
    width,
    height,
    sizeBytes,
    sha256,
    uploadStatus,
    uploadedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionSignoffFile &&
          other.id == this.id &&
          other.reportId == this.reportId &&
          other.role == this.role &&
          other.localPath == this.localPath &&
          other.mime == this.mime &&
          other.width == this.width &&
          other.height == this.height &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.uploadStatus == this.uploadStatus &&
          other.uploadedAt == this.uploadedAt &&
          other.createdAt == this.createdAt);
}

class InspectionSignoffFilesCompanion
    extends UpdateCompanion<InspectionSignoffFile> {
  final Value<String> id;
  final Value<String> reportId;
  final Value<String> role;
  final Value<String> localPath;
  final Value<String> mime;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<String> uploadStatus;
  final Value<DateTime?> uploadedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const InspectionSignoffFilesCompanion({
    this.id = const Value.absent(),
    this.reportId = const Value.absent(),
    this.role = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mime = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspectionSignoffFilesCompanion.insert({
    required String id,
    required String reportId,
    required String role,
    required String localPath,
    required String mime,
    required int width,
    required int height,
    required int sizeBytes,
    required String sha256,
    this.uploadStatus = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportId = Value(reportId),
       role = Value(role),
       localPath = Value(localPath),
       mime = Value(mime),
       width = Value(width),
       height = Value(height),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       createdAt = Value(createdAt);
  static Insertable<InspectionSignoffFile> custom({
    Expression<String>? id,
    Expression<String>? reportId,
    Expression<String>? role,
    Expression<String>? localPath,
    Expression<String>? mime,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<String>? uploadStatus,
    Expression<DateTime>? uploadedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportId != null) 'report_id': reportId,
      if (role != null) 'role': role,
      if (localPath != null) 'local_path': localPath,
      if (mime != null) 'mime': mime,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspectionSignoffFilesCompanion copyWith({
    Value<String>? id,
    Value<String>? reportId,
    Value<String>? role,
    Value<String>? localPath,
    Value<String>? mime,
    Value<int>? width,
    Value<int>? height,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<String>? uploadStatus,
    Value<DateTime?>? uploadedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return InspectionSignoffFilesCompanion(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      role: role ?? this.role,
      localPath: localPath ?? this.localPath,
      mime: mime ?? this.mime,
      width: width ?? this.width,
      height: height ?? this.height,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionSignoffFilesCompanion(')
          ..write('id: $id, ')
          ..write('reportId: $reportId, ')
          ..write('role: $role, ')
          ..write('localPath: $localPath, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspectionConsentsTable extends InspectionConsents
    with TableInfo<$InspectionConsentsTable, InspectionConsent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspectionConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    title,
    body,
    publishedAt,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspection_consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<InspectionConsent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  InspectionConsent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspectionConsent(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $InspectionConsentsTable createAlias(String alias) {
    return $InspectionConsentsTable(attachedDatabase, alias);
  }
}

class InspectionConsent extends DataClass
    implements Insertable<InspectionConsent> {
  final int version;
  final String title;

  /// Párrafos separados por una línea en blanco.
  final String body;
  final DateTime? publishedAt;

  /// Cuándo la trajo la app: la más reciente es la vigente.
  final DateTime fetchedAt;
  const InspectionConsent({
    required this.version,
    required this.title,
    required this.body,
    this.publishedAt,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || publishedAt != null) {
      map['published_at'] = Variable<DateTime>(publishedAt);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  InspectionConsentsCompanion toCompanion(bool nullToAbsent) {
    return InspectionConsentsCompanion(
      version: Value(version),
      title: Value(title),
      body: Value(body),
      publishedAt: publishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedAt),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory InspectionConsent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspectionConsent(
      version: serializer.fromJson<int>(json['version']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      publishedAt: serializer.fromJson<DateTime?>(json['publishedAt']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'publishedAt': serializer.toJson<DateTime?>(publishedAt),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  InspectionConsent copyWith({
    int? version,
    String? title,
    String? body,
    Value<DateTime?> publishedAt = const Value.absent(),
    DateTime? fetchedAt,
  }) => InspectionConsent(
    version: version ?? this.version,
    title: title ?? this.title,
    body: body ?? this.body,
    publishedAt: publishedAt.present ? publishedAt.value : this.publishedAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  InspectionConsent copyWithCompanion(InspectionConsentsCompanion data) {
    return InspectionConsent(
      version: data.version.present ? data.version.value : this.version,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspectionConsent(')
          ..write('version: $version, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, title, body, publishedAt, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspectionConsent &&
          other.version == this.version &&
          other.title == this.title &&
          other.body == this.body &&
          other.publishedAt == this.publishedAt &&
          other.fetchedAt == this.fetchedAt);
}

class InspectionConsentsCompanion extends UpdateCompanion<InspectionConsent> {
  final Value<int> version;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime?> publishedAt;
  final Value<DateTime> fetchedAt;
  const InspectionConsentsCompanion({
    this.version = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  InspectionConsentsCompanion.insert({
    this.version = const Value.absent(),
    required String title,
    required String body,
    this.publishedAt = const Value.absent(),
    required DateTime fetchedAt,
  }) : title = Value(title),
       body = Value(body),
       fetchedAt = Value(fetchedAt);
  static Insertable<InspectionConsent> custom({
    Expression<int>? version,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? publishedAt,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (publishedAt != null) 'published_at': publishedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  InspectionConsentsCompanion copyWith({
    Value<int>? version,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime?>? publishedAt,
    Value<DateTime>? fetchedAt,
  }) {
    return InspectionConsentsCompanion(
      version: version ?? this.version,
      title: title ?? this.title,
      body: body ?? this.body,
      publishedAt: publishedAt ?? this.publishedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspectionConsentsCompanion(')
          ..write('version: $version, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $InspectionReportsTable inspectionReports =
      $InspectionReportsTable(this);
  late final $InspectionAreasTable inspectionAreas = $InspectionAreasTable(
    this,
  );
  late final $InspectionItemsTable inspectionItems = $InspectionItemsTable(
    this,
  );
  late final $InspectionMediaItemsTable inspectionMediaItems =
      $InspectionMediaItemsTable(this);
  late final $InspectionSignoffsTable inspectionSignoffs =
      $InspectionSignoffsTable(this);
  late final $InspectionSignoffFilesTable inspectionSignoffFiles =
      $InspectionSignoffFilesTable(this);
  late final $InspectionConsentsTable inspectionConsents =
      $InspectionConsentsTable(this);
  late final Index idxInspectionReportsAdvisor = Index(
    'idx_inspection_reports_advisor',
    'CREATE INDEX idx_inspection_reports_advisor ON inspection_reports (advisor_id)',
  );
  late final Index idxInspectionAreasReport = Index(
    'idx_inspection_areas_report',
    'CREATE INDEX idx_inspection_areas_report ON inspection_areas (report_id)',
  );
  late final Index idxInspectionItemsReport = Index(
    'idx_inspection_items_report',
    'CREATE INDEX idx_inspection_items_report ON inspection_items (report_id)',
  );
  late final Index idxInspectionMediaReport = Index(
    'idx_inspection_media_report',
    'CREATE INDEX idx_inspection_media_report ON inspection_media (report_id)',
  );
  late final Index idxInspectionMediaArea = Index(
    'idx_inspection_media_area',
    'CREATE INDEX idx_inspection_media_area ON inspection_media (area_id)',
  );
  late final InspectionDao inspectionDao = InspectionDao(this as AppDatabase);
  late final InspectionConsentDao inspectionConsentDao = InspectionConsentDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    inspectionReports,
    inspectionAreas,
    inspectionItems,
    inspectionMediaItems,
    inspectionSignoffs,
    inspectionSignoffFiles,
    inspectionConsents,
    idxInspectionReportsAdvisor,
    idxInspectionAreasReport,
    idxInspectionItemsReport,
    idxInspectionMediaReport,
    idxInspectionMediaArea,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_reports',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_areas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_reports',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_areas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_reports',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_areas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_media', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_reports',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inspection_signoffs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inspection_signoffs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('inspection_signoff_files', kind: UpdateKind.delete),
      ],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$InspectionReportsTableCreateCompanionBuilder =
    InspectionReportsCompanion Function({
      required String id,
      Value<String> reportType,
      Value<String> status,
      Value<String?> propertyIdWasi,
      Value<String?> propertyReference,
      required String propertyLabel,
      Value<String?> unitLabel,
      Value<String> generalNotes,
      required int advisorId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> completedAt,
      Value<DateTime?> syncedAt,
      Value<String?> contractNumber,
      Value<int> checklistVersion,
      Value<int?> keysCount,
      Value<int?> remotesCount,
      Value<int?> cardsCount,
      Value<String> accessNotes,
      Value<bool> hasWater,
      Value<bool> hasEnergy,
      Value<bool> hasGas,
      Value<String> syncStatus,
      Value<int?> remoteRevision,
      Value<int> syncAttempts,
      Value<DateTime?> lastSyncAttemptAt,
      Value<String?> syncError,
      Value<int> rowid,
    });
typedef $$InspectionReportsTableUpdateCompanionBuilder =
    InspectionReportsCompanion Function({
      Value<String> id,
      Value<String> reportType,
      Value<String> status,
      Value<String?> propertyIdWasi,
      Value<String?> propertyReference,
      Value<String> propertyLabel,
      Value<String?> unitLabel,
      Value<String> generalNotes,
      Value<int> advisorId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> completedAt,
      Value<DateTime?> syncedAt,
      Value<String?> contractNumber,
      Value<int> checklistVersion,
      Value<int?> keysCount,
      Value<int?> remotesCount,
      Value<int?> cardsCount,
      Value<String> accessNotes,
      Value<bool> hasWater,
      Value<bool> hasEnergy,
      Value<bool> hasGas,
      Value<String> syncStatus,
      Value<int?> remoteRevision,
      Value<int> syncAttempts,
      Value<DateTime?> lastSyncAttemptAt,
      Value<String?> syncError,
      Value<int> rowid,
    });

final class $$InspectionReportsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InspectionReportsTable,
          InspectionReport
        > {
  $$InspectionReportsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$InspectionAreasTable, List<InspectionArea>>
  _inspectionAreasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inspectionAreas,
    aliasName: 'inspection_reports__id__inspection_areas__report_id',
  );

  $$InspectionAreasTableProcessedTableManager get inspectionAreasRefs {
    final manager = $$InspectionAreasTableTableManager(
      $_db,
      $_db.inspectionAreas,
    ).filter((f) => f.reportId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionAreasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InspectionItemsTable, List<InspectionItem>>
  _inspectionItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inspectionItems,
    aliasName: 'inspection_reports__id__inspection_items__report_id',
  );

  $$InspectionItemsTableProcessedTableManager get inspectionItemsRefs {
    final manager = $$InspectionItemsTableTableManager(
      $_db,
      $_db.inspectionItems,
    ).filter((f) => f.reportId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InspectionMediaItemsTable, List<InspectionMedia>>
  _inspectionMediaItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inspectionMediaItems,
        aliasName: 'inspection_reports__id__inspection_media__report_id',
      );

  $$InspectionMediaItemsTableProcessedTableManager
  get inspectionMediaItemsRefs {
    final manager = $$InspectionMediaItemsTableTableManager(
      $_db,
      $_db.inspectionMediaItems,
    ).filter((f) => f.reportId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionMediaItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InspectionSignoffsTable, List<InspectionSignoff>>
  _inspectionSignoffsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inspectionSignoffs,
        aliasName: 'inspection_reports__id__inspection_signoffs__report_id',
      );

  $$InspectionSignoffsTableProcessedTableManager get inspectionSignoffsRefs {
    final manager = $$InspectionSignoffsTableTableManager(
      $_db,
      $_db.inspectionSignoffs,
    ).filter((f) => f.reportId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionSignoffsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InspectionReportsTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionReportsTable> {
  $$InspectionReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get propertyIdWasi => $composableBuilder(
    column: $table.propertyIdWasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get propertyReference => $composableBuilder(
    column: $table.propertyReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get propertyLabel => $composableBuilder(
    column: $table.propertyLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generalNotes => $composableBuilder(
    column: $table.generalNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get advisorId => $composableBuilder(
    column: $table.advisorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contractNumber => $composableBuilder(
    column: $table.contractNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checklistVersion => $composableBuilder(
    column: $table.checklistVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get keysCount => $composableBuilder(
    column: $table.keysCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remotesCount => $composableBuilder(
    column: $table.remotesCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardsCount => $composableBuilder(
    column: $table.cardsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessNotes => $composableBuilder(
    column: $table.accessNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasWater => $composableBuilder(
    column: $table.hasWater,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasEnergy => $composableBuilder(
    column: $table.hasEnergy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasGas => $composableBuilder(
    column: $table.hasGas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAttemptAt => $composableBuilder(
    column: $table.lastSyncAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> inspectionAreasRefs(
    Expression<bool> Function($$InspectionAreasTableFilterComposer f) f,
  ) {
    final $$InspectionAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableFilterComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inspectionItemsRefs(
    Expression<bool> Function($$InspectionItemsTableFilterComposer f) f,
  ) {
    final $$InspectionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inspectionMediaItemsRefs(
    Expression<bool> Function($$InspectionMediaItemsTableFilterComposer f) f,
  ) {
    final $$InspectionMediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionMediaItems,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionMediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inspectionSignoffsRefs(
    Expression<bool> Function($$InspectionSignoffsTableFilterComposer f) f,
  ) {
    final $$InspectionSignoffsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionSignoffs,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionSignoffsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionSignoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InspectionReportsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionReportsTable> {
  $$InspectionReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get propertyIdWasi => $composableBuilder(
    column: $table.propertyIdWasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get propertyReference => $composableBuilder(
    column: $table.propertyReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get propertyLabel => $composableBuilder(
    column: $table.propertyLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generalNotes => $composableBuilder(
    column: $table.generalNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get advisorId => $composableBuilder(
    column: $table.advisorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contractNumber => $composableBuilder(
    column: $table.contractNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checklistVersion => $composableBuilder(
    column: $table.checklistVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get keysCount => $composableBuilder(
    column: $table.keysCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remotesCount => $composableBuilder(
    column: $table.remotesCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardsCount => $composableBuilder(
    column: $table.cardsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessNotes => $composableBuilder(
    column: $table.accessNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasWater => $composableBuilder(
    column: $table.hasWater,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasEnergy => $composableBuilder(
    column: $table.hasEnergy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasGas => $composableBuilder(
    column: $table.hasGas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAttemptAt => $composableBuilder(
    column: $table.lastSyncAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InspectionReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionReportsTable> {
  $$InspectionReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get propertyIdWasi => $composableBuilder(
    column: $table.propertyIdWasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get propertyReference => $composableBuilder(
    column: $table.propertyReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get propertyLabel => $composableBuilder(
    column: $table.propertyLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<String> get generalNotes => $composableBuilder(
    column: $table.generalNotes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get advisorId =>
      $composableBuilder(column: $table.advisorId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get contractNumber => $composableBuilder(
    column: $table.contractNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checklistVersion => $composableBuilder(
    column: $table.checklistVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get keysCount =>
      $composableBuilder(column: $table.keysCount, builder: (column) => column);

  GeneratedColumn<int> get remotesCount => $composableBuilder(
    column: $table.remotesCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cardsCount => $composableBuilder(
    column: $table.cardsCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessNotes => $composableBuilder(
    column: $table.accessNotes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasWater =>
      $composableBuilder(column: $table.hasWater, builder: (column) => column);

  GeneratedColumn<bool> get hasEnergy =>
      $composableBuilder(column: $table.hasEnergy, builder: (column) => column);

  GeneratedColumn<bool> get hasGas =>
      $composableBuilder(column: $table.hasGas, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAttemptAt => $composableBuilder(
    column: $table.lastSyncAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  Expression<T> inspectionAreasRefs<T extends Object>(
    Expression<T> Function($$InspectionAreasTableAnnotationComposer a) f,
  ) {
    final $$InspectionAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inspectionItemsRefs<T extends Object>(
    Expression<T> Function($$InspectionItemsTableAnnotationComposer a) f,
  ) {
    final $$InspectionItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.reportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inspectionMediaItemsRefs<T extends Object>(
    Expression<T> Function($$InspectionMediaItemsTableAnnotationComposer a) f,
  ) {
    final $$InspectionMediaItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inspectionMediaItems,
          getReferencedColumn: (t) => t.reportId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionMediaItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionMediaItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inspectionSignoffsRefs<T extends Object>(
    Expression<T> Function($$InspectionSignoffsTableAnnotationComposer a) f,
  ) {
    final $$InspectionSignoffsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inspectionSignoffs,
          getReferencedColumn: (t) => t.reportId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionSignoffsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionSignoffs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InspectionReportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionReportsTable,
          InspectionReport,
          $$InspectionReportsTableFilterComposer,
          $$InspectionReportsTableOrderingComposer,
          $$InspectionReportsTableAnnotationComposer,
          $$InspectionReportsTableCreateCompanionBuilder,
          $$InspectionReportsTableUpdateCompanionBuilder,
          (InspectionReport, $$InspectionReportsTableReferences),
          InspectionReport,
          PrefetchHooks Function({
            bool inspectionAreasRefs,
            bool inspectionItemsRefs,
            bool inspectionMediaItemsRefs,
            bool inspectionSignoffsRefs,
          })
        > {
  $$InspectionReportsTableTableManager(
    _$AppDatabase db,
    $InspectionReportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspectionReportsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> propertyIdWasi = const Value.absent(),
                Value<String?> propertyReference = const Value.absent(),
                Value<String> propertyLabel = const Value.absent(),
                Value<String?> unitLabel = const Value.absent(),
                Value<String> generalNotes = const Value.absent(),
                Value<int> advisorId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> contractNumber = const Value.absent(),
                Value<int> checklistVersion = const Value.absent(),
                Value<int?> keysCount = const Value.absent(),
                Value<int?> remotesCount = const Value.absent(),
                Value<int?> cardsCount = const Value.absent(),
                Value<String> accessNotes = const Value.absent(),
                Value<bool> hasWater = const Value.absent(),
                Value<bool> hasEnergy = const Value.absent(),
                Value<bool> hasGas = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int?> remoteRevision = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<DateTime?> lastSyncAttemptAt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionReportsCompanion(
                id: id,
                reportType: reportType,
                status: status,
                propertyIdWasi: propertyIdWasi,
                propertyReference: propertyReference,
                propertyLabel: propertyLabel,
                unitLabel: unitLabel,
                generalNotes: generalNotes,
                advisorId: advisorId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                syncedAt: syncedAt,
                contractNumber: contractNumber,
                checklistVersion: checklistVersion,
                keysCount: keysCount,
                remotesCount: remotesCount,
                cardsCount: cardsCount,
                accessNotes: accessNotes,
                hasWater: hasWater,
                hasEnergy: hasEnergy,
                hasGas: hasGas,
                syncStatus: syncStatus,
                remoteRevision: remoteRevision,
                syncAttempts: syncAttempts,
                lastSyncAttemptAt: lastSyncAttemptAt,
                syncError: syncError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> reportType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> propertyIdWasi = const Value.absent(),
                Value<String?> propertyReference = const Value.absent(),
                required String propertyLabel,
                Value<String?> unitLabel = const Value.absent(),
                Value<String> generalNotes = const Value.absent(),
                required int advisorId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> contractNumber = const Value.absent(),
                Value<int> checklistVersion = const Value.absent(),
                Value<int?> keysCount = const Value.absent(),
                Value<int?> remotesCount = const Value.absent(),
                Value<int?> cardsCount = const Value.absent(),
                Value<String> accessNotes = const Value.absent(),
                Value<bool> hasWater = const Value.absent(),
                Value<bool> hasEnergy = const Value.absent(),
                Value<bool> hasGas = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int?> remoteRevision = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<DateTime?> lastSyncAttemptAt = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionReportsCompanion.insert(
                id: id,
                reportType: reportType,
                status: status,
                propertyIdWasi: propertyIdWasi,
                propertyReference: propertyReference,
                propertyLabel: propertyLabel,
                unitLabel: unitLabel,
                generalNotes: generalNotes,
                advisorId: advisorId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                syncedAt: syncedAt,
                contractNumber: contractNumber,
                checklistVersion: checklistVersion,
                keysCount: keysCount,
                remotesCount: remotesCount,
                cardsCount: cardsCount,
                accessNotes: accessNotes,
                hasWater: hasWater,
                hasEnergy: hasEnergy,
                hasGas: hasGas,
                syncStatus: syncStatus,
                remoteRevision: remoteRevision,
                syncAttempts: syncAttempts,
                lastSyncAttemptAt: lastSyncAttemptAt,
                syncError: syncError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InspectionReportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                inspectionAreasRefs = false,
                inspectionItemsRefs = false,
                inspectionMediaItemsRefs = false,
                inspectionSignoffsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (inspectionAreasRefs) db.inspectionAreas,
                    if (inspectionItemsRefs) db.inspectionItems,
                    if (inspectionMediaItemsRefs) db.inspectionMediaItems,
                    if (inspectionSignoffsRefs) db.inspectionSignoffs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (inspectionAreasRefs)
                        await $_getPrefetchedData<
                          InspectionReport,
                          $InspectionReportsTable,
                          InspectionArea
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionReportsTableReferences
                              ._inspectionAreasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionReportsTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionAreasRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.reportId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inspectionItemsRefs)
                        await $_getPrefetchedData<
                          InspectionReport,
                          $InspectionReportsTable,
                          InspectionItem
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionReportsTableReferences
                              ._inspectionItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionReportsTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.reportId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inspectionMediaItemsRefs)
                        await $_getPrefetchedData<
                          InspectionReport,
                          $InspectionReportsTable,
                          InspectionMedia
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionReportsTableReferences
                              ._inspectionMediaItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionReportsTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionMediaItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.reportId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inspectionSignoffsRefs)
                        await $_getPrefetchedData<
                          InspectionReport,
                          $InspectionReportsTable,
                          InspectionSignoff
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionReportsTableReferences
                              ._inspectionSignoffsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionReportsTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionSignoffsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.reportId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InspectionReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionReportsTable,
      InspectionReport,
      $$InspectionReportsTableFilterComposer,
      $$InspectionReportsTableOrderingComposer,
      $$InspectionReportsTableAnnotationComposer,
      $$InspectionReportsTableCreateCompanionBuilder,
      $$InspectionReportsTableUpdateCompanionBuilder,
      (InspectionReport, $$InspectionReportsTableReferences),
      InspectionReport,
      PrefetchHooks Function({
        bool inspectionAreasRefs,
        bool inspectionItemsRefs,
        bool inspectionMediaItemsRefs,
        bool inspectionSignoffsRefs,
      })
    >;
typedef $$InspectionAreasTableCreateCompanionBuilder =
    InspectionAreasCompanion Function({
      required String id,
      required String reportId,
      required String areaType,
      Value<int> instanceNumber,
      required String displayName,
      required int position,
      Value<bool> isRequired,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InspectionAreasTableUpdateCompanionBuilder =
    InspectionAreasCompanion Function({
      Value<String> id,
      Value<String> reportId,
      Value<String> areaType,
      Value<int> instanceNumber,
      Value<String> displayName,
      Value<int> position,
      Value<bool> isRequired,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$InspectionAreasTableReferences
    extends
        BaseReferences<_$AppDatabase, $InspectionAreasTable, InspectionArea> {
  $$InspectionAreasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InspectionReportsTable _reportIdTable(_$AppDatabase db) => db
      .inspectionReports
      .createAlias('inspection_areas__report_id__inspection_reports__id');

  $$InspectionReportsTableProcessedTableManager get reportId {
    final $_column = $_itemColumn<String>('report_id')!;

    final manager = $$InspectionReportsTableTableManager(
      $_db,
      $_db.inspectionReports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$InspectionItemsTable, List<InspectionItem>>
  _inspectionItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inspectionItems,
    aliasName: 'inspection_areas__id__inspection_items__area_id',
  );

  $$InspectionItemsTableProcessedTableManager get inspectionItemsRefs {
    final manager = $$InspectionItemsTableTableManager(
      $_db,
      $_db.inspectionItems,
    ).filter((f) => f.areaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InspectionMediaItemsTable, List<InspectionMedia>>
  _inspectionMediaItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inspectionMediaItems,
        aliasName: 'inspection_areas__id__inspection_media__area_id',
      );

  $$InspectionMediaItemsTableProcessedTableManager
  get inspectionMediaItemsRefs {
    final manager = $$InspectionMediaItemsTableTableManager(
      $_db,
      $_db.inspectionMediaItems,
    ).filter((f) => f.areaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionMediaItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InspectionAreasTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionAreasTable> {
  $$InspectionAreasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaType => $composableBuilder(
    column: $table.areaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get instanceNumber => $composableBuilder(
    column: $table.instanceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InspectionReportsTableFilterComposer get reportId {
    final $$InspectionReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> inspectionItemsRefs(
    Expression<bool> Function($$InspectionItemsTableFilterComposer f) f,
  ) {
    final $$InspectionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.areaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inspectionMediaItemsRefs(
    Expression<bool> Function($$InspectionMediaItemsTableFilterComposer f) f,
  ) {
    final $$InspectionMediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionMediaItems,
      getReferencedColumn: (t) => t.areaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionMediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InspectionAreasTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionAreasTable> {
  $$InspectionAreasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaType => $composableBuilder(
    column: $table.areaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get instanceNumber => $composableBuilder(
    column: $table.instanceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InspectionReportsTableOrderingComposer get reportId {
    final $$InspectionReportsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionAreasTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionAreasTable> {
  $$InspectionAreasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get areaType =>
      $composableBuilder(column: $table.areaType, builder: (column) => column);

  GeneratedColumn<int> get instanceNumber => $composableBuilder(
    column: $table.instanceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InspectionReportsTableAnnotationComposer get reportId {
    final $$InspectionReportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reportId,
          referencedTable: $db.inspectionReports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionReportsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionReports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> inspectionItemsRefs<T extends Object>(
    Expression<T> Function($$InspectionItemsTableAnnotationComposer a) f,
  ) {
    final $$InspectionItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.areaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inspectionMediaItemsRefs<T extends Object>(
    Expression<T> Function($$InspectionMediaItemsTableAnnotationComposer a) f,
  ) {
    final $$InspectionMediaItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inspectionMediaItems,
          getReferencedColumn: (t) => t.areaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionMediaItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionMediaItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InspectionAreasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionAreasTable,
          InspectionArea,
          $$InspectionAreasTableFilterComposer,
          $$InspectionAreasTableOrderingComposer,
          $$InspectionAreasTableAnnotationComposer,
          $$InspectionAreasTableCreateCompanionBuilder,
          $$InspectionAreasTableUpdateCompanionBuilder,
          (InspectionArea, $$InspectionAreasTableReferences),
          InspectionArea,
          PrefetchHooks Function({
            bool reportId,
            bool inspectionItemsRefs,
            bool inspectionMediaItemsRefs,
          })
        > {
  $$InspectionAreasTableTableManager(
    _$AppDatabase db,
    $InspectionAreasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionAreasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionAreasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspectionAreasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportId = const Value.absent(),
                Value<String> areaType = const Value.absent(),
                Value<int> instanceNumber = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionAreasCompanion(
                id: id,
                reportId: reportId,
                areaType: areaType,
                instanceNumber: instanceNumber,
                displayName: displayName,
                position: position,
                isRequired: isRequired,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reportId,
                required String areaType,
                Value<int> instanceNumber = const Value.absent(),
                required String displayName,
                required int position,
                Value<bool> isRequired = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InspectionAreasCompanion.insert(
                id: id,
                reportId: reportId,
                areaType: areaType,
                instanceNumber: instanceNumber,
                displayName: displayName,
                position: position,
                isRequired: isRequired,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InspectionAreasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                reportId = false,
                inspectionItemsRefs = false,
                inspectionMediaItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (inspectionItemsRefs) db.inspectionItems,
                    if (inspectionMediaItemsRefs) db.inspectionMediaItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (reportId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.reportId,
                                    referencedTable:
                                        $$InspectionAreasTableReferences
                                            ._reportIdTable(db),
                                    referencedColumn:
                                        $$InspectionAreasTableReferences
                                            ._reportIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (inspectionItemsRefs)
                        await $_getPrefetchedData<
                          InspectionArea,
                          $InspectionAreasTable,
                          InspectionItem
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionAreasTableReferences
                              ._inspectionItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionAreasTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.areaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inspectionMediaItemsRefs)
                        await $_getPrefetchedData<
                          InspectionArea,
                          $InspectionAreasTable,
                          InspectionMedia
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionAreasTableReferences
                              ._inspectionMediaItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionAreasTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionMediaItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.areaId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InspectionAreasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionAreasTable,
      InspectionArea,
      $$InspectionAreasTableFilterComposer,
      $$InspectionAreasTableOrderingComposer,
      $$InspectionAreasTableAnnotationComposer,
      $$InspectionAreasTableCreateCompanionBuilder,
      $$InspectionAreasTableUpdateCompanionBuilder,
      (InspectionArea, $$InspectionAreasTableReferences),
      InspectionArea,
      PrefetchHooks Function({
        bool reportId,
        bool inspectionItemsRefs,
        bool inspectionMediaItemsRefs,
      })
    >;
typedef $$InspectionItemsTableCreateCompanionBuilder =
    InspectionItemsCompanion Function({
      required String id,
      required String reportId,
      required String areaId,
      required String itemSlug,
      required int position,
      Value<String?> condition,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InspectionItemsTableUpdateCompanionBuilder =
    InspectionItemsCompanion Function({
      Value<String> id,
      Value<String> reportId,
      Value<String> areaId,
      Value<String> itemSlug,
      Value<int> position,
      Value<String?> condition,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$InspectionItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InspectionItemsTable, InspectionItem> {
  $$InspectionItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InspectionReportsTable _reportIdTable(_$AppDatabase db) => db
      .inspectionReports
      .createAlias('inspection_items__report_id__inspection_reports__id');

  $$InspectionReportsTableProcessedTableManager get reportId {
    final $_column = $_itemColumn<String>('report_id')!;

    final manager = $$InspectionReportsTableTableManager(
      $_db,
      $_db.inspectionReports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InspectionAreasTable _areaIdTable(_$AppDatabase db) => db
      .inspectionAreas
      .createAlias('inspection_items__area_id__inspection_areas__id');

  $$InspectionAreasTableProcessedTableManager get areaId {
    final $_column = $_itemColumn<String>('area_id')!;

    final manager = $$InspectionAreasTableTableManager(
      $_db,
      $_db.inspectionAreas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_areaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$InspectionMediaItemsTable, List<InspectionMedia>>
  _inspectionMediaItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inspectionMediaItems,
        aliasName: 'inspection_items__id__inspection_media__item_id',
      );

  $$InspectionMediaItemsTableProcessedTableManager
  get inspectionMediaItemsRefs {
    final manager = $$InspectionMediaItemsTableTableManager(
      $_db,
      $_db.inspectionMediaItems,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inspectionMediaItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InspectionItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionItemsTable> {
  $$InspectionItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemSlug => $composableBuilder(
    column: $table.itemSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InspectionReportsTableFilterComposer get reportId {
    final $$InspectionReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionAreasTableFilterComposer get areaId {
    final $$InspectionAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableFilterComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> inspectionMediaItemsRefs(
    Expression<bool> Function($$InspectionMediaItemsTableFilterComposer f) f,
  ) {
    final $$InspectionMediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inspectionMediaItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionMediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InspectionItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionItemsTable> {
  $$InspectionItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemSlug => $composableBuilder(
    column: $table.itemSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InspectionReportsTableOrderingComposer get reportId {
    final $$InspectionReportsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionAreasTableOrderingComposer get areaId {
    final $$InspectionAreasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionItemsTable> {
  $$InspectionItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemSlug =>
      $composableBuilder(column: $table.itemSlug, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InspectionReportsTableAnnotationComposer get reportId {
    final $$InspectionReportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reportId,
          referencedTable: $db.inspectionReports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionReportsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionReports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$InspectionAreasTableAnnotationComposer get areaId {
    final $$InspectionAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> inspectionMediaItemsRefs<T extends Object>(
    Expression<T> Function($$InspectionMediaItemsTableAnnotationComposer a) f,
  ) {
    final $$InspectionMediaItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inspectionMediaItems,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionMediaItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionMediaItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InspectionItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionItemsTable,
          InspectionItem,
          $$InspectionItemsTableFilterComposer,
          $$InspectionItemsTableOrderingComposer,
          $$InspectionItemsTableAnnotationComposer,
          $$InspectionItemsTableCreateCompanionBuilder,
          $$InspectionItemsTableUpdateCompanionBuilder,
          (InspectionItem, $$InspectionItemsTableReferences),
          InspectionItem,
          PrefetchHooks Function({
            bool reportId,
            bool areaId,
            bool inspectionMediaItemsRefs,
          })
        > {
  $$InspectionItemsTableTableManager(
    _$AppDatabase db,
    $InspectionItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspectionItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportId = const Value.absent(),
                Value<String> areaId = const Value.absent(),
                Value<String> itemSlug = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> condition = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionItemsCompanion(
                id: id,
                reportId: reportId,
                areaId: areaId,
                itemSlug: itemSlug,
                position: position,
                condition: condition,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reportId,
                required String areaId,
                required String itemSlug,
                required int position,
                Value<String?> condition = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InspectionItemsCompanion.insert(
                id: id,
                reportId: reportId,
                areaId: areaId,
                itemSlug: itemSlug,
                position: position,
                condition: condition,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InspectionItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                reportId = false,
                areaId = false,
                inspectionMediaItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (inspectionMediaItemsRefs) db.inspectionMediaItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (reportId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.reportId,
                                    referencedTable:
                                        $$InspectionItemsTableReferences
                                            ._reportIdTable(db),
                                    referencedColumn:
                                        $$InspectionItemsTableReferences
                                            ._reportIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (areaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.areaId,
                                    referencedTable:
                                        $$InspectionItemsTableReferences
                                            ._areaIdTable(db),
                                    referencedColumn:
                                        $$InspectionItemsTableReferences
                                            ._areaIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (inspectionMediaItemsRefs)
                        await $_getPrefetchedData<
                          InspectionItem,
                          $InspectionItemsTable,
                          InspectionMedia
                        >(
                          currentTable: table,
                          referencedTable: $$InspectionItemsTableReferences
                              ._inspectionMediaItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InspectionItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).inspectionMediaItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InspectionItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionItemsTable,
      InspectionItem,
      $$InspectionItemsTableFilterComposer,
      $$InspectionItemsTableOrderingComposer,
      $$InspectionItemsTableAnnotationComposer,
      $$InspectionItemsTableCreateCompanionBuilder,
      $$InspectionItemsTableUpdateCompanionBuilder,
      (InspectionItem, $$InspectionItemsTableReferences),
      InspectionItem,
      PrefetchHooks Function({
        bool reportId,
        bool areaId,
        bool inspectionMediaItemsRefs,
      })
    >;
typedef $$InspectionMediaItemsTableCreateCompanionBuilder =
    InspectionMediaItemsCompanion Function({
      required String id,
      required String reportId,
      required String areaId,
      Value<String> kind,
      required String localPath,
      required String mime,
      required int width,
      required int height,
      required int sizeBytes,
      required String sha256,
      required int position,
      Value<String?> label,
      Value<String> caption,
      required DateTime capturedAt,
      required int tzOffsetMinutes,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyM,
      Value<String> uploadStatus,
      Value<String?> remoteKey,
      Value<DateTime?> uploadedAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> itemId,
      Value<String?> shotSlot,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InspectionMediaItemsTableUpdateCompanionBuilder =
    InspectionMediaItemsCompanion Function({
      Value<String> id,
      Value<String> reportId,
      Value<String> areaId,
      Value<String> kind,
      Value<String> localPath,
      Value<String> mime,
      Value<int> width,
      Value<int> height,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<int> position,
      Value<String?> label,
      Value<String> caption,
      Value<DateTime> capturedAt,
      Value<int> tzOffsetMinutes,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyM,
      Value<String> uploadStatus,
      Value<String?> remoteKey,
      Value<DateTime?> uploadedAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> itemId,
      Value<String?> shotSlot,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$InspectionMediaItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InspectionMediaItemsTable,
          InspectionMedia
        > {
  $$InspectionMediaItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InspectionReportsTable _reportIdTable(_$AppDatabase db) => db
      .inspectionReports
      .createAlias('inspection_media__report_id__inspection_reports__id');

  $$InspectionReportsTableProcessedTableManager get reportId {
    final $_column = $_itemColumn<String>('report_id')!;

    final manager = $$InspectionReportsTableTableManager(
      $_db,
      $_db.inspectionReports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InspectionAreasTable _areaIdTable(_$AppDatabase db) => db
      .inspectionAreas
      .createAlias('inspection_media__area_id__inspection_areas__id');

  $$InspectionAreasTableProcessedTableManager get areaId {
    final $_column = $_itemColumn<String>('area_id')!;

    final manager = $$InspectionAreasTableTableManager(
      $_db,
      $_db.inspectionAreas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_areaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InspectionItemsTable _itemIdTable(_$AppDatabase db) => db
      .inspectionItems
      .createAlias('inspection_media__item_id__inspection_items__id');

  $$InspectionItemsTableProcessedTableManager? get itemId {
    final $_column = $_itemColumn<String>('item_id');
    if ($_column == null) return null;
    final manager = $$InspectionItemsTableTableManager(
      $_db,
      $_db.inspectionItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InspectionMediaItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionMediaItemsTable> {
  $$InspectionMediaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteKey => $composableBuilder(
    column: $table.remoteKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shotSlot => $composableBuilder(
    column: $table.shotSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InspectionReportsTableFilterComposer get reportId {
    final $$InspectionReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionAreasTableFilterComposer get areaId {
    final $$InspectionAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableFilterComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionItemsTableFilterComposer get itemId {
    final $$InspectionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionMediaItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionMediaItemsTable> {
  $$InspectionMediaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteKey => $composableBuilder(
    column: $table.remoteKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shotSlot => $composableBuilder(
    column: $table.shotSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InspectionReportsTableOrderingComposer get reportId {
    final $$InspectionReportsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionAreasTableOrderingComposer get areaId {
    final $$InspectionAreasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionItemsTableOrderingComposer get itemId {
    final $$InspectionItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionMediaItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionMediaItemsTable> {
  $$InspectionMediaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteKey =>
      $composableBuilder(column: $table.remoteKey, builder: (column) => column);

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get shotSlot =>
      $composableBuilder(column: $table.shotSlot, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InspectionReportsTableAnnotationComposer get reportId {
    final $$InspectionReportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reportId,
          referencedTable: $db.inspectionReports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionReportsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionReports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$InspectionAreasTableAnnotationComposer get areaId {
    final $$InspectionAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.inspectionAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InspectionItemsTableAnnotationComposer get itemId {
    final $$InspectionItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.inspectionItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inspectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionMediaItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionMediaItemsTable,
          InspectionMedia,
          $$InspectionMediaItemsTableFilterComposer,
          $$InspectionMediaItemsTableOrderingComposer,
          $$InspectionMediaItemsTableAnnotationComposer,
          $$InspectionMediaItemsTableCreateCompanionBuilder,
          $$InspectionMediaItemsTableUpdateCompanionBuilder,
          (InspectionMedia, $$InspectionMediaItemsTableReferences),
          InspectionMedia,
          PrefetchHooks Function({bool reportId, bool areaId, bool itemId})
        > {
  $$InspectionMediaItemsTableTableManager(
    _$AppDatabase db,
    $InspectionMediaItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionMediaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionMediaItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InspectionMediaItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportId = const Value.absent(),
                Value<String> areaId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<int> tzOffsetMinutes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<String> uploadStatus = const Value.absent(),
                Value<String?> remoteKey = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<String?> shotSlot = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionMediaItemsCompanion(
                id: id,
                reportId: reportId,
                areaId: areaId,
                kind: kind,
                localPath: localPath,
                mime: mime,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                sha256: sha256,
                position: position,
                label: label,
                caption: caption,
                capturedAt: capturedAt,
                tzOffsetMinutes: tzOffsetMinutes,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                uploadStatus: uploadStatus,
                remoteKey: remoteKey,
                uploadedAt: uploadedAt,
                attempts: attempts,
                lastError: lastError,
                itemId: itemId,
                shotSlot: shotSlot,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reportId,
                required String areaId,
                Value<String> kind = const Value.absent(),
                required String localPath,
                required String mime,
                required int width,
                required int height,
                required int sizeBytes,
                required String sha256,
                required int position,
                Value<String?> label = const Value.absent(),
                Value<String> caption = const Value.absent(),
                required DateTime capturedAt,
                required int tzOffsetMinutes,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<String> uploadStatus = const Value.absent(),
                Value<String?> remoteKey = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<String?> shotSlot = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InspectionMediaItemsCompanion.insert(
                id: id,
                reportId: reportId,
                areaId: areaId,
                kind: kind,
                localPath: localPath,
                mime: mime,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                sha256: sha256,
                position: position,
                label: label,
                caption: caption,
                capturedAt: capturedAt,
                tzOffsetMinutes: tzOffsetMinutes,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                uploadStatus: uploadStatus,
                remoteKey: remoteKey,
                uploadedAt: uploadedAt,
                attempts: attempts,
                lastError: lastError,
                itemId: itemId,
                shotSlot: shotSlot,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InspectionMediaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({reportId = false, areaId = false, itemId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (reportId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.reportId,
                                    referencedTable:
                                        $$InspectionMediaItemsTableReferences
                                            ._reportIdTable(db),
                                    referencedColumn:
                                        $$InspectionMediaItemsTableReferences
                                            ._reportIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (areaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.areaId,
                                    referencedTable:
                                        $$InspectionMediaItemsTableReferences
                                            ._areaIdTable(db),
                                    referencedColumn:
                                        $$InspectionMediaItemsTableReferences
                                            ._areaIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (itemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.itemId,
                                    referencedTable:
                                        $$InspectionMediaItemsTableReferences
                                            ._itemIdTable(db),
                                    referencedColumn:
                                        $$InspectionMediaItemsTableReferences
                                            ._itemIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$InspectionMediaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionMediaItemsTable,
      InspectionMedia,
      $$InspectionMediaItemsTableFilterComposer,
      $$InspectionMediaItemsTableOrderingComposer,
      $$InspectionMediaItemsTableAnnotationComposer,
      $$InspectionMediaItemsTableCreateCompanionBuilder,
      $$InspectionMediaItemsTableUpdateCompanionBuilder,
      (InspectionMedia, $$InspectionMediaItemsTableReferences),
      InspectionMedia,
      PrefetchHooks Function({bool reportId, bool areaId, bool itemId})
    >;
typedef $$InspectionSignoffsTableCreateCompanionBuilder =
    InspectionSignoffsCompanion Function({
      required String reportId,
      Value<String?> unsignedReason,
      Value<String> unsignedNotes,
      Value<String?> fullName,
      Value<String?> documentType,
      Value<String?> documentNumber,
      Value<String?> phone,
      Value<String?> capacity,
      Value<String?> companyName,
      Value<String?> companyNit,
      Value<DateTime?> signedAt,
      Value<int?> tzOffsetMinutes,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyM,
      Value<int?> consentVersion,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$InspectionSignoffsTableUpdateCompanionBuilder =
    InspectionSignoffsCompanion Function({
      Value<String> reportId,
      Value<String?> unsignedReason,
      Value<String> unsignedNotes,
      Value<String?> fullName,
      Value<String?> documentType,
      Value<String?> documentNumber,
      Value<String?> phone,
      Value<String?> capacity,
      Value<String?> companyName,
      Value<String?> companyNit,
      Value<DateTime?> signedAt,
      Value<int?> tzOffsetMinutes,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyM,
      Value<int?> consentVersion,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$InspectionSignoffsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InspectionSignoffsTable,
          InspectionSignoff
        > {
  $$InspectionSignoffsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InspectionReportsTable _reportIdTable(_$AppDatabase db) => db
      .inspectionReports
      .createAlias('inspection_signoffs__report_id__inspection_reports__id');

  $$InspectionReportsTableProcessedTableManager get reportId {
    final $_column = $_itemColumn<String>('report_id')!;

    final manager = $$InspectionReportsTableTableManager(
      $_db,
      $_db.inspectionReports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InspectionSignoffsTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionSignoffsTable> {
  $$InspectionSignoffsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get unsignedReason => $composableBuilder(
    column: $table.unsignedReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unsignedNotes => $composableBuilder(
    column: $table.unsignedNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyNit => $composableBuilder(
    column: $table.companyNit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get signedAt => $composableBuilder(
    column: $table.signedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InspectionReportsTableFilterComposer get reportId {
    final $$InspectionReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableFilterComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionSignoffsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionSignoffsTable> {
  $$InspectionSignoffsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get unsignedReason => $composableBuilder(
    column: $table.unsignedReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unsignedNotes => $composableBuilder(
    column: $table.unsignedNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyNit => $composableBuilder(
    column: $table.companyNit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get signedAt => $composableBuilder(
    column: $table.signedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InspectionReportsTableOrderingComposer get reportId {
    final $$InspectionReportsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reportId,
      referencedTable: $db.inspectionReports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InspectionReportsTableOrderingComposer(
            $db: $db,
            $table: $db.inspectionReports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InspectionSignoffsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionSignoffsTable> {
  $$InspectionSignoffsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get unsignedReason => $composableBuilder(
    column: $table.unsignedReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unsignedNotes => $composableBuilder(
    column: $table.unsignedNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companyNit => $composableBuilder(
    column: $table.companyNit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get signedAt =>
      $composableBuilder(column: $table.signedAt, builder: (column) => column);

  GeneratedColumn<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<int> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InspectionReportsTableAnnotationComposer get reportId {
    final $$InspectionReportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reportId,
          referencedTable: $db.inspectionReports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InspectionReportsTableAnnotationComposer(
                $db: $db,
                $table: $db.inspectionReports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$InspectionSignoffsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionSignoffsTable,
          InspectionSignoff,
          $$InspectionSignoffsTableFilterComposer,
          $$InspectionSignoffsTableOrderingComposer,
          $$InspectionSignoffsTableAnnotationComposer,
          $$InspectionSignoffsTableCreateCompanionBuilder,
          $$InspectionSignoffsTableUpdateCompanionBuilder,
          (InspectionSignoff, $$InspectionSignoffsTableReferences),
          InspectionSignoff,
          PrefetchHooks Function({bool reportId})
        > {
  $$InspectionSignoffsTableTableManager(
    _$AppDatabase db,
    $InspectionSignoffsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionSignoffsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionSignoffsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspectionSignoffsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> reportId = const Value.absent(),
                Value<String?> unsignedReason = const Value.absent(),
                Value<String> unsignedNotes = const Value.absent(),
                Value<String?> fullName = const Value.absent(),
                Value<String?> documentType = const Value.absent(),
                Value<String?> documentNumber = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> capacity = const Value.absent(),
                Value<String?> companyName = const Value.absent(),
                Value<String?> companyNit = const Value.absent(),
                Value<DateTime?> signedAt = const Value.absent(),
                Value<int?> tzOffsetMinutes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<int?> consentVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionSignoffsCompanion(
                reportId: reportId,
                unsignedReason: unsignedReason,
                unsignedNotes: unsignedNotes,
                fullName: fullName,
                documentType: documentType,
                documentNumber: documentNumber,
                phone: phone,
                capacity: capacity,
                companyName: companyName,
                companyNit: companyNit,
                signedAt: signedAt,
                tzOffsetMinutes: tzOffsetMinutes,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                consentVersion: consentVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String reportId,
                Value<String?> unsignedReason = const Value.absent(),
                Value<String> unsignedNotes = const Value.absent(),
                Value<String?> fullName = const Value.absent(),
                Value<String?> documentType = const Value.absent(),
                Value<String?> documentNumber = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> capacity = const Value.absent(),
                Value<String?> companyName = const Value.absent(),
                Value<String?> companyNit = const Value.absent(),
                Value<DateTime?> signedAt = const Value.absent(),
                Value<int?> tzOffsetMinutes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<int?> consentVersion = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => InspectionSignoffsCompanion.insert(
                reportId: reportId,
                unsignedReason: unsignedReason,
                unsignedNotes: unsignedNotes,
                fullName: fullName,
                documentType: documentType,
                documentNumber: documentNumber,
                phone: phone,
                capacity: capacity,
                companyName: companyName,
                companyNit: companyNit,
                signedAt: signedAt,
                tzOffsetMinutes: tzOffsetMinutes,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                consentVersion: consentVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InspectionSignoffsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reportId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reportId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.reportId,
                                referencedTable:
                                    $$InspectionSignoffsTableReferences
                                        ._reportIdTable(db),
                                referencedColumn:
                                    $$InspectionSignoffsTableReferences
                                        ._reportIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InspectionSignoffsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionSignoffsTable,
      InspectionSignoff,
      $$InspectionSignoffsTableFilterComposer,
      $$InspectionSignoffsTableOrderingComposer,
      $$InspectionSignoffsTableAnnotationComposer,
      $$InspectionSignoffsTableCreateCompanionBuilder,
      $$InspectionSignoffsTableUpdateCompanionBuilder,
      (InspectionSignoff, $$InspectionSignoffsTableReferences),
      InspectionSignoff,
      PrefetchHooks Function({bool reportId})
    >;
typedef $$InspectionSignoffFilesTableCreateCompanionBuilder =
    InspectionSignoffFilesCompanion Function({
      required String id,
      required String reportId,
      required String role,
      required String localPath,
      required String mime,
      required int width,
      required int height,
      required int sizeBytes,
      required String sha256,
      Value<String> uploadStatus,
      Value<DateTime?> uploadedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$InspectionSignoffFilesTableUpdateCompanionBuilder =
    InspectionSignoffFilesCompanion Function({
      Value<String> id,
      Value<String> reportId,
      Value<String> role,
      Value<String> localPath,
      Value<String> mime,
      Value<int> width,
      Value<int> height,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<String> uploadStatus,
      Value<DateTime?> uploadedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$InspectionSignoffFilesTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionSignoffFilesTable> {
  $$InspectionSignoffFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InspectionSignoffFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionSignoffFilesTable> {
  $$InspectionSignoffFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InspectionSignoffFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionSignoffFilesTable> {
  $$InspectionSignoffFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InspectionSignoffFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionSignoffFilesTable,
          InspectionSignoffFile,
          $$InspectionSignoffFilesTableFilterComposer,
          $$InspectionSignoffFilesTableOrderingComposer,
          $$InspectionSignoffFilesTableAnnotationComposer,
          $$InspectionSignoffFilesTableCreateCompanionBuilder,
          $$InspectionSignoffFilesTableUpdateCompanionBuilder,
          (
            InspectionSignoffFile,
            BaseReferences<
              _$AppDatabase,
              $InspectionSignoffFilesTable,
              InspectionSignoffFile
            >,
          ),
          InspectionSignoffFile,
          PrefetchHooks Function()
        > {
  $$InspectionSignoffFilesTableTableManager(
    _$AppDatabase db,
    $InspectionSignoffFilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionSignoffFilesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InspectionSignoffFilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InspectionSignoffFilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> uploadStatus = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspectionSignoffFilesCompanion(
                id: id,
                reportId: reportId,
                role: role,
                localPath: localPath,
                mime: mime,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                sha256: sha256,
                uploadStatus: uploadStatus,
                uploadedAt: uploadedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reportId,
                required String role,
                required String localPath,
                required String mime,
                required int width,
                required int height,
                required int sizeBytes,
                required String sha256,
                Value<String> uploadStatus = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => InspectionSignoffFilesCompanion.insert(
                id: id,
                reportId: reportId,
                role: role,
                localPath: localPath,
                mime: mime,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                sha256: sha256,
                uploadStatus: uploadStatus,
                uploadedAt: uploadedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InspectionSignoffFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionSignoffFilesTable,
      InspectionSignoffFile,
      $$InspectionSignoffFilesTableFilterComposer,
      $$InspectionSignoffFilesTableOrderingComposer,
      $$InspectionSignoffFilesTableAnnotationComposer,
      $$InspectionSignoffFilesTableCreateCompanionBuilder,
      $$InspectionSignoffFilesTableUpdateCompanionBuilder,
      (
        InspectionSignoffFile,
        BaseReferences<
          _$AppDatabase,
          $InspectionSignoffFilesTable,
          InspectionSignoffFile
        >,
      ),
      InspectionSignoffFile,
      PrefetchHooks Function()
    >;
typedef $$InspectionConsentsTableCreateCompanionBuilder =
    InspectionConsentsCompanion Function({
      Value<int> version,
      required String title,
      required String body,
      Value<DateTime?> publishedAt,
      required DateTime fetchedAt,
    });
typedef $$InspectionConsentsTableUpdateCompanionBuilder =
    InspectionConsentsCompanion Function({
      Value<int> version,
      Value<String> title,
      Value<String> body,
      Value<DateTime?> publishedAt,
      Value<DateTime> fetchedAt,
    });

class $$InspectionConsentsTableFilterComposer
    extends Composer<_$AppDatabase, $InspectionConsentsTable> {
  $$InspectionConsentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InspectionConsentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspectionConsentsTable> {
  $$InspectionConsentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InspectionConsentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspectionConsentsTable> {
  $$InspectionConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$InspectionConsentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspectionConsentsTable,
          InspectionConsent,
          $$InspectionConsentsTableFilterComposer,
          $$InspectionConsentsTableOrderingComposer,
          $$InspectionConsentsTableAnnotationComposer,
          $$InspectionConsentsTableCreateCompanionBuilder,
          $$InspectionConsentsTableUpdateCompanionBuilder,
          (
            InspectionConsent,
            BaseReferences<
              _$AppDatabase,
              $InspectionConsentsTable,
              InspectionConsent
            >,
          ),
          InspectionConsent,
          PrefetchHooks Function()
        > {
  $$InspectionConsentsTableTableManager(
    _$AppDatabase db,
    $InspectionConsentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspectionConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspectionConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspectionConsentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => InspectionConsentsCompanion(
                version: version,
                title: title,
                body: body,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                required String title,
                required String body,
                Value<DateTime?> publishedAt = const Value.absent(),
                required DateTime fetchedAt,
              }) => InspectionConsentsCompanion.insert(
                version: version,
                title: title,
                body: body,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InspectionConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspectionConsentsTable,
      InspectionConsent,
      $$InspectionConsentsTableFilterComposer,
      $$InspectionConsentsTableOrderingComposer,
      $$InspectionConsentsTableAnnotationComposer,
      $$InspectionConsentsTableCreateCompanionBuilder,
      $$InspectionConsentsTableUpdateCompanionBuilder,
      (
        InspectionConsent,
        BaseReferences<
          _$AppDatabase,
          $InspectionConsentsTable,
          InspectionConsent
        >,
      ),
      InspectionConsent,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$InspectionReportsTableTableManager get inspectionReports =>
      $$InspectionReportsTableTableManager(_db, _db.inspectionReports);
  $$InspectionAreasTableTableManager get inspectionAreas =>
      $$InspectionAreasTableTableManager(_db, _db.inspectionAreas);
  $$InspectionItemsTableTableManager get inspectionItems =>
      $$InspectionItemsTableTableManager(_db, _db.inspectionItems);
  $$InspectionMediaItemsTableTableManager get inspectionMediaItems =>
      $$InspectionMediaItemsTableTableManager(_db, _db.inspectionMediaItems);
  $$InspectionSignoffsTableTableManager get inspectionSignoffs =>
      $$InspectionSignoffsTableTableManager(_db, _db.inspectionSignoffs);
  $$InspectionSignoffFilesTableTableManager get inspectionSignoffFiles =>
      $$InspectionSignoffFilesTableTableManager(
        _db,
        _db.inspectionSignoffFiles,
      );
  $$InspectionConsentsTableTableManager get inspectionConsents =>
      $$InspectionConsentsTableTableManager(_db, _db.inspectionConsents);
}
