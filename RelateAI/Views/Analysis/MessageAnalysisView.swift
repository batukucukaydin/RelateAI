//
//  MessageAnalysisView.swift
//  RelateAI
//

import SwiftUI

struct MessageAnalysisView: View {
    @EnvironmentObject var settingsVM: SettingsViewModel
    @StateObject private var viewModel: AnalysisViewModel
    @State private var navigateToReplies = false
    
    init() {
        let settings = SettingsViewModel()
        _viewModel = StateObject(wrappedValue: AnalysisViewModel(settings: settings))
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    // Title
                    Text("Conversation Analysis")
                        .font(.dmSans(24, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    
                    // Subtitle
                    Text("Paste a conversation to understand its emotional tone and dynamics.")
                        .font(.dmSans(14))
                        .foregroundColor(AppColors.textSecondary)
                    
                    // TEXT BOX
                    TextEditor(text: $viewModel.inputText)
                        .font(.dmSans(15))
                        .foregroundColor(AppColors.textPrimary)
                        .scrollContentBackground(.hidden) // TextEditor'ın kendi arka planını gizle
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                // Temaya genel olarak uyan yumuşak sarı/yeşil ton
                                .fill(AppColors.softYellow.opacity(0.35))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(
                                    LinearGradient(
                                        colors: [AppColors.softGreen, AppColors.softBlue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        )
                        .frame(minHeight: 150, maxHeight: 180)
                    
                    // Buttons
                    HStack(spacing: 12) {
                        PastelButton(title: "Analyze", background: AppColors.softBlue) {
                            Task { await viewModel.analyze(alsoSuggest: false) }
                        }
                        
                        PastelButton(title: "Suggestions", background: AppColors.softPeach) {
                            Task {
                                await viewModel.analyze(alsoSuggest: true)
                                navigateToReplies = true
                            }
                        }
                    }
                    
                    // Loading
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(AppColors.softBlue)
                    }
                    
                    // Results
                    if !viewModel.result.summary.isEmpty {
                        PastelCard(background: AppColors.softGreen.opacity(0.7)) {
                            Text("Summary")
                                .font(.dmSans(16, weight: .semibold))
                            Text(viewModel.result.summary)
                                .font(.dmSans(14))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        PastelCard(background: AppColors.softPink.opacity(0.7)) {
                            Text("Emotion & Intent")
                                .font(.dmSans(16, weight: .semibold))
                            Text(viewModel.result.emotionIntent)
                                .font(.dmSans(14))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        PastelCard(background: AppColors.softPeach.opacity(0.8)) {
                            Text("Red Flags")
                                .font(.dmSans(16, weight: .semibold))
                            Text(viewModel.result.redFlags)
                                .font(.dmSans(14))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        PastelCard(background: AppColors.softBlue.opacity(0.75)) {
                            Text("Recommendation")
                                .font(.dmSans(16, weight: .semibold))
                            Text(viewModel.result.recommendation)
                                .font(.dmSans(14))
                                .foregroundColor(AppColors.textPrimary)
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $navigateToReplies) {
            ReplySuggestionsView(
                suggestions: viewModel.suggestions,
                isPresented: $navigateToReplies
            )
        }
    }
}
