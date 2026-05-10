package com.example.pulseplus

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.util.Log
import androidx.core.app.ActivityCompat
import java.nio.ByteBuffer

class PitchEngine(private val activity: Activity)  {

    private var recorder: AudioRecord
    private var buffer: ByteBuffer
    private val BUFFER_SIZE_IN_BYTES = 8192
    private val floatArray = FloatArray(BUFFER_SIZE_IN_BYTES/4)

    private val REQUEST_MICROPHONE_CODE = 1

    init {
        if (ActivityCompat.checkSelfPermission(
                activity,
                Manifest.permission.RECORD_AUDIO
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST_MICROPHONE_CODE)
        }

        recorder = AudioRecord(MediaRecorder.AudioSource.DEFAULT,
            44100,
            AudioFormat.CHANNEL_IN_DEFAULT,
            AudioFormat.ENCODING_PCM_FLOAT,
            BUFFER_SIZE_IN_BYTES
        )
        buffer = ByteBuffer.allocateDirect(BUFFER_SIZE_IN_BYTES)
        Log.i("PitchEngine", "PitchEngine initiated!")
    }

    fun poll(): FloatArray {

        if (recorder.recordingState == AudioRecord.RECORDSTATE_STOPPED) {
            recorder.startRecording()
        }

        val recordingResult = recorder.read(buffer, BUFFER_SIZE_IN_BYTES)
        when (recordingResult) {
            AudioRecord.ERROR_INVALID_OPERATION -> Log.i("PitchEngine", "Error invalid operation")
            AudioRecord.ERROR_BAD_VALUE -> Log.i("PitchEngine", "Error bad value")
            AudioRecord.ERROR_DEAD_OBJECT -> Log.i("PitchEngine", "Error dead object")
            AudioRecord.ERROR -> Log.i("PitchEngine", "Unknown error occurred")
        }

        buffer.asFloatBuffer().get(floatArray) // This sets the position of the buffer to BUFFER_SIZE / 4
        buffer.rewind() // Sets position back to 0
        return floatArray
    }
}