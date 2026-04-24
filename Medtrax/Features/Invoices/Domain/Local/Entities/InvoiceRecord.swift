//
//  InvoiceRecord.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

/*
import Foundation
import SwiftData

@Model
final class InvoiceRecord {
    @Attribute(.unique) var id: UUID
    var invoiceRef:    String
    var isPaid: Bool
    var isDraft: Bool?
    
//    var providerName:     String
//    var providerAddress:  String
//    var providerSubtitle: String?
//    var providerPhone:    String?
//    var providerEmail:    String?
//
//    var billedToName:    String
//    var billedToAddress: String
//    var billedToEmail:   String?
    
    var invoiceNumber: String
    var issueDate:     Date
    var dueDate:       Date
//    var terms:         String

    @Relationship(deleteRule: .cascade)
    var lineItems: [LineItemRecord] = []
    var subtotal: Double
    
    var paymentInstructions: String
    var footerNote:          String
    
    var isSynced = false
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    
    // Relationships
    // Many-to-one (optional)
//    @Relationship(/*inverse: \ClientRecord.invoices*/)
//    var client: ClientRecord? // default deleteRule is .nullify
    var clientId: UUID?
    // Flattened SubClient fields instead of storing SubClient as Codable in SwiftData
    var subClientId: UUID?
    var subClientName: String?
    var subClientContactPerson: String?
    var subClientEmail: String?
    var subClientPhone: String?
    var subClientNotes: String?
//    var subClient: SubClient?
    
    init(
        id: UUID = UUID(),
        invoiceRef: String,
        isPaid: Bool = false,
        isDraft: Bool?,
//        providerName: String,
//        providerAddress: String,
//        providerSubtitle: String? = nil,
//        providerPhone: String? = nil,
//        providerEmail: String? = nil,
//        billedToName: String,
//        billedToAddress: String,
//        billedToEmail: String? = nil,
        invoiceNumber: String,
        issueDate: Date,
        dueDate: Date,
//        terms: String,
//        lineItems: [LineItemRecord],
        subtotal: Double,
        paymentInstructions: String,
        footerNote: String,
        isSynced: Bool = false,
        createdAt: Date,
        updatedAt: Date,
        clientId: UUID?,
        subClient: SubClient?,
    ) {
        self.id = id
        self.invoiceRef = invoiceRef
        self.isPaid = isPaid
        self.isDraft = isDraft
//        self.providerName = providerName
//        self.providerAddress = providerAddress
//        self.providerSubtitle = providerSubtitle
//        self.providerPhone = providerPhone
//        self.providerEmail = providerEmail
//        self.billedToName = billedToName
//        self.billedToAddress = billedToAddress
//        self.billedToEmail = billedToEmail
        self.invoiceNumber = invoiceNumber
        self.issueDate = issueDate
        self.dueDate = dueDate
//        self.terms = terms
//        self.lineItems = lineItems
        self.subtotal = subtotal
        self.clientId = clientId
        self.subClientId = subClient?.id
        self.subClientName = subClient?.name
        self.subClientContactPerson = subClient?.contactPerson
        self.subClientEmail = subClient?.email
        self.subClientPhone = subClient?.phone
        self.subClientNotes = subClient?.notes
        self.paymentInstructions = paymentInstructions
        self.footerNote = footerNote
        self.isSynced = isSynced
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
*/
