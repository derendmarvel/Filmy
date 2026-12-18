//
//  APIError.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

enum APIError: LocalizedError {

    case invalidURL
    case invalidResponse

    case httpError(statusCode: Int)

    case networkUnavailable
    case requestTimedOut

    case decodingFailed

    var errorDescription: String? {

        switch self {

        case .invalidURL:
            return "Invalid API URL."

        case .invalidResponse:
            return "The server returned an invalid response."

        case .httpError(let statusCode):

            switch statusCode {

            case 401:
                return "Authentication failed. Please check your TMDB access token."

            case 403:
                return "Access to this content was denied."

            case 404:
                return "The requested content could not be found."

            case 429:
                return "Too many requests. Please try again later."

            case 500...599:
                return "TMDB is currently unavailable. Please try again later."

            default:
                return "Something went wrong. Server error: \(statusCode)."
            }

        case .networkUnavailable:
            return "Unable to connect. Please check your internet connection."

        case .requestTimedOut:
            return "The request timed out. Please try again."

        case .decodingFailed:
            return "Unable to process the server response."
        }
    }
}
