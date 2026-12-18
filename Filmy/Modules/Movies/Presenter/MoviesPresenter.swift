//
//  MoviesPresenter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation
import Combine

@MainActor
final class MoviesPresenter: ObservableObject {

    let genre: Genre

    @Published private(set) var movies: [Movie] = []
    @Published private(set) var isLoading = false
    @Published private(set) var hasLoaded = false
    @Published private(set) var isLoadingMore = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var paginationError: String?

    private let interactor: MoviesInteracting

    private var currentPage = 0
    private var hasMorePages = true

    init(
        genre: Genre,
        interactor: MoviesInteracting
    ) {
        self.genre = genre
        self.interactor = interactor
    }

    // MARK: - Initial Loading

    func loadMovies() async {

        guard !isLoading, movies.isEmpty else {
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            let response = try await interactor.fetchMovies(
                genreID: genre.id,
                page: 1
            )

            movies = response.results
            currentPage = response.page
            hasMorePages = response.page < response.totalPages

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Pagination

    func loadNextPageIfNeeded(
        currentItem movie: Movie
    ) async {

        guard
            movie.id == movies.last?.id,
            !isLoading,
            !isLoadingMore,
            hasMorePages
        else {
            return
        }

        await fetchNextPage()
    }

    private func fetchNextPage() async {

        guard hasMorePages, !isLoadingMore else {
            return
        }

        isLoadingMore = true
        paginationError = nil

        defer {
            isLoadingMore = false
        }

        do {
            let nextPage = currentPage + 1

            let response = try await interactor.fetchMovies(
                genreID: genre.id,
                page: nextPage
            )

            let existingIDs = Set(movies.map(\.id))

            movies.append(
                contentsOf: response.results.filter {
                    !existingIDs.contains($0.id)
                }
            )

            currentPage = response.page
            hasMorePages = response.page < response.totalPages

        } catch {
            paginationError = error.localizedDescription
        }
    }

    func retryPagination() async {
        await fetchNextPage()
    }
}
