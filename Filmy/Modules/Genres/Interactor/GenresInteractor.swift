//
//  GenresInteractor.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

protocol GenresInteracting {

    func fetchGenres() async throws -> [Genre]

    func fetchArtwork(
        for genreID: Int,
        page: Int
    ) async throws -> GenreArtworkResponse
}

final class GenresInteractor: GenresInteracting {
    
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func fetchGenres() async throws -> [Genre] {
        
        let response: GenresResponse = try await apiClient.request(.movieGenres)
        
        return response.genres
    }
    
    func fetchArtwork(
        for genreID: Int,
        page: Int
    ) async throws -> GenreArtworkResponse {

        try await apiClient.request(
            .discoverMovies(
                genreID: genreID,
                page: page
            )
        )
    }
}
