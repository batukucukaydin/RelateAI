//
//  AIService.swift
//  RelateAI
//

import Foundation

protocol AIServiceProtocol {
    func sendChat(messages: [ChatMessage], tone: TonePreference) async throws -> String
    func analyzeConversation(text: String, tone: TonePreference) async throws -> AnalysisResult
    func suggestReplies(text: String, tone: TonePreference) async throws -> [ReplySuggestion]
}

final class AIService: AIServiceProtocol {
    // MARK: - Hugging Face Router Settings
    
    /// Hugging Face personal access token (only the "hf_..." string)
    let apiKey = ProcessInfo.processInfo.environment["HF_API_KEY"] ?? ""
    /// Model to use (Llama 3.2 1B Instruct)
    private let modelId = "meta-llama/Llama-3.2-1B-Instruct"
    
    /// HF Router chat completions endpoint (OpenAI compatible)
    /// POST https://router.huggingface.co/v1/chat/completions
    private let baseURL = URL(string: "https://router.huggingface.co/v1/chat/completions")!
    
    // MARK: - Low-level call
    
    /// Sends a chat completion request with system + user messages, returns plain text
    private func callChatCompletion(
        systemPrompt: String,
        userPrompt: String,
        maxTokens: Int = 384
    ) async throws -> String {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": modelId,
            "messages": [
                [
                    "role": "system",
                    "content": systemPrompt
                ],
                [
                    "role": "user",
                    "content": userPrompt
                ]
            ],
            "max_tokens": maxTokens,
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse {
            print("HF status code:", http.statusCode)
        }
        
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let choices = json["choices"] as? [[String: Any]],
           let first = choices.first,
           let message = first["message"] as? [String: Any],
           let content = message["content"] as? String {
            return content.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        return String(data: data, encoding: .utf8) ?? ""
    }
    
    // MARK: - Chat
    
    func sendChat(messages: [ChatMessage], tone: TonePreference) async throws -> String {
        guard !messages.isEmpty else {
            return "I’m not sure what to respond to yet. Try sending me a message first."
        }
        
        // Last user message
        guard let lastUserMessage = messages.last(where: { $0.sender == .user }) else {
            return "I’m here whenever you’d like to share something."
        }
        
        let lastText = lastUserMessage.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = lastText.lowercased()
        
        // 1) KAPANIŞ / TEŞEKKÜR MESAJLARINI LOKALDE YAKALA
        let closingKeywords = [
            "thanks", "thank you", "thx", "thanx",
            "ok", "okay", "oke",
            "good night", "goodnight",
            "bye", "see you", "see u",
            "that helps", "that helped", "appreciate it"
        ]
        
        if closingKeywords.contains(where: { lower.contains($0) }) {
            // Ton’a göre ufak fark bile yapabiliriz istersek
            switch tone {
            case .soft:
                return "You’re very welcome, I’m really glad it helped. I’m here anytime you want to talk more. 💛"
            case .balanced:
                return "You’re welcome, I’m glad it was helpful. If anything else comes up, feel free to check in again."
            case .direct:
                return "Glad it helped. If you need another perspective later, just drop me a message."
            }
        }
        
        // 2) NORMAL MESAJLAR İÇİN MODELİ ÇAĞIR
        
        let toneText: String
        switch tone {
        case .soft:
            toneText = "Use a warm, gentle and reassuring tone."
        case .balanced:
            toneText = "Use a balanced tone: empathetic but also clear and grounded."
        case .direct:
            toneText = "Use a clear, straightforward tone that is still respectful and kind."
        }
        
        // SYSTEM PROMPT – sohbet akışı + SERT uzunluk limiti
        let systemPrompt = """
        You are RelateAI, a warm, emotionally intelligent relationship assistant.

        GOAL:
        - Have a natural back-and-forth conversation with the user about their relationships and feelings.

        LANGUAGE:
        - Always reply in fluent, natural English.
        - Do NOT mix other languages.

        STYLE:
        - Sound like a thoughtful, emotionally aware friend.
        - Be supportive and non-judgmental.
        - Your reply MUST be short: 2–3 sentences and at MOST 60 words.
        - Do NOT repeat the user’s message. Do NOT re-explain the whole situation every time.
        - Use the conversation history for context, but only refer to it briefly when needed.

        CONVERSATION FLOW:
        - Treat this as an ongoing chat, not a new problem every time.
        - Reply directly to what the user just said.
        - You MAY end with ONE gentle, open-ended question that keeps the conversation going,
          but only if it feels natural.

        If you are about to exceed 60 words, cut your reply shorter.

        \(toneText)
        """
        
        // TÜM KONVERSASYON
        let conversation = messages.map { msg -> String in
            switch msg.sender {
            case .user:
                return "User: \(msg.text)"
            case .ai:
                return "RelateAI: \(msg.text)"
            }
        }.joined(separator: "\n")
        
        let userPrompt = """
        Here is the full conversation so far:

        \(conversation)

        The LAST thing the user said (this is what you are replying to now) is:

        "\(lastText)"

        Based on the entire conversation and especially this last message,
        write ONLY your NEXT reply:
        - Follow all style and length rules from the system instructions.
        - Do NOT summarise the whole conversation.
        - Do NOT add any labels like "User:" or "Assistant:".
        Just write the reply text.
        """
        
        return try await callChatCompletion(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            maxTokens: 160   // kısa cevaplar için daha küçük limit
        )
    }
    
    // MARK: - Conversation Analysis
    
    func analyzeConversation(text: String, tone: TonePreference) async throws -> AnalysisResult {
        let systemPrompt = """
        You are RelateAI, an assistant that analyzes relationship and social conversations.
        Always answer in English.
        You MUST structure your response with the following headings, in this exact order:

        SUMMARY:
        EMOTION & INTENT:
        RED FLAGS:
        RECOMMENDATION:
        """
        
        let userPrompt = """
        Analyze the following conversation between two people.

        CONVERSATION:
        \(text)

        Give your analysis using exactly these sections:

        SUMMARY:
        (short overview of the situation)

        EMOTION & INTENT:
        (emotions, needs and likely intentions of each person)

        RED FLAGS:
        (potential communication issues, toxic patterns, or warnings; if none, say "No obvious red flags.")

        RECOMMENDATION:
        (clear, practical advice for the user on how to move forward)
        """
        
        let raw = try await callChatCompletion(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            maxTokens: 512
        )
        
        func extract(section: String) -> String {
            guard let range = raw.range(of: section) else { return "" }
            let substring = raw[range.upperBound...]
            if let nextRange = substring.range(of: "\n\n") {
                return String(substring[..<nextRange.lowerBound])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                return String(substring)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        let summary        = extract(section: "SUMMARY:")
        let emotionIntent  = extract(section: "EMOTION & INTENT:")
        let redFlags       = extract(section: "RED FLAGS:")
        let recommendation = extract(section: "RECOMMENDATION:")
        
        return AnalysisResult(
            summary: summary,
            emotionIntent: emotionIntent,
            redFlags: redFlags,
            recommendation: recommendation
        )
    }
    
    // MARK: - Reply Suggestions
    
    func suggestReplies(text: String, tone: TonePreference) async throws -> [ReplySuggestion] {
        let systemPrompt = """
        You are RelateAI, an assistant that helps people craft messages in relationships and social situations.
        Always answer in English.
        You will generate three different reply drafts in this order:
        SAFE:
        FLIRTY:
        DIRECT:
        Each reply should be one short paragraph (1–3 sentences).
        """
        
        let userPrompt = """
        The user is trying to reply to this situation / last message:

        \(text)

        Please generate 3 different replies in this exact format:

        SAFE:
        (a cautious, emotionally safe, reassuring reply)

        FLIRTY:
        (a playful, light, charming and flirty reply that stays respectful)

        DIRECT:
        (a clear, assertive reply that sets boundaries without being rude)
        """
        
        let raw = try await callChatCompletion(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            maxTokens: 384
        )
        
        func part(_ key: String) -> String {
            guard let range = raw.range(of: key) else { return "" }
            let substring = raw[range.upperBound...]
            if let nextRange = substring.range(of: "\n\n") {
                return String(substring[..<nextRange.lowerBound])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                return String(substring)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        let safe   = part("SAFE:")
        let flirty = part("FLIRTY:")
        let direct = part("DIRECT:")
        
        return [
            ReplySuggestion(style: .safe,   text: safe),
            ReplySuggestion(style: .flirty, text: flirty),
            ReplySuggestion(style: .direct, text: direct)
        ]
    }
}
