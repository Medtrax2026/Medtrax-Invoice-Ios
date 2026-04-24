//
//  SwiftDataStack.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

/*
import Foundation
import SwiftData

final class SwiftDataStack {
    let container: ModelContainer

    init(inMemory: Bool = false) {
        let schema = Schema([
            ClientRecord.self,
            InvoiceRecord.self,
            MileageRecord.self,
            PerDiemRecord.self
        ])

        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )

        do {
            self.container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("SwiftDataStack init failed: \(error)")
        }
    }

    @MainActor
    func makeContext() -> ModelContext {
        ModelContext(container)
    }
}
*/
