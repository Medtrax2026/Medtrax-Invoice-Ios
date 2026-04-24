//
//  InvoiceFilterComponent.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 17/03/2026.
//

import SwiftUI

struct InvoiceFilterComponent: View {
    
    @Binding var selectedFilter: InvoiceStatus
    let width: CGFloat
    
    private let insetPadding: CGFloat = 6
    
    private var selectedIndex: Int {
        InvoiceStatus.allCases.firstIndex(of: selectedFilter) ?? 0
    }
    
    var body: some View {
        let insetWidth = width - (insetPadding * 2)
        let buttonWidth = insetWidth / CGFloat(InvoiceStatus.allCases.count)
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.segmentBackground)
            
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.appBlue)
                .frame(width: buttonWidth, height: 51 - (insetPadding * 2))
                .offset(x: CGFloat(selectedIndex) * buttonWidth + insetPadding)
                .animation(.snappy(duration: 0.25), value: selectedFilter)
            
            HStack(spacing: 0) {
                ForEach(InvoiceStatus.allCases, id: \.self) { filter in
                    Button {
                        withAnimation {
                            selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.sfRounded(size: 14, weight: .regular))
                            .foregroundStyle(selectedFilter == filter ? .white : .appGray)
                            .frame(maxWidth: .infinity)
                            .frame(height: 51)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, insetPadding)
        }
        .frame(width: width, height: 51)
    }
}
