//
//  CloudClient.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 24/03/2026.
//

import Foundation

struct CloudClient: Identifiable, Equatable, Hashable , Codable{
    let id: UUID
    var name: String
    var contactPerson: String?
    var email: String?
    var phone: String?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
    var invoiceIds: [String]?
    
    func toDomain() -> Client {
        Client(
            id: id,
            name: name,
            contactPerson: contactPerson,
            email: email,
            phone: phone,
            notes: notes,
            isSynced: true,
            createdAt: createdAt,
            updatedAt: updatedAt,
            invoiceIds: invoiceIds
        )
    }
}
