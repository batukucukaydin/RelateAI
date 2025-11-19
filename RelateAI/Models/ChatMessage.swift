//
//  ChatMessage.swift
//  RelateAI
//
import Foundation

enum MessageSender {
    case user
    case ai
}

struct ChatMessage: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let date: Date
    let sender: MessageSender
}
