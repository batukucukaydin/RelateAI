//
//  SettingsViewModel.swift
//  RelateAI
//

import SwiftUI

final class SettingsViewModel: ObservableObject {
    @Published var tone: TonePreference = .soft
    @Published var theme: ThemeOption = .green
    @Published var language: String = "English"
    
    // MARK: - Theme helpers
    
    /// Seçili temaya göre ana renk
    var primaryColor: Color {
        switch theme {
        case .green:  return AppColors.softGreen
        case .blue:   return AppColors.softBlue
        case .pink:   return AppColors.softPink
        case .peach:  return AppColors.softPeach
        case .yellow: return AppColors.softYellow
        }
    }
    
    /// İkinci ton — genelde arka plan gradient’inde kullanacağız
    var secondaryColor: Color {
        primaryColor.opacity(0.35)
    }
}
