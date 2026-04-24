//
//  Extension+String.swift
//  MedTrax
//
//  Created by Hammad Tahir on 24/02/2026.
//


import Foundation
extension String {
    var lines: [String] {
        self.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

extension String {
    
    func trimmed() -> String {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func trimmedOrNil() -> String? {
        let t = trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}

extension String {
    func splitFirstAndLastName() -> (firstName: String, lastName: String) {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)

        guard let first = parts.first else {
            return ("", "")
        }

        if parts.count == 1 {
            return (first, "")
        }

        return (first, parts.dropFirst().joined(separator: " "))
    }
}

extension Collection where Element == String {
    func mergedName() -> String {
        self
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

extension Sequence where Element: Hashable {
    func hasDuplicates() -> Bool {
        var seen = Set<Element>()
        for element in self {
            if !seen.insert(element).inserted {
                return true // Found a duplicate, return immediately
            }
        }
        return false // No duplicates found after checking all elements
    }
}

