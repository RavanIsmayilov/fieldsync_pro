import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';

export 'package:fieldsync_pro/core/enums/domain_enums.dart';

mixin SyncMetadataColumns on Table {
  TextColumn get syncStatus => textEnum<SyncStatus>().withDefault(const Constant('pending'))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  IntColumn get serverRevision => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastModifiedAt => dateTime()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
}

@DataClassName('TechnicianEntity')
class Technicians extends Table {
  TextColumn get id => text()();
  TextColumn get fullName => text()();
  TextColumn get email => text()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get skills => text().withDefault(const Constant('[]'))();
  TextColumn get status => textEnum<TechnicianStatus>().withDefault(const Constant('available'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CustomerEntity')
class Customers extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get contactPhone => text().nullable()();
  TextColumn get contactEmail => text().nullable()();
  TextColumn get serviceAddress => text()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WorkOrderEntity')
class WorkOrders extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get referenceNumber => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get customerId => text()();
  TextColumn get assignedTechnicianId => text()();
  TextColumn get priority => textEnum<WorkOrderPriority>()();
  TextColumn get status => textEnum<WorkOrderStatus>()();
  DateTimeColumn get scheduledStart => dateTime()();
  DateTimeColumn get scheduledEnd => dateTime()();
  IntColumn get estimatedDurationMinutes => integer()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get siteAddress => text()();
  BoolColumn get signatureRequired => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get conflictStrategyOverride => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChecklistItemEntity')
class ChecklistItems extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get workOrderId => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get required => boolean().withDefault(const Constant(false))();
  TextColumn get responseType => textEnum<ChecklistResponseType>()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get value => text().nullable()();
  TextColumn get options => text().withDefault(const Constant('[]'))();
  BoolColumn get evidenceRequired => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EvidenceEntity')
class EvidenceItems extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get workOrderId => text()();
  TextColumn get localFilePath => text()();
  TextColumn get remoteUrl => text().nullable()();
  TextColumn get type => textEnum<EvidenceType>()();
  TextColumn get caption => text().nullable()();
  DateTimeColumn get capturedAt => dateTime()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get uploadStatus => textEnum<UploadStatus>().withDefault(const Constant('notUploaded'))();
  RealColumn get uploadProgress => real().withDefault(const Constant(0))();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TimeEntryEntity')
class TimeEntries extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get workOrderId => text()();
  TextColumn get type => textEnum<TimeEntryType>()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WorkOrderNoteEntity')
class WorkOrderNotes extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get workOrderId => text()();
  TextColumn get authorId => text()();
  TextColumn get authorName => text()();
  TextColumn get noteText => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SignatureEntity')
class Signatures extends Table with SyncMetadataColumns {
  TextColumn get id => text()();
  TextColumn get workOrderId => text()();
  TextColumn get localFilePath => text()();
  TextColumn get remoteUrl => text().nullable()();
  TextColumn get signerName => text()();
  BoolColumn get consentConfirmed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get signedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SyncQueueEntry')
class SyncQueueEntries extends Table {
  TextColumn get id => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get entityType => textEnum<QueueEntityType>()();
  TextColumn get entityId => text()();
  TextColumn get operation => textEnum<QueueOperationType>()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  BoolColumn get isFailed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {idempotencyKey},
      ];
}

@DataClassName('ConflictRecordEntity')
class ConflictRecords extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => textEnum<QueueEntityType>()();
  TextColumn get entityId => text()();
  TextColumn get workOrderId => text()();
  TextColumn get fieldName => text()();
  TextColumn get localValue => text()();
  TextColumn get serverValue => text()();
  TextColumn get suggestedStrategy => textEnum<ConflictFieldStrategy>()();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();
  TextColumn get resolvedValue => text().nullable()();
  DateTimeColumn get detectedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
