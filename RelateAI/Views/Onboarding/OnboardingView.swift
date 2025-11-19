//
//  OnboardingView.swift
//  RelateAI
//

import SwiftUI

struct OnboardingView: View {
    @State private var goToMain = false
    @State private var iconBounce = false
    @State private var buttonPulse = false
    
    var body: some View {
        ZStack {
            // Ana pastel arka plan
            AppBackground()
            
            // Ek hareketli layer’lar
            AnimatedPastelGlow()
            FloatingPastelBubbles()
            
            VStack(spacing: 24) {
                // MainTabView'e geçiş için gizli NavigationLink
                NavigationLink(
                    destination: MainTabView(),
                    isActive: $goToMain
                ) {
                    EmptyView()
                }
                .hidden()
                
                Spacer()
                
                // App icon – hafif bounce animasyonu
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [AppColors.softBlue, AppColors.softPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                    .shadow(color: AppColors.softPink.opacity(0.4),
                            radius: 20, x: 0, y: 10)
                    .scaleEffect(iconBounce ? 1.0 : 0.9)
                    .opacity(iconBounce ? 1.0 : 0.0)
                    .onAppear {
                        withAnimation(.spring(response: 0.7,
                                              dampingFraction: 0.7,
                                              blendDuration: 0.3)) {
                            iconBounce = true
                        }
                    }
                
                // Title
                Text("RelateAI")
                    .font(.dmSans(32, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                
                // Subtitle
                Text("Let’s understand your messages and relationships together")
                    .font(.dmSans(16))
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                // Get Started button – hafif pulse
                PastelButton(title: "Get Started", background: AppColors.softBlue) {
                    goToMain = true
                }
                .scaleEffect(buttonPulse ? 1.02 : 1.0)
                .onAppear {
                    withAnimation(
                        .easeInOut(duration: 1.6)
                            .repeatForever(autoreverses: true)
                    ) {
                        buttonPulse = true
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Pastel temaya uygun, yumuşak ama belirgin hareketli glow
private struct AnimatedPastelGlow: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppColors.softBlue, AppColors.softPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 280, height: 280)
                .blur(radius: 75)
                .opacity(0.70)
                .offset(x: animate ? -110 : 40,
                        y: animate ? -190 : -40)
            
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppColors.softGreen, AppColors.softPeach],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .frame(width: 300, height: 300)
                .blur(radius: 85)
                .opacity(0.55)
                .offset(x: animate ? 110 : -30,
                        y: animate ? 210 : 80)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 9)
                    .repeatForever(autoreverses: true)
            ) {
                animate.toggle()
            }
        }
    }
}

/// Daha zengin, daha doğal, daha fazla pastel bubble animasyonu
private struct FloatingPastelBubbles: View {
    @State private var float = false
    
    var body: some View {
        ZStack {
            // Büyük, çok blur’lu arka plan baloncukları
            bubble(color: AppColors.softBlue, size: 80, blur: 40,
                   x: -140, y1: 200, y2: 260, opacity: 0.22)
            
            bubble(color: AppColors.softPink, size: 95, blur: 45,
                   x: 140, y1: 160, y2: 230, opacity: 0.22)
            
            bubble(color: AppColors.softGreen, size: 70, blur: 35,
                   x: 100, y1: -60, y2: -10, opacity: 0.20)
            
            bubble(color: AppColors.softPeach, size: 85, blur: 40,
                   x: -100, y1: -90, y2: -20, opacity: 0.20)
            
            // Orta boy hareketli baloncuklar
            bubble(color: AppColors.softPink, size: 42, blur: 10,
                   x: -120, y1: 90, y2: 150, opacity: 0.45)
            
            bubble(color: AppColors.softBlue, size: 38, blur: 10,
                   x: 120, y1: 40, y2: 110, opacity: 0.45)
            
            bubble(color: AppColors.softGreen, size: 34, blur: 10,
                   x: 60, y1: -140, y2: -100, opacity: 0.45)
            
            // Küçük hafif parlayan baloncuklar — ambience efekti
            bubble(color: AppColors.softYellow, size: 22, blur: 6,
                   x: -80, y1: -30, y2: 10, opacity: 0.4)
            
            bubble(color: AppColors.softPeach, size: 24, blur: 6,
                   x: 90, y1: 140, y2: 170, opacity: 0.4)
            
            bubble(color: AppColors.softPink, size: 18, blur: 4,
                   x: -40, y1: 40, y2: 70, opacity: 0.35)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 7)
                    .repeatForever(autoreverses: true)
            ) {
                float.toggle()
            }
        }
    }
    
    /// Tek tek bubble oluşturan helper
    @ViewBuilder
    private func bubble(color: Color,
                        size: CGFloat,
                        blur: CGFloat,
                        x: CGFloat,
                        y1: CGFloat,
                        y2: CGFloat,
                        opacity: Double) -> some View {
        
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .blur(radius: blur)
            .opacity(opacity)
            .offset(x: x, y: float ? y1 : y2)
    }
}
