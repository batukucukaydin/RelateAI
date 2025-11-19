//
//  ChatView.swift
//  RelateAI
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var settingsVM: SettingsViewModel
    @StateObject private var viewModel: ChatViewModel
    
    @State private var showSettings = false
    
    init() {
        let settings = SettingsViewModel()
        _viewModel = StateObject(wrappedValue: ChatViewModel(settings: settings))
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                
                NavigationLink(
                    destination: SettingsView()
                        .environmentObject(settingsVM),
                    isActive: $showSettings
                ) {
                    EmptyView()
                }
                .hidden()
                
                // HEADER
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("RelateAI")
                            .font(.dmSans(24, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("Your supportive AI relationship companion")
                            .font(.dmSans(14))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppColors.textSecondary)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.4))
                            )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // MESSAGES
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                ChatBubbleView(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isLoading {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [AppColors.softBlue, AppColors.softPink],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 24, height: 24)
                                    
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(AppColors.softPink)
                                        .frame(width: 60, height: 24)
                                        .overlay(
                                            HStack(spacing: 4) {
                                                Circle().fill(Color.white.opacity(0.8)).frame(width: 6, height: 6)
                                                Circle().fill(Color.white.opacity(0.7)).frame(width: 6, height: 6)
                                                Circle().fill(Color.white.opacity(0.6)).frame(width: 6, height: 6)
                                            }
                                        )
                                    
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical, 16)
                    }
                    .onAppear {
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: viewModel.isLoading) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                }
                
                // INPUT BAR
                HStack(spacing: 12) {
                    TextField("Type your message here...", text: $viewModel.currentText, axis: .vertical)
                        .lineLimit(1...4)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white.opacity(0.6))
                        )
                        .foregroundColor(AppColors.textPrimary)
                        .font(.dmSans(15))
                    
                    Button {
                        viewModel.send()
                    } label: {
                        Circle()
                            .fill(AppColors.softBlue)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "arrow.up")
                                    .foregroundColor(.white)
                            )
                    }
                    .disabled(viewModel.currentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.clear)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Auto Scroll Helper
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let lastId = viewModel.messages.last?.id else { return }
        
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: 0.25)) {
                proxy.scrollTo(lastId, anchor: .bottom)
            }
        }
    }
}
