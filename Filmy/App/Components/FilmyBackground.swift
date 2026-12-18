//
//  FilmyBackground.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct FilmyBackground: View {

    private let navy = Color(
        red: 0.025,
        green: 0.04,
        blue: 0.11
    )

    private let blue = Color(
        red: 0.08,
        green: 0.16,
        blue: 0.38
    )

    private let purple = Color(
        red: 0.28,
        green: 0.10,
        blue: 0.32
    )

    private let red = Color(
        red: 0.38,
        green: 0.07,
        blue: 0.18
    )

    var body: some View {

        ZStack {

            // Base background
            navy

            // Main gradient
            LinearGradient(
                colors: [
                    blue.opacity(0.55),
                    navy,
                    purple.opacity(0.45),
                    red.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Blue glow
            RadialGradient(
                colors: [
                    blue.opacity(0.45),
                    .clear
                ],
                center: .topLeading,
                startRadius: 10,
                endRadius: 450
            )

            // Purple glow
            RadialGradient(
                colors: [
                    purple.opacity(0.4),
                    .clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 400
            )

            // Red glow
            RadialGradient(
                colors: [
                    red.opacity(0.4),
                    .clear
                ],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 450
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

#Preview("Filmy Background") {

    FilmyBackground()

}
