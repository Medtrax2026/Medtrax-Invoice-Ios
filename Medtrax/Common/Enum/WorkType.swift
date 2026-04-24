//
//  WorkType.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import Foundation

enum WorkType: String, Codable, CaseIterable {
    case workDay = "Work Day"
    case travelDay = "Travel Day"
}

extension WorkType {
    var allowedBillingUnits: [BillingUnit] {
        switch self {
        case .workDay:
            return [.day, .hour]
        case .travelDay:
            return [.day]
        }
    }

    var defaultBillingUnit: BillingUnit {
        allowedBillingUnits.first ?? .day
    }
}
