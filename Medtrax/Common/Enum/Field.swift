//
//  Field.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import Foundation

enum AuthenticationField: Hashable {
    case firstName,
         lastName,
         email,
         phone,
         password,
         newPassword,
         confirmPassword,
         professionalTitle,
         businessName,
         businessEmail,
         addressLine1,
         addressLine2,
         city,
         state,
         zipCode
}

enum ClientField: Hashable {
    case clientName,
         contactPerson,
         contactEmail,
         contactNumber,
         clientNotes
}

enum InvoiceField: Hashable {
    case invoiceNotes,
         otherDescription,
         location,
         quantity,
         rate,
         totalMiles,
         ratePerMile,
         numberOfDays,
         ratePerDay,
         bonus
}
struct InvoiceRowFocusID: Hashable {
    let row: Int
    let field: InvoiceField
}
