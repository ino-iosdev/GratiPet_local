//
//  SoundPlayers.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/12/25.
//

import AVFoundation
import Foundation

private func configureAudioSession() {
    let session = AVAudioSession.sharedInstance()
    do {
        try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try session.setActive(true, options: [.notifyOthersOnDeactivation])
    } catch {
        #if DEBUG
        print("Audio session error: \(error.localizedDescription)")
        #endif
    }
}

final class ConfettiSoundPlayer {
    static let shared = ConfettiSoundPlayer()
    private var player: AVAudioPlayer?

    func play(volume: Float = 1.0) {
        guard let url = Bundle.main.url(forResource: "confettiCheers", withExtension: "mp3") else { return }
        configureAudioSession()
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.volume = volume
            player?.prepareToPlay()
            player?.play()
        } catch {
            #if DEBUG
            print("Failed to play confetti: \(error.localizedDescription)")
            #endif
        }
    }
}

final class ThunderSoundPlayer {
    static let shared = ThunderSoundPlayer()
    private var player: AVAudioPlayer?

    func play(volume: Float = 1.0) {
        guard let url = Bundle.main.url(forResource: "thunder", withExtension: "mp3") else { return }
        configureAudioSession()
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.volume = volume
            player?.prepareToPlay()
            player?.play()
        } catch {
            #if DEBUG
            print("Failed to play thunder: \(error.localizedDescription)")
            #endif
        }
    }
}

final class AngelicSoundPlayer {
    static let shared = AngelicSoundPlayer()
    private var player: AVAudioPlayer?

    func play(volume: Float = 1.0, loop: Bool = true) {
        if let p = player {
            p.volume = volume
            if !p.isPlaying { p.play() }
            return
        }
        
        guard let url = Bundle.main.url(forResource: "angelicSound", withExtension: "mp3") else { return }
        
        configureAudioSession()
        
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loop ? -1 : 0
            p.volume = volume
            p.prepareToPlay()
            p.play()
            player = p
        } catch {
            #if DEBUG
            print("Failed to play thunder: \(error.localizedDescription)")
            #endif
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
    }
}


final class ThunderRainSoundPlayer {
    static let shared = ThunderRainSoundPlayer()
    private var player: AVAudioPlayer?

    func play(volume: Float = 1.0, loop: Bool = true) {
        if let p = player {
            p.volume = volume
            if !p.isPlaying { p.play() }
            return
        }
        
        guard let url = Bundle.main.url(forResource: "Background_thunderstormRain", withExtension: "wav") else { return }
        
        configureAudioSession()
        
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loop ? -1 : 0
            p.volume = volume
            p.prepareToPlay()
            p.play()
            player = p
        } catch {
            #if DEBUG
            print("Failed to play thunder: \(error.localizedDescription)")
            #endif
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
    }
}

final class BlobSoundPlayer {
    static let shared = BlobSoundPlayer()
    private var player: AVAudioPlayer?

    func play(volume: Float = 1.0, loop: Bool = true) {
        if let p = player {
            p.volume = volume
            if !p.isPlaying { p.play() }
            return
        }
        
        guard let url = Bundle.main.url(forResource: "iloveyouVoice", withExtension: "mp3") else { return }
        
        configureAudioSession()
        
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loop ? -1 : 0
            p.volume = volume
            p.prepareToPlay()
            p.play()
            player = p
        } catch {
            #if DEBUG
            print("Failed to play thunder: \(error.localizedDescription)")
            #endif
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
    }
}


