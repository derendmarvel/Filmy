//
//  ConfigurationErrorView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 18/12/26.
//


import SwiftUI

struct ConfigurationErrorView: View {

    let message: String

    var body: some View {

        ZStack {

            FilmyBackground()

            ContentUnavailableView {

                Label(
                    "Filmy Couldn't Start",
                    systemImage: "exclamationmark.triangle"
                )

            } description: {

                Text(message)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview("Configuration Error") {

    ConfigurationErrorView(
        message: "The TMDB access token is missing. Please check the app configuration."
    )
}

