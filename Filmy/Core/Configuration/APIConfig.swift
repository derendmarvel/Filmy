//
//  APIConfig.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

enum APIConfigurationError: LocalizedError {
    case missingAccessToken

    var errorDescription: String? {
        switch self {
        case .missingAccessToken:
            return "The TMDB access token is missing. Please check the app configuration."
        }
    }
}

enum APIConfig {

    static let baseURL = URL(
        string: "https://api.themoviedb.org"
    )!

    static func accessToken() throws -> String {

        guard let token = Bundle.main.object(
            forInfoDictionaryKey: "TMDBAccessToken"
        ) as? String else {
            throw APIConfigurationError.missingAccessToken
        }

        let trimmedToken = token.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedToken.isEmpty else {
            throw APIConfigurationError.missingAccessToken
        }

        return trimmedToken
    }
}
