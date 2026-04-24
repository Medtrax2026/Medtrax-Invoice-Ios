//
//  FormError.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import Foundation

struct FormError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}
