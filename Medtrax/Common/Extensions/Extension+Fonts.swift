//
//  FontType.swift
//  MedTrax
//
//  Created by Hadi on 24/02/2026.
//


import SwiftUI

extension Font {
    
//    static func sfRounded(weight: FontType, size: CGFloat) -> Font {
//        return Font.custom("sfRounded-\(weight.rawValue)", size: size) // SF Pro Rounded"
//    }
    static func sfRounded(size: CGFloat, weight: Font.Weight) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

enum FontType: String {
    case regular = "Regular"
    case medium = "Medium"
    case semiBold = "SemiBold"
    case bold = "Bold"
}
