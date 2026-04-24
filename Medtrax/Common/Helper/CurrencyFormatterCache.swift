//
//  CurrencyFormatterCache.swift
//  MedTrax
//
//  Created by Hammad Tahir on 24/02/2026.
//

import Foundation

class CurrencyFormatterCache {
//    static var cache: [String: NumberFormatter] = [:]
//    static let lock = NSLock()

    static func formatter(symbol: String) -> NumberFormatter {
//        lock.lock(); defer { lock.unlock() }
//        if let existing = cache[symbol] { return existing }
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencySymbol = symbol
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
//        cache[symbol] = f
        return f
    }
}
