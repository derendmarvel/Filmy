//
//  MoviesInteractor.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

protocol MoviesInteracting {
    
    func fetchMovies(
        genreID: Int,
        page: Int
    ) async throws -> MoviesResponse
    
}

final class MoviesInteractor: MoviesInteracting {
    
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func fetchMovies(
        genreID: Int,
        page: Int
    ) async throws -> MoviesResponse {
        
        try await apiClient.request(
            .discoverMovies(
                genreID: genreID,
                page: page
            )
        )
        
    }
}
