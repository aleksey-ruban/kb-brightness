//
//  KeyboardBrightness.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

enum KeyboardBrightness {

    private static let keyboardID = 1
    
    // MARK: - Client

    private static func client() throws -> NSObject {
        guard let cls = NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type else {
            throw KBError.apiUnavailable
        }
        return cls.init()
    }
    
    // MARK: - Autobrightness
    
    static func isAutoBrightnessEnabled() throws -> Bool {
        let client = try client()
        let sel = NSSelectorFromString("isAutoBrightnessEnabledForKeyboard:")

        guard client.responds(to: sel) else {
            throw KBError.methodUnavailable
        }

        typealias Fn = @convention(c) (AnyObject, Selector, Int) -> Bool
        let imp = client.method(for: sel)
        let fn = unsafeBitCast(imp, to: Fn.self)

        return fn(client, sel, keyboardID)
    }

    static func setAutoBrightnessEnabled(_ enabled: Bool) throws {
        let client = try client()
        let sel = NSSelectorFromString("enableAutoBrightness:forKeyboard:")

        guard client.responds(to: sel) else {
            throw KBError.methodUnavailable
        }

        typealias Fn = @convention(c) (AnyObject, Selector, Bool, Int) -> Void
        let imp = client.method(for: sel)
        let fn = unsafeBitCast(imp, to: Fn.self)

        fn(client, sel, enabled, keyboardID)
    }

    // MARK: - Brightness Setter and Getter
    
    static func get() throws -> Float {
        let client = try client()
        let sel = NSSelectorFromString("brightnessForKeyboard:")

        guard client.responds(to: sel) else {
            throw KBError.methodUnavailable
        }

        typealias Fn = @convention(c) (AnyObject, Selector, Int) -> Float
        let imp = client.method(for: sel)
        let fn = unsafeBitCast(imp, to: Fn.self)

        return fn(client, sel, keyboardID)
    }

    static func set(_ value: Float) throws {
        let client = try client()
        let sel = NSSelectorFromString("setBrightness:forKeyboard:")

        guard client.responds(to: sel) else {
            throw KBError.methodUnavailable
        }

        typealias Fn = @convention(c) (AnyObject, Selector, Float, Int) -> Void
        let imp = client.method(for: sel)
        let fn = unsafeBitCast(imp, to: Fn.self)

        fn(client, sel, max(0, min(1, value)), keyboardID)
    }
}
