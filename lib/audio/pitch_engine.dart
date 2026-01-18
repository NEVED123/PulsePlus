import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';

class PitchEngine {
  static const platform = MethodChannel('us.pulsepl/pitch');
  bool _isReady = false;

  bool isReady() {
    return _isReady;
  }

  Future<void> init() async {
    await platform.invokeMethod<bool>('init');
    _isReady = true;
  }

  Future<Float32List> _poll() async {
    return await platform.invokeMethod<Float32List>('poll') ?? Float32List(0);
  }

  Future<double> pollCurrVolume() async {
    Float32List samples = await _poll();

    double rollingRMS = 0;

    for (var (i, sample) in samples.indexed) {
      rollingRMS = _calculateRollingRootMeanSquare(rollingRMS, sample, i + 1);
    }

    return rollingRMS;
  }

  _calculateRollingRootMeanSquare(double prev, double x, int i) {
    return sqrt(((i - 1) * pow(prev, 2) + pow(x, 2)) / i);
  }
}
