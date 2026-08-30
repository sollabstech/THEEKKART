import 'dart:math';

final _rand = Random();

/// Simulates network latency so skeleton loaders and spinners are visible while
/// running on bundled sample data.
Future<T> mockDelay<T>(T value, {int minMs = 260, int maxMs = 620}) {
  final ms = minMs + _rand.nextInt((maxMs - minMs).clamp(1, 5000));
  return Future.delayed(Duration(milliseconds: ms), () => value);
}

Future<void> mockGap({int minMs = 500, int maxMs = 900}) =>
    mockDelay<void>(null, minMs: minMs, maxMs: maxMs);
