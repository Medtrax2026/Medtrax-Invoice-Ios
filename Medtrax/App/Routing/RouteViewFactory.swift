//
//  RouteViewFactory.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

import SwiftUI

struct RouteViewFactory {

    let container: AppContainer

    @ViewBuilder
    func makeInvoiceFactory(_ route: InvoiceRoute) -> some View {
        switch route {
            
        // MARK: - Invoices
        case .invoiceDetail(invoice: let invoice):
            InvoiceDetailView(invoice: invoice, invoiceRepo: container.invoiceRepo, session: container.session)
            
        case .invoiceEditor(mode: let mode):
            InvoiceFormView(mode: mode)
            
        case .lineItemsEditor(let invoice, let mode):
            LineItemEditorView(invoice: invoice, mode: mode, invoiceRepo: container.invoiceRepo)
            
        case .invoiceSummaryDetails(let invoice):
            InvoiceSummaryDetailView(invoice: invoice, invoiceRepo: container.invoiceRepo)

        }
    }
    
    @ViewBuilder
    func makeSettingsRoute(_ route: SettingsRoute) -> some View {
        switch route {
        case .editProfile:
            EditProfileView()
        case .businessInfo:
            EditBusinessInfoView()
        case .clients(let showBackButton):
            ClientsView(clientRepo: container.clientRepo, showBackButton: showBackButton)
        case .changePassword(let email):
            ChangePasswordView(email: email)
        case .privacySupport:
            Text("Privacy Support")
        case .contactSupport:
            ContactSupportView()
        }
    }
}
