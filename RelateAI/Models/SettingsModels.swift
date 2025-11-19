//
//  SettingsModels.swift
//  RelateAI
//
import Foundation

enum TonePreference: String, CaseIterable, Identifiable {
    case soft
    case balanced
    case direct
    
    var id: String { rawValue }
}

enum ThemeOption: String, CaseIterable, Identifiable {
    case green
    case blue
    case pink
    case peach
    case yellow
    
    var id: String { rawValue }
}
