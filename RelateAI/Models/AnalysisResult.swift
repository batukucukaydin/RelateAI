//
//  AnalysisResult.swift
//  RelateAI
//



import Foundation

struct AnalysisResult {
    var summary: String
    var emotionIntent: String
    var redFlags: String
    var recommendation: String
    
    static let empty = AnalysisResult(
        summary: "",
        emotionIntent: "",
        redFlags: "",
        recommendation: ""
    )
}
