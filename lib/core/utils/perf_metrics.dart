import 'dart:math';

import 'package:flutter/foundation.dart';

class _PerfBucket {
  _PerfBucket({
    required this.samples,
    required this.count,
    required this.totalMs,
    required this.lastMs,
  });

  final List<int> samples;
  final int count;
  final int totalMs;
  final int lastMs;

  _PerfBucket add(int valueMs, int maxSamples) {
    final nextSamples = List<int>.from(samples)..add(valueMs);
    if (nextSamples.length > maxSamples) {
      nextSamples.removeAt(0);
    }

    return _PerfBucket(
      samples: nextSamples,
      count: count + 1,
      totalMs: totalMs + valueMs,
      lastMs: valueMs,
    );
  }
}

class PerfMetrics {
  static const int _maxSamplesPerKey = 120;
  static const int _summaryEvery = 10;

  static final Map<String, _PerfBucket> _buckets = {};

  static bool get _enabled => kDebugMode || kProfileMode;

  static void record(String key, Duration duration, {String? context}) {
    if (!_enabled) {
      return;
    }

    final valueMs = max(0, duration.inMilliseconds);
    final current = _buckets[key] ??
        _PerfBucket(
          samples: const <int>[],
          count: 0,
          totalMs: 0,
          lastMs: 0,
        );

    final updated = current.add(valueMs, _maxSamplesPerKey);
    _buckets[key] = updated;

    if (updated.count % _summaryEvery != 0) {
      return;
    }

    final p95 = _p95(updated.samples);
    final avg = updated.totalMs / updated.count;
    final contextText = (context == null || context.isEmpty)
        ? ''
        : ' context:$context';

    debugPrint(
      '[PERF][SUMMARY][$key] count:${updated.count} avg:${avg.toStringAsFixed(1)}ms p95:${p95}ms last:${updated.lastMs}ms$contextText',
    );
  }

  static int _p95(List<int> samples) {
    if (samples.isEmpty) {
      return 0;
    }

    final sorted = List<int>.from(samples)..sort();
    final index = ((sorted.length - 1) * 0.95).ceil();
    return sorted[index];
  }
}
