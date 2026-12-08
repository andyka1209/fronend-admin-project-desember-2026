import 'dart:convert';

import '../utils/format.dart';

class AuditLog {
  const AuditLog({
    required this.action,
    required this.entity,
    required this.entityId,
    required this.actorEmail,
    required this.metadata,
    required this.createdAt,
  });

  final String action, entity, entityId, actorEmail, metadata, createdAt;

  factory AuditLog.fromJson(Map<String, dynamic> j) => AuditLog(
        action: str(j['action']),
        entity: str(j['entity']),
        entityId: str(j['entityId']),
        actorEmail: str(j['actorEmail'], '-'),
        metadata: j['metadata'] == null ? '' : jsonEncode(j['metadata']),
        createdAt: str(j['createdAt']),
      );
}