//
//  File.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

enum CLI {
    static func run() {
        let args = CommandLine.arguments

        guard args.count >= 2 else {
            printUsage()
            return
        }

        switch args[1] {
        case "get":
            get()
        case "set":
            set(args)
        case "pulse":
            pulse()
        default:
            printUsage()
        }
    }

    static func printUsage() {
        print("""
        Usage:
          kb-brightness get
              - Get current keyboard brightness.

          kb-brightness set <0.0 - 1.0>
              - Set keyboard brightness to a specific value.

          kb-brightness pulse [--cycle <seconds>]
              - Start smooth pulsing of keyboard backlight.
              - Optional flags:
                  --cycle   Total duration of one pulse cycle (up + down) in seconds. Default: 2.0
              - Press Ctrl+C to stop pulse and restore auto-brightness.
        """)
    }

    static func get() {
        do {
            let value = try KeyboardBrightness.get()
            print(String(format: "%.3f", value))
        } catch {
            fatalError(error.localizedDescription)
        }
    }

    static func set(_ args: [String]) {
        guard args.count >= 3, let value = Float(args[2]) else {
            printUsage()
            return
        }

        do {
            try KeyboardBrightness.set(value)
            print("✅ Set to \(value)")
        } catch {
            fatalError(error.localizedDescription)
        }
    }
    
    static func pulse() {
        let args = CommandLine.arguments
        
        var cycleDuration: TimeInterval = 2.0
        if let index = args.firstIndex(of: "--cycle"), args.count > index + 1 {
            let value = args[index + 1]
            if let t = Double(value) {
                cycleDuration = t
            } else {
                print("⚠️ Invalid --cycle value, using default \(cycleDuration)s")
            }
        }
        
        let pulse = KeyboardPulse(
            cycleDuration: cycleDuration,
            peakHold: 0.5,
            bottomHold: 0.5
        )
        
        let signalSource = DispatchSource.makeSignalSource(signal: SIGINT, queue: .main)
        signal(SIGINT, SIG_IGN)
        signalSource.setEventHandler {
            print("\n🛑 Stopping pulse...")
            pulse.stop()
        }
        signalSource.resume()
        
        Task {
            await pulse.start()
            exit(0)
        }
        dispatchMain()
    }
}
