import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pulseplus/util/fft.dart';

class PitchEngine {
  static const platform = MethodChannel('us.pulsepl/pitch');
  bool _isReady = false;
  double sampleRate = 0;

  bool isReady() {
    return _isReady;
  }

  Future<void> init() async {
    await platform.invokeMethod<bool>('init');
    await getSampleRate();
    _isReady = true;
  }

  // Returns a list of 8192 floats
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

  Future<double> getSampleRate() async {
    if (sampleRate != 0) return Future.value(sampleRate);
    return await platform.invokeMethod<double>('getSampleRate') ?? 0;
  }

  _calculateRollingRootMeanSquare(double prev, double x, int i) {
    return sqrt(((i - 1) * pow(prev, 2) + pow(x, 2)) / i);
  }

  Future<num> pollCurrPitch() async {
    Float32List samples = await _poll();
    debugPrint(samples.toString());
    List<double> samplesToList = samples.toList();
    List<num> fftResult = getFftAmplitudes(fft(samplesToList));

    double freqBinDelta = 16000 / samples.length;

    int skip = 1;
    List<(num hz, num magnitude)> fftResultBins = [];
    for (int i = 1; i < fftResult.length; i += skip) {
      fftResultBins.add((i * freqBinDelta, fftResult[i]));
    }
    fftResultBins.sort((a, b) => a.$2.compareTo(b.$2));

    return fftResultBins[0].$1;
  }
}
