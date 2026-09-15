import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';

class DemoDataSeeder {
  DemoDataSeeder(this._database);

  final AppDatabase _database;

  Future<bool> isSeeded() async {
    final List<WorkOrderEntity> existing = await _database.workOrderDao.getAllActive();
    return existing.isNotEmpty;
  }

  Future<void> reset() async {
    await _database.clearAllData();
    await seed();
  }

  Future<void> seed() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    const String techAlex = 'tech-001';
    const String techJordan = 'tech-002';
    const String techPriya = 'tech-003';

    await _database.technicianDao.upsertAll([
      const TechnicianEntity(
        id: techAlex,
        fullName: 'Alex Rivera',
        email: 'alex.rivera@fieldsync.demo',
        phone: '+1 (555) 019-2837',
        skills: '["HVAC","Electrical","Preventive Maintenance"]',
        status: TechnicianStatus.available,
      ),
      const TechnicianEntity(
        id: techJordan,
        fullName: 'Jordan Blake',
        email: 'jordan.blake@fieldsync.demo',
        phone: '+1 (555) 042-7710',
        skills: '["Plumbing","HVAC"]',
        status: TechnicianStatus.busy,
      ),
      const TechnicianEntity(
        id: techPriya,
        fullName: 'Priya Nair',
        email: 'priya.nair@fieldsync.demo',
        phone: '+1 (555) 098-1122',
        skills: '["Electrical","Fire Safety"]',
        status: TechnicianStatus.available,
      ),
    ]);

    final List<CustomerEntity> customers = [
      _customer('cust-001', 'Harbor View Offices', '520 Harbor Blvd, Newark, NJ', 40.7357, -74.1724, phone: '+1 (555) 233-1010'),
      _customer('cust-002', 'Northside Medical Center', '18 Grant Ave, Newark, NJ', 40.7484, -74.1591, phone: '+1 (555) 291-8820'),
      _customer('cust-003', 'Riverside Apartments', '900 River Rd, Jersey City, NJ', 40.7178, -74.0431, phone: '+1 (555) 762-4499'),
      _customer('cust-004', 'Union Square Retail', '44 Union Sq, Jersey City, NJ', 40.7282, -74.0776, phone: '+1 (555) 345-9081'),
      _customer('cust-005', 'Lakeside Manufacturing', '77 Lakeside Dr, Elizabeth, NJ', 40.6639, -74.2107, phone: '+1 (555) 519-6633'),
      _customer('cust-006', 'Downtown Fitness Club', '12 Broad St, Newark, NJ', 40.7357, -74.1724, phone: '+1 (555) 887-2244'),
    ];
    await _database.customerDao.upsertAll(customers);

