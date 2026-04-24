//
//  ClientFormViewModel.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import Foundation
import Combine

@MainActor
final class ClientFormViewModel: ObservableObject {

    @Published var name: String = ""
    @Published var contactPerson: String = ""
    @Published var email: String = ""
    @Published var phone: String = ""
    @Published var notes: String = ""
    @Published var errorMessage: String?
    @Published var didTapSave = false
    @Published var isSaving = false

    let mode: ClientFormMode

    private let clientRepo: ClientRepository
    private let invoiceRepo: InvoiceRepository

    init(mode: ClientFormMode, clientRepo: ClientRepository, invoiceRepo: InvoiceRepository) {
        self.mode = mode
        self.clientRepo = clientRepo
        self.invoiceRepo = invoiceRepo
        populateIfNeeded()
    }

    var editingClient: Client? {
        mode.client
    }

    private func populateIfNeeded() {
        guard let client = editingClient else { return }
        name = client.name
        contactPerson = client.contactPerson ?? ""
        email = client.email ?? ""
        phone = client.phone ?? ""
        notes = client.notes ?? ""
    }

    func save() async -> Bool {
        // Prevent double-tap saving
        guard !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        
        didTapSave = true

        guard validateFields() else { return false }
        
        let now = Date()
        let client = Client(
            id: editingClient?.id ?? UUID(),
            name: name.trimmed(),
            contactPerson: contactPerson.nilIfEmpty,
            email: email.nilIfEmpty,
            phone: phone.nilIfEmpty,
            notes: notes.nilIfEmpty,
            isSynced: false,
            createdAt: editingClient?.createdAt ?? now,
            updatedAt: now,
            invoiceIds: editingClient?.invoiceIds
        )

        do {
            switch mode {
            case .create:
                try await clientRepo.create(client: client)
            case .edit:
                try await clientRepo.update(client: client)
                try await invoiceRepo.updateClientInfo(client)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func validateFields() -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Validation.required(trimmedName) else {
            return false
        }
        
        if !email.isEmpty, !Validation.isValidEmail(email) {
            return false
        }
        
        if !phone.isEmpty, !Validation.isValidPhoneNumber(phone) {
            return false
        }
        
        return true
    }
    
    func visibleError(for field: AuthenticationField) -> String? {
        if didTapSave {
            switch field {
            case .email:
                return Validation.emailMessage(email)
                
            case .phone:
                return Validation.phoneMessage(phone)
                
            default: return nil
            }
        }
        return nil
    }
}
