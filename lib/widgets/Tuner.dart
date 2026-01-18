import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pulseplus/audio/pitch_engine.dart';

class Tuner extends StatefulWidget {
  const Tuner({super.key, required this.pitchEngine});

  final PitchEngine pitchEngine;

  @override
  State<Tuner> createState() => _TunerState();
}

class _TunerState extends State<Tuner> {
  double volume = 0;
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        if (!widget.pitchEngine.isReady()) {
          await widget.pitchEngine.init();
          _pollPeriodically();
        }
      },
      child: Text(volume == 0 ? "Init Pitch Engine" : volume.toString()),
    );
  }

  _pollPeriodically() {
    Timer.periodic(Duration(milliseconds: 500), (_) async {
      volume = await widget.pitchEngine.pollCurrVolume();
      setState(() {});
    });
  }
}
