import 'dart:async';

/// Told when the session cannot continue (the refresh token was refused): whoever shows the login screen listens.
class SessionEvents {
  final _expired = StreamController<void>.broadcast();

  Stream<void> get expired => _expired.stream;

  void notifyExpired() => _expired.add(null);
}
