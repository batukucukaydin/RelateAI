//
//  AnalysisViewModel.swift
//  RelateAI
//



import Foundation

@MainActor
final class AnalysisViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var result: AnalysisResult = .empty
    @Published var isLoading = false
    @Published var suggestions: [ReplySuggestion] = []
    
    private let service: AIServiceProtocol
    private let settings: SettingsViewModel
    
    init(service: AIServiceProtocol = AIService(),
         settings: SettingsViewModel) {
        self.service = service
        self.settings = settings
    }
    
    func analyze(alsoSuggest: Bool) async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        isLoading = true
        do {
            let analysis = try await service.analyzeConversation(text: text, tone: settings.tone)
            self.result = analysis
            
            if alsoSuggest {
                let replySuggestions = try await service.suggestReplies(text: text, tone: settings.tone)
                self.suggestions = replySuggestions
            }
        } catch {
            self.result = AnalysisResult(
                summary: "Bir hata oluştu.",
                emotionIntent: "",
                redFlags: "",
                recommendation: ""
            )
        }
        isLoading = false
    }
}
