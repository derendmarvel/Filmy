//
//  Splash Screen View.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 18/12/26.
//

import SwiftUI

struct SplashScreenView: View {

    @State private var isVisible = false

    var body: some View {

        ZStack {

            // Filmy Background
            FilmyBackground()

            VStack(spacing: 14) {

                // Filmy Logo
                Image("AppLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190)
                    .opacity(isVisible ? 1 : 0)
                    .scaleEffect(isVisible ? 1 : 0.85)

                // Tagline
                Text("Your next favorite movie awaits.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                    .opacity(isVisible ? 1 : 0)
            }
        }
        .onAppear {

            withAnimation(
                .easeOut(duration: 0.9)
            ) {

                isVisible = true
            }
        }
    }
}

// MARK: - Preview

#Preview("Filmy Splash Screen") {

    SplashScreenView()
        .preferredColorScheme(.dark)
}
