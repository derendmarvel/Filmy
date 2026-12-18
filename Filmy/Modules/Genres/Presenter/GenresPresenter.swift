//
//  GenresPresenter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//


import Foundation
import Combine

@MainActor
final class GenresPresenter: ObservableObject {

    // MARK: - Screen State

    @Published private(set) var state: ScreenState<[Genre]> = .idle

    // MARK: - Artwork

    @Published private(set) var artworkPaths: [Int: GenreArtwork] = [:]

    private var requestedArtworkIDs: Set<Int> = []
    private var usedArtworkPaths: Set<String> = []

    // MARK: - Dependencies

    private let interactor: GenresInteracting

    private var isLoadingGenres = false

    init(interactor: GenresInteracting) {
        self.interactor = interactor
    }

    // MARK: - Fetch Genres

    func loadGenres() async {

        guard !isLoadingGenres else {
            return
        }

        isLoadingGenres = true
        state = .loading

        defer {
            isLoadingGenres = false
        }

        do {

            let fetchedGenres = try await interactor.fetchGenres()

            // Reset artwork when refreshing the genres.
            artworkPaths = [:]
            requestedArtworkIDs = []
            usedArtworkPaths = []

            if fetchedGenres.isEmpty {
                state = .empty
            } else {
                state = .loaded(fetchedGenres)
            }

        } catch is CancellationError {

            state = .idle

        } catch {

            state = .error(error.localizedDescription)
        }
    }

    // MARK: - Fetch Genre Artwork

    func loadArtwork(for genre: Genre) async {

        guard !requestedArtworkIDs.contains(genre.id) else {
            return
        }

        requestedArtworkIDs.insert(genre.id)

        do {

            let firstResponse = try await interactor.fetchArtwork(
                for: genre.id,
                page: 1
            )

            if assignUniqueArtwork(
                from: firstResponse.results,
                to: genre
            ) {
                return
            }

            // Search up to three pages for unique artwork.
            let lastPage = min(firstResponse.totalPages, 3)

            if lastPage >= 2 {

                for page in 2...lastPage {

                    try Task.checkCancellation()

                    let response = try await interactor.fetchArtwork(
                        for: genre.id,
                        page: page
                    )

                    if assignUniqueArtwork(
                        from: response.results,
                        to: genre
                    ) {
                        return
                    }
                }
            }

            // No unique artwork found.
            // GenreCardView will display its placeholder.

        } catch is CancellationError {

            requestedArtworkIDs.remove(genre.id)

        } catch {

            // Artwork is optional.
            // Keep the genre screen working and show the placeholder.
            requestedArtworkIDs.remove(genre.id)
        }
    }

    // MARK: - Assign Unique Artwork

    private func assignUniqueArtwork(
        from candidates: [GenreArtwork],
        to genre: Genre
    ) -> Bool {

        for artwork in candidates {

            guard let imagePath = artwork.imagePath else {
                continue
            }

            guard !usedArtworkPaths.contains(imagePath) else {
                continue
            }

            usedArtworkPaths.insert(imagePath)
            artworkPaths[genre.id] = artwork

            return true
        }

        return false
    }
}
