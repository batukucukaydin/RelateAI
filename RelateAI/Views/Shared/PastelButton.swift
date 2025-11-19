//
//  PastelButton.swift
//  RelateAI
//

import SwiftUI

struct PastelButton: View {
    var title: String
    var background: Color
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.dmSans(17, weight: .semibold))
                .foregroundColor(.white)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(background)
                        .shadow(color: AppColors.softPeach.opacity(0.35),
                                radius: 10, x: 0, y: 4)
                )
        }
        .buttonStyle(.plain)
    }
}
