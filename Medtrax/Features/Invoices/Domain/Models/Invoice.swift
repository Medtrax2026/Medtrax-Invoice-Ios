//
//  Invoice.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import Foundation

struct Invoice: Codable, Equatable, Hashable, Identifiable {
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
    
    var isSynced: Bool  = false
    var createdAt: Date = .now
    var updatedAt: Date = .now
    
    var lineItemsSubtotal: Double {
        lineItems.map(\.amount).reduce(0, +)
    }
    
    var mileageSubtotal: Double {
        lineItems.map(\.mileageAmount).reduce(0, +)
    }
    
    var perDiemSubtotal: Double {
        lineItems.map(\.perDiemAmount).reduce(0, +)
    }
    
    var bonusSubtotal: Double {
        lineItems.map(\.bonusAmount).reduce(0, +)
    }
    
    var subtotalValue: Double {
        lineItemsSubtotal + mileageSubtotal + perDiemSubtotal + bonusSubtotal
    }
    
    var overDue: Bool {
        !isPaid && dueDate < Date()
    }
    
    func getNextLineItemDate() -> Date? {
        return lineItems.map(\.dateOfService).max()?.addingTimeInterval(86400)
    }
}

extension Invoice {
    
    func toCloud() -> CloudInvoice {
        CloudInvoice(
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
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    func toRealm() -> RealmInvoiceObject {
        let object = RealmInvoiceObject()
        object.update(from: self)
        return object
    }
}

extension Invoice {
    func invoiceDateRangeText() -> String {
        let days = lineItems.map { $0.dateOfService.stripTime() }.sorted()
        guard let first = days.first, let last = days.last else { return "—" }
        if Calendar.current.isDate(first, inSameDayAs: last) { return first.shortDate() }
        return "\(first.shortDate()), \(last.shortDate())"
    }
}
enum BillingUnit: String, Codable, CaseIterable, Hashable {
    case day = "Day"
    case hour = "Hour"

    var title: String { rawValue }
}

extension Invoice {
    static func invoicePrefix(for year: Int) -> String {
        "INV-\(year)-"
    }

    static func formatInvoiceNumber(year: Int, sequence: Int) -> String {
        let numberPart = String(format: "%03d", sequence)
        return "\(invoicePrefix(for: year))\(numberPart)"
    }

    static func extractSequence(from invoiceNumber: String, year: Int) -> Int? {
        let prefix = invoicePrefix(for: year)
        guard invoiceNumber.hasPrefix(prefix) else { return nil }

        let suffix = String(invoiceNumber.dropFirst(prefix.count))
        guard suffix.count == 3, let value = Int(suffix) else { return nil }
        return value
    }
}
