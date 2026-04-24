//
//  RealmStoreConfiguration.swift
//  Medtrax
//
//  Created by Codex on 09/08/2025.
//

import Foundation
import RealmSwift

enum RealmStoreConfiguration {
    static func makeConfiguration(inMemory: Bool = false) -> Realm.Configuration {
        var configuration = Realm.Configuration(
            schemaVersion: 2,
            objectTypes: [
                RealmClientObject.self,
                RealmInvoiceObject.self,
                RealmLineItemObject.self
            ]
        )

        if inMemory {
            configuration.inMemoryIdentifier = "MedtraxLocalStore"
            return configuration
        }

        let directoryURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Medtrax", isDirectory: true)

        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        configuration.fileURL = directoryURL.appendingPathComponent("LocalStore.realm")
        return configuration
    }
}
