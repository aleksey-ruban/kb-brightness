//
//  KeyboardPulse.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

final class KeyboardPulse {

    private let cycleDuration: TimeInterval
    private var keepRunning = true
    private var wasAutoEnabled = false
    private var startBrightness: Float = 0.5
    private let step: TimeInterval = 0.1
    private let peakHold: TimeInterval
    private let bottomHold: TimeInterval

    init(cycleDuration: TimeInterval = 2.0,
         peakHold: TimeInterval = 0.5,
         bottomHold: TimeInterval = 0.5) {
        self.cycleDuration = cycleDuration
        self.peakHold = peakHold
        self.bottomHold = bottomHold
    }

    func start() async {
        do {
            wasAutoEnabled = try KeyboardBrightness.isAutoBrightnessEnabled()
            if wasAutoEnabled {
                try KeyboardBrightness.setAutoBrightnessEnabled(false)
                startBrightness = try KeyboardBrightness.get()
                print("⚡ Auto brightness temporarily disabled")
            }

            print("✨ Starting smooth keyboard pulse. Press Ctrl+C to stop.")

            let halfCycle = cycleDuration / 2.0
            let steps = Int(halfCycle / step)
            while keepRunning {
                for i in 0...steps {
                    guard keepRunning else { break }
                    let y = Double(i) / Double(steps)
                    let brightness = y * y
                    try KeyboardBrightness.set(Float(brightness))
                    try await Task.sleep(nanoseconds: UInt64(step * 1_000_000_000))
                }
                
                if keepRunning {
                    try KeyboardBrightness.set(1.0)
                    try await Task.sleep(nanoseconds: UInt64(peakHold * 1_000_000_000))
                }

                for i in 0...steps {
                    guard keepRunning else { break }
                    let y = 1.0 - (Double(i) / Double(steps))
                    let brightness = y * y
                    try KeyboardBrightness.set(Float(brightness))
                    try await Task.sleep(nanoseconds: UInt64(step * 1_000_000_000))
                }
                
                if keepRunning {
                    try KeyboardBrightness.set(0.0)
                    try await Task.sleep(nanoseconds: UInt64(bottomHold * 1_000_000_000))
                }
            }

        } catch {
            print("⚠️ Keyboard pulse failed: \(error)")
        }

        do {
            if wasAutoEnabled {
                try KeyboardBrightness.setAutoBrightnessEnabled(true)
                try KeyboardBrightness.set(startBrightness)
                print("⚡ Auto brightness restored")
            }
        } catch {
            print("⚠️ Failed to restore auto brightness: \(error)")
        }
    }
    
    func stop() {
        keepRunning = false
    }
}
