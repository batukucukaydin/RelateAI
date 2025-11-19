//
//  SettingsView.swift
//  RelateAI
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // TITLE
                    Text("Settings")
                        .font(.dmSans(26, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 10)
                    
                    // MARK: - REPLY TONE
                    VStack(alignment: .leading, spacing: 12) {
                        Text("REPLY TONE")
                            .font(.dmSans(13, weight: .semibold))
                            .foregroundColor(AppColors.textSecondary)
                            .textCase(.uppercase)
                        
                        HStack(spacing: 12) {
                            toneChip(.soft, title: "Soft")
                            toneChip(.balanced, title: "Balanced")
                            toneChip(.direct, title: "Direct")
                        }
                    }
                    
                    // MARK: - THEME
                    VStack(alignment: .leading, spacing: 12) {
                        Text("THEME")
                            .font(.dmSans(13, weight: .semibold))
                            .foregroundColor(AppColors.textSecondary)
                            .textCase(.uppercase)
                        
                        HStack {
                            Spacer()
                            themeDot(.green, color: AppColors.softGreen)
                            Spacer()
                            themeDot(.blue, color: AppColors.softBlue)
                            Spacer()
                            themeDot(.pink, color: AppColors.softPink)
                            Spacer()
                            themeDot(.peach, color: AppColors.softPeach)
                            Spacer()
                            themeDot(.yellow, color: AppColors.softYellow)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                    // MARK: - GENERAL
                    VStack(alignment: .leading, spacing: 14) {
                        Text("GENERAL")
                            .font(.dmSans(13, weight: .semibold))
                            .foregroundColor(AppColors.textSecondary)
                            .textCase(.uppercase)
                        
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.softBlue.opacity(0.25))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "globe")
                                    .foregroundColor(AppColors.softBlue)
                            }
                            
                            Text("Language")
                                .font(.dmSans(15))
                                .foregroundColor(AppColors.textPrimary)
                            
                            Spacer()
                            
                            Text(viewModel.language)
                                .font(.dmSans(14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white.opacity(0.9))
                        )
                    }
                    
                    // MARK: - ABOUT CARD
                    VStack(alignment: .leading, spacing: 10) {
                        Text("About RelateAI")
                            .font(.dmSans(17, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("This app is a supportive tool designed to help you navigate social communication. It provides analysis and suggestions to foster understanding and connection.")
                            .font(.dmSans(14))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("Disclaimer: This app is not a psychologist.")
                            .font(.dmSans(13, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(AppColors.softGreen.opacity(0.65))
                    )
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 20)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            // Sol üstte sadece ok
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            // Ortadaki default title'ı gizlemek için
            ToolbarItem(placement: .principal) {
                EmptyView()
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
    
    // MARK: - Components
    
    private func toneChip(_ tone: TonePreference, title: String) -> some View {
        Button {
            viewModel.tone = tone
        } label: {
            Text(title)
                .font(.dmSans(14, weight: .medium))
                .foregroundColor(viewModel.tone == tone ? .white : AppColors.textPrimary)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(viewModel.tone == tone ? AppColors.softBlue : Color.white.opacity(0.9))
                )
        }
        .buttonStyle(.plain)
    }
    
    private func themeDot(_ option: ThemeOption, color: Color) -> some View {
        Button {
            viewModel.theme = option
        } label: {
            Circle()
                .fill(color)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: viewModel.theme == option ? 3 : 1)
                )
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.plain)
    }
}
