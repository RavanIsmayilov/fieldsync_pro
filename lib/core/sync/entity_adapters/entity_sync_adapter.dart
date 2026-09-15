abstract class EntitySyncAdapter {
  Future<Map<String, dynamic>?> getSnapshot(String entityId);

  Future<void> markSynced(String entityId, int serverRevision);

  Future<void> markConflict(String entityId);

  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision);
}
