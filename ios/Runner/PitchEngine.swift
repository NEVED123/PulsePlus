//
//  PitchEngine.swift
//  Runner
//
//  Created by Deven Mallamo on 1/1/26.
//

import Foundation
import AVFAudio
import OSLog

class PitchEngine {
    
    let engine = AVAudioEngine()
    var currSamples: [Float] = []

    init () throws {

        do {
            try validateEngineInputReadiness()
            
            let inputFormat = engine.inputNode.inputFormat(forBus: 0)
            
//            NSLog("Input format: isInterleaved: \(inputFormat.isInterleaved)")
//            NSLog("Input format: isStandard: \(inputFormat.isStandard)")
//            NSLog("Input format: commonFormat: \(inputFormat.commonFormat)")
//            NSLog("Input format: settings: \(inputFormat.settings)")
//            NSLog("Input format: magicCookies: \(inputFormat.magicCookie)")
            
            // Output for emulator, iPhone 16 IOS 18.2
            /*
             Input format: isInterleaved: false
             Input format: isStandard: true
             Input format: commonFormat: AVAudioCommonFormat(rawValue: 1) - Believe this is pcmFormatFloat32
             Input format: settings:
                ["AVLinearPCMBitDepthKey": 32,
                "AVLinearPCMIsFloatKey": 1,
                "AVLinearPCMIsBigEndianKey": 0,
                "AVFormatIDKey": 1819304813,
                "AVNumberOfChannelsKey": 1,
                "AVChannelLayoutKey": <01006400 00000000 00000000>,
                "AVSampleRateKey": 16000,
                "AVLinearPCMIsNonInterleaved": 1]
             
             Input format: magicCookies: nil
             */
            
            engine.inputNode.installTap(onBus: 0, bufferSize: 4096, format: engine.inputNode.inputFormat(forBus: 0)) { buffer, time in
               
                let originalFrameLength = Int(buffer.frameLength)
                
                let frameLength = 1 << (originalFrameLength.bitWidth - originalFrameLength.leadingZeroBitCount - 1) // Round down to nearest power of 2

                var newSamples: [Float] = []
                
                for i in 0..<frameLength {
                    guard let channelData = buffer.floatChannelData?[0] else { return }
                    newSamples.append(channelData[i])
                }
                
                self.currSamples = newSamples
            }
                
            try engine.start()
        } catch let error {
            NSLog("\(error)")
        }
 
        NSLog("PitchEngine initiated!")
    }
    
    func pollForSamples() -> [Float] {
        return currSamples
    }
    
    func getInputAudioSpecs () -> Double {
        return engine.inputNode.inputFormat(forBus: 0).sampleRate
    }
    
    private func validateEngineInputReadiness() throws {
        let numInputs = engine.inputNode.numberOfInputs;
        if (engine.inputNode.numberOfInputs == 0) {
            NSLog("Input node does not have any inputs")
            throw PitchEngineError.inputNodeNoInputs
        }
        
        for i in 0...numInputs-1 {
            if (engine.inputNode.inputFormat(forBus: i).sampleRate == 0) {
                NSLog("Input node has a sample rate of 0")
                throw PitchEngineError.inputNodeNoSampleRate
            }
            
            if(engine.inputNode.inputFormat(forBus: i).channelCount == 0) {
                NSLog("input node has no channels")
                throw PitchEngineError.inputNodeNoSampleRate
            }
            
        }
    }
}
