//
//  InvoiceRepositoryImpl.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 26/02/2026.
//

import Foundation
import FirebaseAuth
import Combine

final class InvoiceRepositoryImpl: InvoiceRepository {
    
    var invoicePublisher: AnyPublisher<Void, Never> {
        subject.eraseToAnyPublisher()
    }
    
    var subject: PassthroughSubject<Void, Never> = .init()
    
    private let localStore: LocalInvoiceStore
    private let remoteStore: RemoteInvoiceStore
    private let userSession: UserSessionProviding
    private var connected = false
    private var isSyncingLocal = false
    private var isSyncingCloud = false
    
    init(
        localStore: LocalInvoiceStore,
        remoteStore: RemoteInvoiceStore,
        userSession: UserSessionProviding,
    ) {
        self.localStore = localStore
        self.remoteStore = remoteStore
        self.userSession = userSession
    }
    
    func create(invoice: Invoice) async throws {
        guard let uid = userSession.uid else { return }
        var invoice = invoice
        invoice.subtotal = invoice.subtotalValue // save total value one last time for checking from firestore
        try await localStore.upsert(invoice: invoice)
        try await remoteStore.create(invoice.toCloud(), uid: uid)
        invoice.isSynced = true
        try await localStore.upsert(invoice: invoice)
        subject.send()
    }
    
    func update(invoice: Invoice) async throws {
        guard let uid = userSession.uid else { return }
        var invoice = invoice
        invoice.subtotal = invoice.subtotalValue // update total value from calculated
        try await localStore.upsert(invoice: invoice)
        try await remoteStore.update(invoice.toCloud(), uid: uid)
        subject.send()
    }
    
    func updateClientInfo(_ client: Client) async throws {
        guard let uid = userSession.uid else { return }
        var invoices = try await localStore.fetch(clientId: client.id)
        for index in 0..<invoices.count {
            invoices[index].subClient = client.toSubClient()
        }
        try await remoteStore.updateInvoices(invoices.map({ $0.toCloud() }), uid: uid)
        for invoice in invoices {
            try? await localStore.upsert(invoice: invoice)
        }
        subject.send()
    }
    
    func delete(invoice: Invoice) async throws {
        guard let uid = userSession.uid else { return }
        try await remoteStore.delete(id: invoice.id, uid: uid) // delete remote first
        try await localStore.delete(id: invoice.id)
        subject.send()
    }
    
    func fetchLocal() async throws -> [Invoice] {
        try await localStore.fetchAll()
        
    }
    
    func sync() async throws {
        guard connected else { return }
        try await syncCloud()
        try await syncLocal()
    }
    
    func eraseLocal() async throws {
        try await localStore.deleteAll()
    }
    
    private func syncLocal() async throws {
        guard isSyncingLocal == false else { return }
        isSyncingLocal = true
        defer { Task { isSyncingLocal = false } }
        guard let uid = self.userSession.uid else {
            print("no uid found for syncing local changes")
            return
        }
        let unsavedInvoices = try await localStore.fetchUnsaved()
        await withTaskGroup(of: Void.self) { tg in
            for invoice in unsavedInvoices {
                tg.addTask {
                    do {
                        var invoice = invoice
                        try await self.remoteStore.create(invoice.toCloud(), uid: uid)
                        print("Local Invoice \(invoice.id) synced to cloud")
                        invoice.isSynced = true
                        try await self.updateLocally(invoice: invoice)
                    }
                    catch {
                        print("Invoice sync failed: \(error.localizedDescription)")
                    }
                }
            }
            await tg.waitForAll()
        }
    }
    
    private func syncCloud() async throws {
        guard isSyncingCloud == false else { return }
        isSyncingCloud = true
        defer { Task { isSyncingCloud = false } }
        guard let uid = userSession.uid else { return }
        let date = Constants.lastInvoiceDate
        let latestInvoices = try await remoteStore.fetch(after: date, uid: uid).map({ $0.toDomain() })
        for invoice in latestInvoices {
            do {
                try await self.updateLocally(invoice: invoice)
            }
            catch {
                print("Failed to sync invoice from cloud: \(error)")
            }
        }
        if let latestDate = latestInvoices.map({ $0.updatedAt }).max() {
            Constants.lastInvoiceDate = latestDate
        }
    }
    
    private func updateLocally(invoice: Invoice) async throws {
        try await localStore.upsert(invoice: invoice)
        subject.send()
    }
    
    func setConnected(_ on: Bool) async {
        if connected != on {
            connected = on
        }
        do {
            try await sync()
        }
        catch {
            print("Failed to sync invoices: \(error)")
        }
    }
    
    func generateNextInvoiceNumber(for date: Date) async throws -> String {
        let year = Calendar.current.component(.year, from: date)
        let invoices = try await localStore.fetchAll()
        let maxSequence = invoices
            .compactMap { Invoice.extractSequence(from: $0.invoiceNumber, year: year) }
            .max() ?? 0

        return Invoice.formatInvoiceNumber(year: year, sequence: maxSequence + 1)
    }
    
    func fetchLocal(id: UUID) async -> Invoice? {
        return try? await localStore.fetch(id: id)
    }
}
