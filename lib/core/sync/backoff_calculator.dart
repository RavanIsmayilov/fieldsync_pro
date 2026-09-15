import 'dart:math';

class BackoffCalculator {
  const BackoffCalculator({this.baseDelay = const Duration(seconds: 5), this.maxDelay = const Duration(minutes: 15)});

  final Duration baseDelay;
  final Duration maxDelay;

  Duration nextDelay(int attemptCount) {
    final double exponential = baseDelay.inMilliseconds * pow(2, attemptCount).toDouble();
    final double capped = min(exponential, maxDelay.inMilliseconds.toDouble());
    final double jitter = Random().nextDouble() * 0.4 + 0.8;
    return Duration(milliseconds: (capped * jitter).round());
  }
}
