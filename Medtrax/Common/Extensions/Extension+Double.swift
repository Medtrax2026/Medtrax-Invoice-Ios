//
//  Extension+Double.swift
//  MedTrax
//
//  Created by Hammad Tahir on 24/02/2026.
//

import Foundation


extension Double {
    func asCurrency(symbol: String = "$") -> String {
        let formatter = CurrencyFormatterCache.formatter(symbol: symbol)
        return formatter.string(from: NSNumber(value: self))
        ?? "\(symbol)\(String(format: "%.2f", self))"
    }
}

extension Double {
    var cleanMoney: String { String(format: "$%.2f", self) }
    var cleanNumber: String {
        if self == Double(Int(self)) { return String(Int(self)) }
        return String(format: "%.2f", self)
    }
}
