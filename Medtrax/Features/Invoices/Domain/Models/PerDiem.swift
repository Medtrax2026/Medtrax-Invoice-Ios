//
//  PerDiem.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import Foundation

struct PerDiem: Equatable, Codable, Hashable {
    var days: Int = 0
    var ratePerDay: Double = 0
    var amount: Double { Double(days) * ratePerDay }
}
