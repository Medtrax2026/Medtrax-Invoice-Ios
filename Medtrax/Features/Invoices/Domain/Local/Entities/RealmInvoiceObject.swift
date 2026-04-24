//
//  RealmInvoiceObject.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 19/03/2026.
//

import RealmSwift
import Foundation

final class RealmInvoiceObject: Object {
    @Persisted(primaryKey: true) var id: UUID = UUID()
    @Persisted var invoiceRef: String = ""
    @Persisted var isPaid: Bool = false
    @Persisted var isDraft: Bool?
    @Persisted var invoiceNumber: String = ""
    @Persisted(indexed: true) var issueDate: Date = .now
    @Persisted var dueDate: Date = .now
    @Persisted var lineItems: List<RealmLineItemObject>
    @Persisted var subtotal: Double = 0
    @Persisted var paymentInstructions: String = ""
    @Persisted var footerNote: String = ""
    @Persisted(indexed: true) var isSynced: Bool = false
    @Persisted var createdAt: Date = .now
    @Persisted var updatedAt: Date = .now
    @Persisted(indexed: true) var clientId: UUID?
    @Persisted(indexed: true) var subClientId: UUID?
    @Persisted var subClientName: String?
    @Persisted var subClientContactPerson: String?
    @Persisted var subClientEmail: String?
    @Persisted var subClientPhone: String?
    @Persisted var subClientNotes: String?
    
    func update(from invoice: Invoice) {
        if invoice.id != self.id {
            self.id = invoice.id
        }
        self.invoiceRef = invoice.invoiceRef
        self.isPaid = invoice.isPaid
        self.isDraft = invoice.isDraft
        self.invoiceNumber = invoice.invoiceNumber
        self.issueDate = invoice.issueDate
        self.dueDate = invoice.dueDate
        self.subtotal = invoice.subtotal
        self.paymentInstructions = invoice.paymentInstructions
        self.footerNote = invoice.footerNote
        self.isSynced = invoice.isSynced
        self.createdAt = invoice.createdAt
        self.updatedAt = invoice.updatedAt
        self.clientId = invoice.clientId
        self.subClientId = invoice.subClient?.id
        self.subClientName = invoice.subClient?.name
        self.subClientContactPerson = invoice.subClient?.contactPerson
        self.subClientEmail = invoice.subClient?.email
        self.subClientPhone = invoice.subClient?.phone
        self.subClientNotes = invoice.subClient?.notes
        self.lineItems.removeAll()
        self.lineItems.append(objectsIn: invoice.lineItems.map({ $0.toRealm() }))
    }
    
    func toDomain() -> Invoice {
        Invoice(
            id: id,
            invoiceRef: invoiceRef,
            isPaid: isPaid,
            isDraft: isDraft ?? false,
            clientId: clientId,
            subClient: makeSubClient(),
            invoiceNumber: invoiceNumber,
            issueDate: issueDate,
            dueDate: dueDate,
            lineItems: lineItems.map({ $0.toDomain() }),
            subtotal: subtotal,
            paymentInstructions: paymentInstructions,
            footerNote: footerNote,
            isSynced: isSynced,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    func makeSubClient() -> SubClient? {
        guard let id = subClientId, let name = subClientName else {
            return nil
        }

        return SubClient(
            id: id,
            name: name,
            contactPerson: subClientContactPerson,
            email: subClientEmail,
            phone: subClientPhone,
            notes: subClientNotes
        )
    }
}
