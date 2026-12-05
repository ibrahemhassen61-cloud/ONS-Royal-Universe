/// Deduplicates an on-demand readiness check for a sleeping preview server.
/// It does not send background pings.
class OnsVoiceWarmup {
  OnsVoiceWarmup(this._probe, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Future<void> Function() _probe;
  final DateTime Function() _clock;
  static const _cache = Duration(minutes: 8);
  DateTime? _readyAt;
  Future<void>? _pending;

  Future<void> ensureReady() {
    final ready = _readyAt;
    if (ready != null && _clock().difference(ready) < _cache) {
      return Future<void>.value();
    }
    return _pending ??= _check();
  }

  Future<void> _check() async {
    try {
      await Future<void>.sync(_probe);
      noteTraffic();
    } finally {
      _pending = null;
    }
  }

  void noteTraffic() {
    _readyAt = _clock();
  }
}
