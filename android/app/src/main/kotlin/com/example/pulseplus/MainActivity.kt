package com.example.pulseplus

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val SOUND_CHANNEL = "us.pulsepl/engine"
    private val PITCH_CANNEL = "us.pulsepl/pitch"

    private var soundEngine: SoundEngine? = null
    private var pitchEngine: PitchEngine? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SOUND_CHANNEL).setMethodCallHandler {
            // This method is invoked on the main thread.
                call, result ->
            if (call.method == "init") {
                soundEngine = SoundEngine(this)
                result.success(true)
                return@setMethodCallHandler
            }
            if (call.method == "play") {
                if (soundEngine == null) {
                    result.error("Not Initiated", "Not Initiated", null)
                    return@setMethodCallHandler
                }
                try {
                    val fileName = call.argument<String>("fileName")
                    soundEngine!!.playSound(fileName!!)
                    result.success(true)
                    return@setMethodCallHandler
                } catch (e: Error) {
                    result.error(e.message ?: "No Message" , e.message, null)
                    return@setMethodCallHandler
                }
            }
            else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PITCH_CANNEL).setMethodCallHandler {
            // This method is invoked on the main thread.
                call, result ->
            if (call.method == "init") {
                pitchEngine = PitchEngine(this)
                result.success(true)
                return@setMethodCallHandler
            }

            if (call.method == "poll") {
                if (pitchEngine == null) {
                    result.error("Not Initiated", "Not Initiated", null)
                    return@setMethodCallHandler
                }
                try {
                    val floatArray = pitchEngine!!.poll()
                    result.success(floatArray)
                    return@setMethodCallHandler
                } catch (e: Error) {
                    result.error(e.message ?: "No Message" , e.message, null)
                    return@setMethodCallHandler
                }
            }
            else {
                result.notImplemented()
            }
        }
    }
}
