import 'dart:async';

/// How long to wait for the server before treating a write as saved locally.
const Duration _serverWait = Duration(seconds: 4);

/// Waits for a Firestore [write], but never blocks the user while offline.
///
/// Firestore applies writes to its on-device cache at once and sends them when
/// the connection returns. The write's Future only completes when the server
/// answers, so awaiting it directly would leave buttons spinning forever
/// without a signal. Errors the server reports in time still reach the caller.
Future<void> settleWrite(Future<void> write, {Duration wait = _serverWait}) {
  return write.timeout(wait, onTimeout: () {});
}
