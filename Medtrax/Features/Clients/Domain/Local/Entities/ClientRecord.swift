//
//  ClientRecord.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//
/*

import Foundation
import SwiftData

@Model
final class ClientRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var contactPerson: String?
    var email: String?
    var phone: String?
    var notes: String?
    var isSynced = false
    var createdAt: Date
    var updatedAt: Date

    // Relationship One-to-many
//    @Relationship(deleteRule: .nullify, inverse: \InvoiceRecord.client)
//    var invoices: [InvoiceRecord] = []
    var invoiceIds: [String]?

    init(
        id: UUID = UUID(),
        name: String,
        contactPerson: String? = nil,
        email: String? = nil,
        phone: String? = nil,
        notes: String? = nil,
        isSynced: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        invoiceIds: [String]?
    ) {
        self.id = id
        self.name = name
        self.contactPerson = contactPerson
        self.email = email
        self.phone = phone
        self.notes = notes
        self.isSynced = isSynced
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.invoiceIds = invoiceIds
    }

}

*/
