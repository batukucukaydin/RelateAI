//
//  PastelCard.swift
//  RelateAI
//


import SwiftUI

struct PastelCard<Content: View>: View {
    var background: Color
    private let content: () -> Content

    init(background: Color, @ViewBuilder content: @escaping () -> Content) {
        self.background = background
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(background)
                .shadow(color: background.opacity(0.35),
                        radius: 10, x: 0, y: 6)
        )
    }
}
