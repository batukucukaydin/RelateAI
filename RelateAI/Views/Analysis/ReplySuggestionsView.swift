//
//  ReplySuggestionsView.swift
//  RelateAI
//

import SwiftUI

struct ReplySuggestionsView: View {
    let suggestions: [ReplySuggestion]
    @Binding var isPresented: Bool
    @Environment(\.dismiss) private var dismiss
    
    private func background(for style: ReplyStyle) -> Color {
        switch style {
        case .safe:   return AppColors.softPeach
        case .flirty: return AppColors.softPink
        case .direct: return AppColors.softBlue
        }
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Reply Suggestions")
                        .font(.dmSans(22, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.bottom, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    ForEach(suggestions) { suggestion in
                        PastelCard(background: background(for: suggestion.style)) {
                            HStack {
                                Text(suggestion.style.title)
                                    .font(.dmSans(16, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)
                                Spacer()
                                Button {
                                    UIPasteboard.general.string = suggestion.text
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "doc.on.doc")
                                        Text("Copy")
                                    }
                                    .font(.dmSans(13, weight: .medium))
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(
                                        Capsule()
                                            .fill(Color.white)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                            
                            Text(suggestion.text.isEmpty ? "Sample reply text will appear here." : suggestion.text)
                                .font(.dmSans(14))
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.top, 8)
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.vertical, 20)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    // Hem binding'i kapat hem navigation stack'te bir adım geri git
                    isPresented = false
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            ToolbarItem(placement: .principal) {
                EmptyView()
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
