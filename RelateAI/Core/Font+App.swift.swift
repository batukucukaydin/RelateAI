//
//  Font+App.swift
//  RelateAI
//

import SwiftUI

extension Font {
    static func dmSans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom("DM Sans", size: size).weight(weight)
    }
}
