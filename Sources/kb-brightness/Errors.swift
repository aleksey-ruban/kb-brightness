//
//  KBError.swift
//  kb-brightness
//
//  Created by Aleksey Ruban on 11.01.2026.
//

import Foundation

enum KBError: LocalizedError {
    case apiUnavailable
    case methodUnavailable

    var errorDescription: String? {
        switch self {
        case .apiUnavailable:
            return "CoreBrightness Keyboard API is unavailable"
        case .methodUnavailable:
            return "Required CoreBrightness method not found"
        }
    }
}
