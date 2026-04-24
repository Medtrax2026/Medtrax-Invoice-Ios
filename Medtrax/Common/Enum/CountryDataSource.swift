//
//  CountryDataSource.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation

enum CountryDataSource {
    static func all(locale: Locale = .current) -> [Country] {
        Locale.Region.isoRegions
            .compactMap { region in
                let code = region.identifier
                guard let name = locale.localizedString(forRegionCode: code) else { return nil }
                return Country(code: code, name: name)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
