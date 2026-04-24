//
//  CloudInvoice.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 16/03/2026.
//

import Foundation

struct CloudInvoice: Codable {
    var id: UUID = UUID()
    var invoiceRef:    String = ""
    var isPaid: Bool = false
    var isDraft: Bool = false
    
    var clientId: UUID?
    var subClient: SubClient?
    
    var invoiceNumber: String = ""
    var issueDate: Date = .now
    var dueDate: Date = .now.addingTimeInterval(86400)
    
    
    var lineItems: [InvoiceLineItem] = []
    
    var subtotal: Double = 0
    
    var paymentInstructions: String = ""
    var footerNote:          String = ""
    var createdAt: Date = .now
    var updatedAt: Date = .now
    
    init(
        id: UUID,
        invoiceRef: String,
        isPaid: Bool,
        isDraft: Bool,
        clientId: UUID? = nil,
        subClient: SubClient? = nil,
        invoiceNumber: String,
        issueDate: Date,
        dueDate: Date,
        lineItems: [InvoiceLineItem],
        subtotal: Double,
        paymentInstructions: String,
        footerNote: String,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.invoiceRef = invoiceRef
        self.isPaid = isPaid
        self.isDraft = isDraft
        self.clientId = clientId
        self.subClient = subClient
        self.invoiceNumber = invoiceNumber
        self.issueDate = issueDate
        self.dueDate = dueDate
        self.lineItems = lineItems
        self.subtotal = subtotal
        self.paymentInstructions = paymentInstructions
        self.footerNote = footerNote
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.invoiceRef = try container.decode(String.self, forKey: .invoiceRef)
        self.isPaid = try container.decode(Bool.self, forKey: .isPaid)
        self.isDraft = try container.decode(Bool.self, forKey: .isDraft)
        if let clientId = try? container.decodeIfPresent(UUID.self, forKey: .clientId) {
            self.clientId = clientId
        }
        // optional decode subClient
        if let client = try? container.decodeIfPresent(SubClient.self, forKey: .subClient) {
            self.subClient = client
        }
        self.invoiceNumber = try container.decode(String.self, forKey: .invoiceNumber)
        self.issueDate = try container.decode(Date.self, forKey: .issueDate)
        self.dueDate = try container.decode(Date.self, forKey: .dueDate)
        self.lineItems = try container.decode([InvoiceLineItem].self, forKey: .lineItems)
        self.subtotal = try container.decode(Double.self, forKey: .subtotal)
        self.paymentInstructions = try container.decode(String.self, forKey: .paymentInstructions)
        self.footerNote = try container.decode(String.self, forKey: .footerNote)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
    
    func toDomain() -> Invoice {
        Invoice(
            id: id,
            invoiceRef: invoiceRef,
            isPaid: isPaid,
            isDraft: isDraft,
            clientId: clientId,
            subClient: subClient,
            invoiceNumber: invoiceNumber,
            issueDate: issueDate,
            dueDate: dueDate,
            lineItems: lineItems,
            subtotal: subtotal,
            paymentInstructions: paymentInstructions,
            footerNote: footerNote,
            isSynced: true,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
