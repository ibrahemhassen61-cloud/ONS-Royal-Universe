import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_voice_warmup.dart';

void main() {
  test('only one user-initiated probe runs for concurrent joins', () async {
    var count = 0;
    final gate = Completer<void>();
    final warmup = OnsVoiceWarmup(() {
      count++;
      return gate.future;
    });
    final first = warmup.ensureReady();
    final second = warmup.ensureReady();
    expect(identical(first, second), isTrue);
    expect(count, 1);
    gate.complete();
    await Future.wait([first, second]);
    await warmup.ensureReady();
    expect(count, 1);
  });

  test('a failed probe does not permanently block a new attempt', () async {
    var count = 0;
    final warmup = OnsVoiceWarmup(() async {
      if (++count == 1) throw StateError('first probe failed');
    });
    await expectLater(warmup.ensureReady(), throwsStateError);
    await warmup.ensureReady();
    expect(count, 2);
  });

  test('only later user activity probes an idle server again', () async {
    var count = 0;
    var now = DateTime.utc(2026);
    final warmup = OnsVoiceWarmup(() async {
      count++;
    }, clock: () => now);
    await warmup.ensureReady();
    now = now.add(const Duration(minutes: 7));
    await warmup.ensureReady();
    expect(count, 1);
    now = now.add(const Duration(minutes: 2));
    expect(count, 1);
    await warmup.ensureReady();
    expect(count, 2);
  });
}
