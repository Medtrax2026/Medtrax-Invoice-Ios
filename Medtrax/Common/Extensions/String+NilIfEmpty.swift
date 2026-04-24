//
//  String+NilIfEmpty.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import Foundation

extension String {
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