    final List<WorkOrderEntity> workOrders = [
      _workOrder(
        id: 'wo-1001',
        reference: 'FS-1001',
        title: 'Quarterly HVAC inspection',
        description: 'Inspect rooftop HVAC units, replace filters, and verify thermostat calibration.',
        customerId: 'cust-001',
        technicianId: techAlex,
        priority: WorkOrderPriority.high,
        status: WorkOrderStatus.inProgress,
        start: today.add(const Duration(hours: 8)),
        end: today.add(const Duration(hours: 10)),
        lat: 40.7357,
        lng: -74.1724,
        address: '520 Harbor Blvd, Newark, NJ',
      ),
      _workOrder(
        id: 'wo-1002',
        reference: 'FS-1002',
        title: 'Emergency generator failure',
        description: 'Backup generator failed automatic transfer switch test. Diagnose and repair.',
        customerId: 'cust-002',
        technicianId: techAlex,
        priority: WorkOrderPriority.urgent,
        status: WorkOrderStatus.assigned,
        start: today.add(const Duration(hours: 11)),
        end: today.add(const Duration(hours: 13)),
        lat: 40.7484,
        lng: -74.1591,
        address: '18 Grant Ave, Newark, NJ',
      ),
      _workOrder(
        id: 'wo-1003',
        reference: 'FS-1003',
        title: 'Elevator preventive maintenance',
        description: 'Monthly preventive maintenance on passenger elevators 1 and 2.',
        customerId: 'cust-003',
        technicianId: techAlex,
        priority: WorkOrderPriority.normal,
        status: WorkOrderStatus.travelling,
        start: today.add(const Duration(hours: 13, minutes: 30)),
        end: today.add(const Duration(hours: 15)),
        lat: 40.7178,
        lng: -74.0431,
        address: '900 River Rd, Jersey City, NJ',
      ),
      _workOrder(
        id: 'wo-1004',
        reference: 'FS-1004',
        title: 'Storefront lighting repair',
        description: 'Replace flickering LED fixtures in main entrance and stockroom.',
        customerId: 'cust-004',
        technicianId: techAlex,
        priority: WorkOrderPriority.low,
        status: WorkOrderStatus.paused,
        start: today.add(const Duration(hours: 15, minutes: 30)),
        end: today.add(const Duration(hours: 16, minutes: 30)),
        lat: 40.7282,
        lng: -74.0776,
        address: '44 Union Sq, Jersey City, NJ',
      ),
      _workOrder(
        id: 'wo-1005',
        reference: 'FS-1005',
        title: 'Fire suppression system check',
        description: 'Annual inspection of kitchen fire suppression system.',
        customerId: 'cust-006',
        technicianId: techAlex,
        priority: WorkOrderPriority.high,
        status: WorkOrderStatus.arrived,
        start: today.add(const Duration(hours: 9)),
        end: today.add(const Duration(hours: 10, minutes: 30)),
        lat: 40.7357,
        lng: -74.1724,
        address: '12 Broad St, Newark, NJ',
      ),
      _workOrder(
        id: 'wo-2001',
        reference: 'FS-2001',
        title: 'Industrial compressor overhaul',
        description: 'Scheduled overhaul of air compressor unit 3.',
        customerId: 'cust-005',
        technicianId: techAlex,
        priority: WorkOrderPriority.normal,
        status: WorkOrderStatus.assigned,
        start: today.add(const Duration(days: 2, hours: 9)),
        end: today.add(const Duration(days: 2, hours: 12)),
        lat: 40.6639,
        lng: -74.2107,
        address: '77 Lakeside Dr, Elizabeth, NJ',
      ),
      _workOrder(
        id: 'wo-2002',
        reference: 'FS-2002',
        title: 'Electrical panel upgrade',
        description: 'Upgrade main electrical panel to support new equipment load.',
        customerId: 'cust-002',
        technicianId: techAlex,
        priority: WorkOrderPriority.high,
        status: WorkOrderStatus.assigned,
        start: today.add(const Duration(days: 4, hours: 8)),
        end: today.add(const Duration(days: 4, hours: 14)),
        lat: 40.7484,
        lng: -74.1591,
        address: '18 Grant Ave, Newark, NJ',
      ),
      _workOrder(
        id: 'wo-3001',
        reference: 'FS-3001',
        title: 'Plumbing leak repair',
        description: 'Repaired burst pipe in basement utility room.',
        customerId: 'cust-003',
        technicianId: techAlex,
        priority: WorkOrderPriority.high,
        status: WorkOrderStatus.completed,
        start: today.subtract(const Duration(days: 1, hours: 3)),
        end: today.subtract(const Duration(days: 1, hours: 1)),
        lat: 40.7178,
        lng: -74.0431,
        address: '900 River Rd, Jersey City, NJ',
        completedAt: today.subtract(const Duration(days: 1, hours: 1)),
      ),
      _workOrder(
        id: 'wo-3002',
        reference: 'FS-3002',
        title: 'Security camera installation',
        description: 'Installed four exterior security cameras and configured NVR.',
        customerId: 'cust-004',
        technicianId: techAlex,
        priority: WorkOrderPriority.normal,
        status: WorkOrderStatus.completed,
        start: today.subtract(const Duration(days: 2, hours: 5)),
        end: today.subtract(const Duration(days: 2, hours: 2)),
        lat: 40.7282,
        lng: -74.0776,
        address: '44 Union Sq, Jersey City, NJ',
        completedAt: today.subtract(const Duration(days: 2, hours: 2)),
      ),
    ];
    await _database.workOrderDao.upsertAll(workOrders);

