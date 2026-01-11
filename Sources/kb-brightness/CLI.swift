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
            Task {
                let pulse = KeyboardPulse()
                await pulse.start()
                exit(0)
            }
            dispatchMain()
        default:
            printUsage()
        }
    }

    static func printUsage() {
        print("""
        Usage:
          kb-brightness get
          kb-brightness set <0.0 - 1.0>
          kb-brightness pulse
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
}
