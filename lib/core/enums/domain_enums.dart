enum WorkOrderPriority { low, normal, high, urgent }

enum WorkOrderStatus { assigned, travelling, arrived, inProgress, paused, completed, cancelled }

enum SyncStatus { pending, syncing, synced, failed, conflict }

enum ChecklistResponseType { boolean, text, numeric, singleChoice, multipleChoice, photo }

enum EvidenceType { photo, document, video }

enum UploadStatus { notUploaded, uploading, uploaded, failed }

enum TimeEntryType { travel, work, breakTime }

enum ConflictFieldStrategy { serverWins, localWins, manualMerge }

enum QueueOperationType { create, update, delete }

enum QueueEntityType { workOrder, checklistItem, evidence, timeEntry, note, signature }

enum TechnicianStatus { available, busy, offline }