    await _seedChecklists(now);
    await _seedEvidence(now);
    await _seedTimeEntries(now);
    await _seedNotes(now);
    await _seedSignature(now);
    await _seedSyncQueueAndConflicts(now);
  }

  CustomerEntity _customer(String id, String name, String address, double lat, double lng, {String? phone}) {
    return CustomerEntity(
      id: id,
      name: name,
      contactPhone: phone,
      contactEmail: null,
      serviceAddress: address,
      latitude: lat,
      longitude: lng,
      notes: null,
      syncStatus: SyncStatus.synced,
      localRevision: 1,
      serverRevision: 1,
      lastModifiedAt: DateTime.now(),
      lastSyncedAt: DateTime.now(),
      isDeleted: false,
    );
  }

  WorkOrderEntity _workOrder({
    required String id,
    required String reference,
    required String title,
    required String description,
    required String customerId,
    required String technicianId,
    required WorkOrderPriority priority,
    required WorkOrderStatus status,
    required DateTime start,
    required DateTime end,
    required double lat,
    required double lng,
    required String address,
    DateTime? completedAt,
  }) {
    return WorkOrderEntity(
      id: id,
      referenceNumber: reference,
      title: title,
      description: description,
      customerId: customerId,
      assignedTechnicianId: technicianId,
      priority: priority,
      status: status,
      scheduledStart: start,
      scheduledEnd: end,
      estimatedDurationMinutes: end.difference(start).inMinutes,
      latitude: lat,
      longitude: lng,
      siteAddress: address,
      signatureRequired: true,
      createdAt: start.subtract(const Duration(days: 3)),
      completedAt: completedAt,
      conflictStrategyOverride: null,
      syncStatus: SyncStatus.synced,
      localRevision: 1,
      serverRevision: 1,
      lastModifiedAt: DateTime.now(),
      lastSyncedAt: DateTime.now(),
      isDeleted: false,
    );
  }

  Future<void> _seedChecklists(DateTime now) async {
    final List<ChecklistItemEntity> items = [
      _checklistItem('cl-1001-1', 'wo-1001', 'Filters replaced', ChecklistResponseType.boolean, required: true, completed: true, sortOrder: 0),
      _checklistItem('cl-1001-2', 'wo-1001', 'Refrigerant pressure (psi)', ChecklistResponseType.numeric, required: true, sortOrder: 1),
      _checklistItem('cl-1001-3', 'wo-1001', 'Photo of unit nameplate', ChecklistResponseType.photo, required: true, evidenceRequired: true, sortOrder: 2),
      _checklistItem('cl-1001-4', 'wo-1001', 'Unit condition', ChecklistResponseType.singleChoice, required: false, sortOrder: 3, options: const ['Good', 'Fair', 'Needs repair']),
      _checklistItem('cl-1002-1', 'wo-1002', 'Transfer switch tested', ChecklistResponseType.boolean, required: true, sortOrder: 0),
      _checklistItem('cl-1002-2', 'wo-1002', 'Fault codes observed', ChecklistResponseType.text, required: false, sortOrder: 1),
      _checklistItem('cl-1003-1', 'wo-1003', 'Elevator 1 inspected', ChecklistResponseType.boolean, required: true, sortOrder: 0),
      _checklistItem('cl-1003-2', 'wo-1003', 'Elevator 2 inspected', ChecklistResponseType.boolean, required: true, sortOrder: 1),
      _checklistItem('cl-1003-3', 'wo-1003', 'Safety devices tested', ChecklistResponseType.multipleChoice, required: false, sortOrder: 2, options: const ['Door sensor', 'Emergency phone', 'Overload sensor']),
      _checklistItem('cl-3001-1', 'wo-3001', 'Leak source identified', ChecklistResponseType.boolean, required: true, completed: true, sortOrder: 0),
      _checklistItem('cl-3001-2', 'wo-3001', 'Repair notes', ChecklistResponseType.text, required: true, completed: true, value: 'Replaced 2ft of corroded copper pipe and pressure tested.', sortOrder: 1),
    ];
    await _database.checklistDao.upsertAll(items);
  }

  ChecklistItemEntity _checklistItem(
    String id,
    String workOrderId,
    String title,
    ChecklistResponseType type, {
    required bool required,
    bool completed = false,
    bool evidenceRequired = false,
    int sortOrder = 0,
    String? value,
    List<String> options = const [],
  }) {
    return ChecklistItemEntity(
      id: id,
      workOrderId: workOrderId,
      title: title,
      description: null,
      required: required,
      responseType: type,
      completed: completed,
      value: value,
      options: jsonEncode(options),
      evidenceRequired: evidenceRequired,
      sortOrder: sortOrder,
      syncStatus: SyncStatus.synced,
      localRevision: 1,
      serverRevision: 1,
      lastModifiedAt: DateTime.now(),
      lastSyncedAt: DateTime.now(),
      isDeleted: false,
    );
  }

  Future<void> _seedEvidence(DateTime now) async {
    final List<EvidenceEntity> items = [
      EvidenceEntity(
        id: 'ev-3001-1',
        workOrderId: 'wo-3001',
        localFilePath: '',
        remoteUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=800',
        type: EvidenceType.photo,
        caption: 'Corroded pipe before repair',
        capturedAt: now.subtract(const Duration(days: 1, hours: 2)),
        latitude: 40.7178,
        longitude: -74.0431,
        uploadStatus: UploadStatus.uploaded,
        uploadProgress: 1,
        fileSizeBytes: 1200000,
        syncStatus: SyncStatus.synced,
        localRevision: 1,
        serverRevision: 1,
        lastModifiedAt: now,
        lastSyncedAt: now,
        isDeleted: false,
      ),
      EvidenceEntity(
        id: 'ev-1001-1',
        workOrderId: 'wo-1001',
        localFilePath: '',
        remoteUrl: null,
        type: EvidenceType.photo,
        caption: 'Rooftop unit nameplate',
        capturedAt: now.subtract(const Duration(minutes: 20)),
        latitude: 40.7357,
        longitude: -74.1724,
        uploadStatus: UploadStatus.failed,
        uploadProgress: 0.4,
        fileSizeBytes: 2400000,
        syncStatus: SyncStatus.failed,
        localRevision: 1,
        serverRevision: 0,
        lastModifiedAt: now,
        lastSyncedAt: null,
        isDeleted: false,
      ),
    ];
    await _database.evidenceDao.upsertAll(items);
  }

  Future<void> _seedTimeEntries(DateTime now) async {
    await _database.timeEntryDao.upsertOne(
      TimeEntryEntity(
        id: 'te-1001-1',
        workOrderId: 'wo-1001',
        type: TimeEntryType.work,
        startedAt: now.subtract(const Duration(minutes: 40)),
        endedAt: null,
        syncStatus: SyncStatus.pending,
        localRevision: 1,
        serverRevision: 0,
        lastModifiedAt: now,
        lastSyncedAt: null,
        isDeleted: false,
      ),
    );
  }

  Future<void> _seedNotes(DateTime now) async {
    await _database.noteDao.upsertOne(
      WorkOrderNoteEntity(
        id: 'note-3001-1',
        workOrderId: 'wo-3001',
        authorId: 'tech-001',
        authorName: 'Alex Rivera',
        noteText: 'Customer requested follow-up inspection in 30 days to confirm no further leaks.',
        createdAt: now.subtract(const Duration(days: 1, hours: 1)),
        syncStatus: SyncStatus.synced,
        localRevision: 1,
        serverRevision: 1,
        lastModifiedAt: now,
        lastSyncedAt: now,
        isDeleted: false,
      ),
    );
  }

  Future<void> _seedSignature(DateTime now) async {
    await _database.signatureDao.upsertOne(
      SignatureEntity(
        id: 'sig-3001-1',
        workOrderId: 'wo-3001',
        localFilePath: '',
        remoteUrl: null,
        signerName: 'Morgan Lee',
        consentConfirmed: true,
        signedAt: now.subtract(const Duration(days: 1, hours: 1)),
        syncStatus: SyncStatus.synced,
        localRevision: 1,
        serverRevision: 1,
        lastModifiedAt: now,
        lastSyncedAt: now,
        isDeleted: false,
      ),
    );
  }

  Future<void> _seedSyncQueueAndConflicts(DateTime now) async {
    await _database.syncQueueDao.enqueue(
      SyncQueueEntriesCompanion.insert(
        id: IdGenerator.generate(),
        idempotencyKey: IdGenerator.generate(),
        entityType: QueueEntityType.timeEntry,
        entityId: 'te-1001-1',
        operation: QueueOperationType.create,
        payload: jsonEncode({'workOrderId': 'wo-1001', 'type': 'work', '__localRevision': 1}),
        createdAt: now.subtract(const Duration(minutes: 40)),
      ),
    );

    await (_database.update(_database.workOrders)..where((w) => w.id.equals('wo-1002'))).write(
      const WorkOrdersCompanion(syncStatus: drift.Value(SyncStatus.conflict)),
    );

    await _database.conflictDao.insertOne(
      ConflictRecordsCompanion.insert(
        id: IdGenerator.generate(),
        entityType: QueueEntityType.workOrder,
        entityId: 'wo-1002',
        workOrderId: 'wo-1002',
        fieldName: 'priority',
        localValue: 'high',
        serverValue: 'urgent',
        suggestedStrategy: ConflictFieldStrategy.serverWins,
        detectedAt: now.subtract(const Duration(minutes: 15)),
      ),
    );
  }
}
