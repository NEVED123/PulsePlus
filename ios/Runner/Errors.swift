//
//  Errors.swift
//  Swift App
//
//  Created by Deven Mallamo on 12/6/25.
//
enum SoundError: Error {
    case audioFileNotFound
    case initFailed
    case playFailed
}

enum PitchEngineError: Error {
    case inputNodeNoInputs
    case inputNodeNoSampleRate
    case inpudeNodeNoChannels
}
