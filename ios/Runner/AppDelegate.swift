import Flutter
import AVFAudio
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    var soundEngine: SoundEngine?
    var pitchEngine: PitchEngine?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        do {
            try setupAudioSession()
        } catch let error {
            NSLog("Error setting up audio session: \(error)")
        }
    
        
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let audioChannel = FlutterMethodChannel(name: "us.pulsepl/engine",
                                              binaryMessenger: controller.binaryMessenger)
        
    let pitchChannel = FlutterMethodChannel(name: "us.pulsepl/pitch",
                                                  binaryMessenger: controller.binaryMessenger)
    
    audioChannel.setMethodCallHandler({
        [weak self] (call: FlutterMethodCall, result: FlutterResult) -> Void in
        // This method is invoked on the UI thread.
        if call.method == "init" {

            do {
                try self?.soundEngine = SoundEngine()
            } catch let error {
                result(FlutterError(code: "\(error)",
                                    message: "\(error)",
                                    details: nil))
                return
            }
                
            result(true)
            return
        }
                
        if call.method == "play" {
            do {
                guard let args = call.arguments as? [String: Any],
                      let fileName = args["fileName"] as? String else {
                    result(FlutterError(code: "INVALID_ARGUMENT",
                        message: "Expected map with 'fileName' (String)",
                        details: nil))
                    return
                }
                
                try self?.soundEngine?.playSound(fileName: fileName)
                result(true)
            } catch let error {
                result(FlutterError(code: "\(error)",
                                    message: "\(error)",
                                    details: nil))
            }
            
            result(true)
            return
        }
        
        result(FlutterMethodNotImplemented)
        return
    })
        
    pitchChannel.setMethodCallHandler({
        [weak self] (call: FlutterMethodCall, result: FlutterResult) -> Void in
    
        if call.method == "init" {
            
            do {
                try self?.pitchEngine = PitchEngine()
            } catch let error {
                result(FlutterError(code: "\(error)",
                                    message: "\(error)",
                                    details: nil))
                return
            }
                
            result(true)
            return
        }
        
        if call.method == "poll" {
            let samples: [Float] = (self?.pitchEngine?.pollForSamples())!
            let data = Data(bytes: samples, count: samples.count * MemoryLayout<Float>.size)
            let flutterData = FlutterStandardTypedData(float32: data)
            result(flutterData)
        }
        
        if call.method == "getSampleRate" {
            let sampleRate = (self?.pitchEngine?.getInputAudioSpecs())!
            return result(NSNumber(value: sampleRate))
        }
        
    })
        
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    
    private func setupAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, options: [.mixWithOthers])
        try session.setPreferredIOBufferDuration(0.093)
        try session.setPreferredSampleRate(44100)
        try session.setActive(true)
    }
}
