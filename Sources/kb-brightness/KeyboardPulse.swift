//
//  File.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

final class KeyboardPulse {

    private let upDuration: TimeInterval
    private let downDuration: TimeInterval
    private var keepRunning = true
    private var wasAutoEnabled = false
    private var startBrightness: Float = 0.5

    init(upDuration: TimeInterval = 0.75, downDuration: TimeInterval = 0.6) {
        self.upDuration = upDuration
        self.downDuration = downDuration
    }

    private func setupSignalHandler() {
        
        let queue = DispatchQueue.global()
        let signalSource = DispatchSource.makeSignalSource(signal: SIGINT, queue: queue)

        signalSource.setEventHandler { [weak self] in
            guard let self = self else { return }
            print("\n🛑 Stopping pulse...")
            self.keepRunning = false
        }

        signalSource.resume()
    }

    /// Запуск пульсации
    func start() async {
        do {
            // Сохраняем текущее состояние автояркости
            wasAutoEnabled = try KeyboardBrightness.isAutoBrightnessEnabled()
            startBrightness = try KeyboardBrightness.get()
            
            if wasAutoEnabled {
                try KeyboardBrightness.setAutoBrightnessEnabled(false)
                print("⚡ Auto brightness temporarily disabled")
            }

            setupSignalHandler()

            print("✨ Starting keyboard pulse. Press Ctrl+C to stop.")

            while keepRunning {
                try KeyboardBrightness.set(1.0)
                try await Task.sleep(nanoseconds: UInt64(upDuration * 1_000_000_000))

                try KeyboardBrightness.set(0.0)
                try await Task.sleep(nanoseconds: UInt64(downDuration * 1_000_000_000))
            }

        } catch {
            print("⚠️ Keyboard pulse failed: \(error)")
        }

        // Восстанавливаем автояркость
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
}
