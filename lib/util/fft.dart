import 'package:pulseplus/util/complex.dart';
import 'dart:math' as m;

List<Complex> fft(List<num> samples) {
  if (m.log(samples.length) / m.log(2) % 1 != 0) {
    throw UnsupportedError(
      "Must give a number of samples that is a power of 2, got sample list of size ${samples.length}",
    );
  }
  int N = samples.length;
  if (N == 1) {
    return [Complex(r: samples[0])];
  }

  int M = N ~/ 2;
  List<num> evenSamples = List.filled(M, 0);
  List<num> oddSamples = List.filled(M, 0);

  for (int i = 0; i < M; i += 1) {
    evenSamples[i] = samples[i * 2];
    oddSamples[i] = samples[i * 2 + 1];
  }

  List<Complex> evenF = fft(evenSamples);
  List<Complex> oddF = fft(oddSamples);

  List<Complex> freqBins = List.filled(N, Complex());

  for (int k = 0; k < M; k++) {
    Complex exponential =
        Complex.pow(m.e, Complex(i: -2 * m.pi * k / N)) * oddF[k];
    freqBins[k] = evenF[k] + exponential;
    freqBins[k + M] = evenF[k] - exponential;
  }

  return freqBins;
}

List<num> getFftAmplitudes(List<Complex> fftOutput) {
  return List.generate(
    fftOutput.length ~/ 2,
    (k) => Complex.magnitude(fftOutput[k] * Complex(r: 2)),
  );
}
