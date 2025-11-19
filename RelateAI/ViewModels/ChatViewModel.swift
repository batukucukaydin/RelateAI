//
//  ChatViewModel.swift
//  RelateAI
//

import Foundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var currentText: String = ""
    @Published var isLoading = false
    
    private let service: AIServiceProtocol
    private let settings: SettingsViewModel
    
    /// Intro mesajının tam hali (typing animasyonla yazdıracağız)
    private let introText =
    "Hello! I'm here to listen and help you navigate your relationships. What's on your mind today?"
    
    init(service: AIServiceProtocol = AIService(),
         settings: SettingsViewModel) {
        self.service = service
        self.settings = settings
        
        // Ekran açılınca typing animasyonu ile ilk mesajı göster
        Task {
            await playIntroTypingAnimation()
        }
    }
    
    // MARK: - Public API
    
    func send() {
        let text = currentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        let userMsg = ChatMessage(text: text, date: Date(), sender: .user)
        messages.append(userMsg)
        currentText = ""
        
        Task {
            await generateReply()
        }
    }
    
    // MARK: - Private helpers
    
    /// İlk AI mesajı için typing animasyonu
    private func playIntroTypingAnimation() async {
        // Ufak bir başlangıç gecikmesi (daha doğal hissettirmek için)
        try? await Task.sleep(nanoseconds: 300_000_000) // 0.3s
        
        let baseDate = Date()
        var current = ""
        
        for character in introText {
            current.append(character)
            
            let msg = ChatMessage(
                text: current,
                date: baseDate,
                sender: .ai
            )
            
            if messages.isEmpty {
                messages.append(msg)
            } else {
                // İlk balonu güncelle
                messages[0] = msg
            }
            
            // Yazma hızı: ne kadar düşük, o kadar hızlı
            try? await Task.sleep(nanoseconds: 35_000_000) // ~0.035s
        }
    }
    
    private func generateReply() async {
        isLoading = true
        do {
            let replyText = try await service.sendChat(messages: messages, tone: settings.tone)
            let reply = ChatMessage(text: replyText, date: Date(), sender: .ai)
            messages.append(reply)
        } catch {
            let err = ChatMessage(
                text: "Oops, something went wrong. Please try again later.",
                date: Date(),
                sender: .ai
            )
            messages.append(err)
        }
        isLoading = false
    }
}
