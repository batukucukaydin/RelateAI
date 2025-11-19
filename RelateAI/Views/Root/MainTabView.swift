//
//  MainTabView.swift
//  RelateAI
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var settingsVM = SettingsViewModel()
    
    var body: some View {
        TabView {
            NavigationStack {
                ChatView()
                    .environmentObject(settingsVM)
            }
            .tabItem {
                Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
            }
            
            NavigationStack {
                MessageAnalysisView()
                    .environmentObject(settingsVM)
            }
            .tabItem {
                Label("Analysis", systemImage: "text.magnifyingglass")
            }
        }
        // 🔹 Tab ikonları & accent rengi seçili temaya göre
        .tint(settingsVM.primaryColor)
        // AppBackground için de aynı instance’ı tüm hiyerarşiye verelim
        .environmentObject(settingsVM)
    }
}
