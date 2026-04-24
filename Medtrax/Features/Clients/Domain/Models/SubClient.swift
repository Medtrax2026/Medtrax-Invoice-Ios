//
//  SubClient.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 24/03/2026.
//

import Foundation

struct SubClient: Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var contactPerson: String?
    var email: String?
    var phone: String?
    var notes: String?
}
