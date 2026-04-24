//
//  StoreError.swift
//  MedTrax
//
//  Created by Hammad Tahir on 26/02/2026.
//

import Foundation

enum StoreError: LocalizedError {
    case recordNotFound
    case recordAlreadyExists

    var errorDescription: String? {
        switch self {
        case .recordNotFound:
            return "Record not found."
        case .recordAlreadyExists:
            return "Record already exists."
        }
    }
}
