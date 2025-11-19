//
//  RelateAIApp.swift
//  RelateAI
//

import SwiftUI

@main
struct RelateAIApp: App {
    // Tema için tek global SettingsViewModel
    @StateObject private var settingsVM = SettingsViewModel()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                OnboardingView()
            }
            .environmentObject(settingsVM)
            // 👇 HER ZAMAN LIGHT MODE
            .preferredColorScheme(.light)
        }
    }
}
