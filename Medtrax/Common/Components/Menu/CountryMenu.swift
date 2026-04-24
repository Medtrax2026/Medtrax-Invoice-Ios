//
//  Country.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//


import SwiftUI

struct Country: Identifiable, Hashable, Codable {
    let code: String
    let name: String
    var id: String { code }
}


struct CountryMenu: View {
    let title: String
    @Binding var selected: Country?

    private let countries = CountryDataSource.all()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundStyle(.appBlack)

            HStack {
                Text(selected?.name ?? "country")
                    .foregroundStyle(selected == nil ? .secondary : .primary)

                Spacer()

                Menu {
                    // iOS Menu has a height limit; it becomes scrollable automatically.
                    ForEach(countries) { country in
                        Button(country.name) {
                            selected = country
                        }
                    }
                } label: {
                    Image(systemName: "chevron.down")
                        .foregroundStyle(.appBlack)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 8)
                        .contentShape(Rectangle())
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 21)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.lightGray, lineWidth: 1)
            )
            .frame(height: 59)
        }
    }
}
