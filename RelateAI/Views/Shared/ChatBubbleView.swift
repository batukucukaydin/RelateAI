//
//  ChatBubbleView.swift
//  RelateAI
//

import SwiftUI

struct ChatBubbleView: View {
    let message: ChatMessage
    
    private var isUser: Bool {
        message.sender == .user
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser {
                Spacer(minLength: 40)
                
                Text(message.text)
                    .font(.dmSans(15))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.softBlue, AppColors.softGreen],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            } else {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.softBlue, AppColors.softPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 24, height: 24)
                
                Text(message.text)
                    .font(.dmSans(15))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(AppColors.softPink)
                    )
                
                Spacer(minLength: 40)
            }
        }
        .padding(.horizontal, 16)
    }
}
