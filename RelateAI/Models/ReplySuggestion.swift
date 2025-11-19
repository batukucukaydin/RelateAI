//
//  ReplySuggestion.swift
//  RelateAI
//
import Foundation

enum ReplyStyle: String, CaseIterable, Identifiable {
    case safe
    case flirty
    case direct
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .safe: return "Safe Reply"
        case .flirty: return "Flirty Reply"
        case .direct: return "Direct/Assertive Reply"
        }
    }
}

struct ReplySuggestion: Identifiable {
    let id = UUID()
    let style: ReplyStyle
    let text: String
}
