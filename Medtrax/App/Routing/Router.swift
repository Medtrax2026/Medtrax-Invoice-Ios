//
//  Router.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//


import Combine
import Foundation

@MainActor
final class Router: ObservableObject {
    
    @Published var selectedIndex = 0

    // NavigationStack path
    @Published var invoicePath: [InvoiceRoute] = []
    
    @Published var clientPath: [InvoiceRoute] = []
    
    @Published var createInvoicePath: [InvoiceRoute] = []
    
    @Published var onboardingPath: [OnboardingRoute] = []
    
    @Published var settingsPath: [SettingsRoute] = []
    
    @Published var isTabBarHidden: Bool = false
    
    func pushInvoices(_ route: InvoiceRoute) {
        if selectedIndex == 0 {
            invoicePath.append(route)
        }
        else if selectedIndex == 1 {
            createInvoicePath.append(route)
        }
    }
    
    func popToInvoiceEditorKeepingDraft() {
        // Decide which stack we are currently on (Invoices tab vs Create Invoice tab)
        if selectedIndex == 0 {
            guard let idx = invoicePath.lastIndex(where: { route in
                if case .invoiceEditor = route { return true }
                return false
            }) else { return }
            invoicePath = Array(invoicePath.prefix(idx + 1))
        } else if selectedIndex == 1 {
            guard let idx = createInvoicePath.lastIndex(where: { route in
                if case .invoiceEditor = route { return true }
                return false
            }) else { return }
            createInvoicePath = Array(createInvoicePath.prefix(idx + 1))
        }
    }
    
    func popToRootUntilInvoiceDetail() {
        if selectedIndex == 0 {
            guard let index = invoicePath.lastIndex(where: {
                if case .invoiceDetail(invoice: _) = $0 { return true }
                return false
            }) else { return }
            invoicePath = Array(invoicePath.prefix(index + 1))
        }
        else if selectedIndex == 1 {
            guard let index = createInvoicePath.lastIndex(where: { route in
                if case .invoiceDetail(_) = route { return true }
                return false
            }) else { return }
            createInvoicePath = Array(createInvoicePath.prefix(index + 1))
        }
    }
    
    func popToRootCreateInvoice() {
        if selectedIndex == 1 {
            createInvoicePath.removeAll()
            selectedIndex = 0
        } else if selectedIndex == 0 {
            // If called from Invoices tab (rare), just clear invoice stack
            invoicePath.removeAll()
        } else {
            // fallback: still go home
            createInvoicePath.removeAll()
            selectedIndex = 0
        }
    }
    
    func pushOnboarding(_ route: OnboardingRoute) {
        onboardingPath.append(route)
    }
    
    func popOnboarding() {
        _ = onboardingPath.popLast()
    }
    
    func popToRootOnBoarding() {
        onboardingPath.removeAll()
    }
    
    func pushSettings(route: SettingsRoute) {
        settingsPath.append(route)
    }
    
    func popSettings() {
        _ = settingsPath.popLast()
    }
    
    func popToRootSettings() {
        settingsPath.removeAll()
    }
}
