//
//  main.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

func getKeyboardBrightnessClient() -> NSObject? {
    guard let cls = NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type else {
        return nil
    }
    return cls.init()
}

func getBrightness(client: NSObject) -> Float? {
    let selector = NSSelectorFromString("brightnessForKeyboard:")
    guard client.responds(to: selector) else { return nil }

    typealias Fn = @convention(c) (AnyObject, Selector, Int) -> Float
    let imp = client.method(for: selector)
    let fn = unsafeBitCast(imp, to: Fn.self)

    return fn(client, selector, 0)
}

func setBrightness(client: NSObject, value: Float) -> Bool {
    let selector = NSSelectorFromString("setBrightness:forKeyboard:")
    guard client.responds(to: selector) else { return false }

    typealias Fn = @convention(c) (AnyObject, Selector, Float, Int) -> Void
    let imp = client.method(for: selector)
    let fn = unsafeBitCast(imp, to: Fn.self)

    fn(client, selector, value, 0)
    return true
}




func printUsage() {
    print("""
    Usage:
      kb-brightness get
      kb-brightness set <0.0-1.0>
    """)
}

let args = CommandLine.arguments

guard let client = getKeyboardBrightnessClient() else {
    fatalError("❌ KeyboardBrightnessClient not found (CoreBrightness unavailable)")
}

guard args.count >= 2 else {
    printUsage()
    exit(1)
}

switch args[1] {
case "get":
    if let value = getBrightness(client: client) {
        print(String(format: "%.3f", value))
    } else {
        fatalError("❌ Failed to get brightness")
    }

case "set":
    guard args.count >= 3, let value = Float(args[2]) else {
        printUsage()
        exit(1)
    }

    let clamped = max(0.0, min(1.0, value))
    if setBrightness(client: client, value: clamped) {
        print("✅ Keyboard brightness set to \(clamped)")
    } else {
        fatalError("❌ Failed to set brightness")
    }

default:
    printUsage()
}
