//
//  AppRoute.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//


import Foundation

// Keep it Hashable so it can go into NavigationStack path.
enum InvoiceRoute: Hashable {
    // Invoices
    case invoiceDetail(invoice: Invoice)
    case invoiceEditor(mode: InvoiceEditorMode)
    case lineItemsEditor(invoice: Invoice, mode: LineItemEditor)
    case invoiceSummaryDetails(invoice: Invoice)
}


enum SettingsRoute: Hashable {
    case editProfile
    case businessInfo
    case clients(showBackButton: Bool)
    case changePassword(email: String)
    case privacySupport
    case contactSupport
}

enum OnboardingRoute {
    case signUp
    case resetPassword
}

enum InvoiceEditorMode: Hashable {
    case create(client: Client)
    case quickEdit(invoice: Invoice)
    case fullEdit(invoice: Invoice)
    
    var navTitle: String {
        switch self {
        case .create:
            "Create Invoice"
        case .quickEdit, .fullEdit:
            "Edit Invoice"
        }
    }
    
    var buttonText: String {
        switch self {
        case .create, .fullEdit:
            "Continue to Line Items"
        case .quickEdit:
            "Save"
        }
    }
}
