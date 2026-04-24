//
//  CustomTabBar.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 05/03/2026.
//


import SwiftUI

struct CustomTabBar: View {
    
    @Binding var selectedTab: Int

    var body: some View {
        
        HStack(spacing: 0) {
            
            BarItem(text: "Invoices", image: .page, index: 0, selectedIndex:  $selectedTab)
            BarItem(text: "Create Invoice",image: .add, index: 1, selectedIndex:  $selectedTab)
            BarItem(text: "Clients",image: .profile, index: 2, selectedIndex:  $selectedTab)
            BarItem(text: "Settings",image: .gear, index: 3, selectedIndex:  $selectedTab)
            
            
        }
        .background(
           RoundedRectangle(cornerRadius: 12)
            .foregroundStyle(.white)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 8, y: 0)
    }
}


struct BarItem : View {
    
    var text: String
    
    var image: ImageResource
    
    var index: Int
    
    
    @Binding var selectedIndex: Int
    
    var body: some View {
        Button {
            selectedIndex = index
        } label: {
            VStack(spacing: 4) {
                Image(image)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(selectedIndex == index ? Color.appBlue : Color.appGray)
                    .frame(width: 20, height: 20)
                
                Text(text)
                    .font(selectedIndex == index ? .sfRounded(size: 14, weight: .bold) : .sfRounded(size: 14, weight: .regular) )
                    .foregroundStyle(selectedIndex == index ? .appBlue : .appGray)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                   Capsule()
                        .frame(width: 24, height: 2)
                        .foregroundStyle(selectedIndex == index ? .appBlue : .clear)
                        .padding(.top, 3)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 18)
            .padding(.bottom, 8)
        }
    }
}
