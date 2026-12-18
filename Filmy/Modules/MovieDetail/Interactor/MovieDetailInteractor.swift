//
//  MovieDetailInteractor.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

protocol MovieDetailInteracting {

    func fetchDetails(
        movieID: Int
    ) async throws -> MovieDetails

    func fetchReviews(
        movieID: Int,
        page: Int
    ) async throws -> MovieReviewsResponse

    func fetchVideos(
        movieID: Int
    ) async throws -> MovieVideosResponse
}

final class MovieDetailInteractor: MovieDetailInteracting {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchDetails(
        movieID: Int
    ) async throws -> MovieDetails {

        try await apiClient.request(
            .movieDetails(movieID: movieID)
        )
    }

    func fetchReviews(
        movieID: Int,
        page: Int
    ) async throws -> MovieReviewsResponse {

        try await apiClient.request(
            .movieReviews(
                movieID: movieID,
                page: page
            )
        )
    }

    func fetchVideos(
        movieID: Int
    ) async throws -> MovieVideosResponse {

        try await apiClient.request(
            .movieVideos(movieID: movieID)
        )
    }
    
}
