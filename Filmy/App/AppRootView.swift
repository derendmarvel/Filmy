//
//  AppRootView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 18/12/26.
//

import SwiftUI

@MainActor
struct AppRootView: View {

    @State private var showSplash = true

    private let mainContent: AnyView

    init(mainContent: AnyView? = nil) {

        self.mainContent = mainContent
            ?? GenresModuleBuilder.build()
    }

    var body: some View {

        ZStack {

            if showSplash {

                SplashScreenView()
                    .transition(.opacity)

            } else {

                mainContent
                    .transition(.opacity)
            }
        }
        .task {

            do {

                try await Task.sleep(
                    nanoseconds: 1_500_000_000
                )

            } catch {

                return
            }

            guard !Task.isCancelled else {
                return
            }

            withAnimation(.easeInOut(duration: 0.4)) {
                showSplash = false
            }
        }
    }
}

// MARK: - Preview

#Preview("Filmy App Launch") {

    AppRootView(
        mainContent: AnyView(
            makeGenresPreview(mode: .loaded)
        )
    )
    .preferredColorScheme(.dark)
}
