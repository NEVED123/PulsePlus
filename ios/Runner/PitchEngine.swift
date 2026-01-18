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
            
            engine.inputNode.installTap(onBus: 0, bufferSize: 8912, format: engine.inputNode.inputFormat(forBus: 0)) { buffer, time in
               
                var frameLength = Int(buffer.frameLength)
                
                NSLog("Buffer frame length: \(buffer.frameLength)")
                NSLog("Buffer frame capacity: \(buffer.frameCapacity)")
                NSLog("Buffer stride: \(buffer.stride)")
                NSLog("time sample rate: \(time.sampleRate)")
                NSLog("time sample time: \(time.sampleTime)")
                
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
