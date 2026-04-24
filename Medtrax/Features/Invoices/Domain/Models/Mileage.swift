//
//  Mileage.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import Foundation

struct Mileage: Equatable, Codable, Hashable {
    var miles: Double = 0.0
    var ratePerMile: Double = 0.67
    
    var amount: Double { miles * ratePerMile }
}
