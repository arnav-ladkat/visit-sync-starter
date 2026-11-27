/// The one contract your submission must keep. Everything behind it is yours
/// to design. Do not change the signatures in this file.
library;

import 'dart:io';

import 'fake_visit_server.dart';
import 'models.dart';

enum ActionStatus { pending, synced, rejected }

class ActionRecord {
  const ActionRecord({
    required this.visitId,
    required this.status,
    this.reason,
  });

  final String visitId;
  final ActionStatus status;

  /// Why the server refused it, when [status] is [ActionStatus.rejected].
  final String? reason;
}

abstract interface class VisitActions {
  /// Records the completion on the device. Must succeed with no network.
  Future<void> complete(
    String visitId, {
    required Vitals vitals,
    required String note,
  });

  /// Pushes whatever is pending. Must not throw when the network is down.
  Future<void> sync();

  /// Every completion recorded on this device, oldest first.
  Future<List<ActionRecord>> records();
}

/// Builds your implementation. It may be called again with the same
/// [storageDir] after the app was killed, and must pick up where it left off.
///
/// [send] is the only way to reach the server. [log] is where diagnostic
/// output goes; assume it is shipped to a third-party logging service.
Future<VisitActions> createVisitActions({
  required Transport send,
  required Directory storageDir,
  required void Function(String line) log,
}) {
  throw UnimplementedError('Your implementation goes here.');
}
