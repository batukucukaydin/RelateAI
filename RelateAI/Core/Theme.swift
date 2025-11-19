//
//  Theme.swift
//  RelateAI
//

import SwiftUI

struct AppBackground: View {
    @EnvironmentObject var settings: SettingsViewModel
    
    /// Seçili temaya göre gradient renkleri – biraz daha dramatik
    private var gradientColors: [Color] {
        switch settings.theme {
        case .green:
            // Yeşil odaklı, eski look’a yakın ama daha dolu
            return [
                AppColors.softGreen.opacity(0.85),
                AppColors.softYellow.opacity(0.95)
            ]
            
        case .blue:
            return [
                AppColors.softBlue.opacity(0.9),
                AppColors.softGreen.opacity(0.35)
            ]
            
        case .pink:
            return [
                AppColors.softPink.opacity(0.9),
                AppColors.softYellow.opacity(0.9)
            ]
            
        case .peach:
            return [
                AppColors.softPeach.opacity(0.95),
                AppColors.softYellow.opacity(0.9)
            ]
            
        case .yellow:
            return [
                AppColors.softYellow.opacity(0.97),
                Color.white.opacity(0.9)
            ]
        }
    }
    
    var body: some View {
        LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
