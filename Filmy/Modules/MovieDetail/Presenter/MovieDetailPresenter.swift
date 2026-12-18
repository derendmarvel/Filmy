//
//  MovieDetailPresenter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation
import Combine

@MainActor
final class MovieDetailPresenter: ObservableObject {

    let movie: Movie

    @Published private(set) var details: MovieDetails?
    @Published private(set) var trailer: MovieVideo?

    @Published private(set) var reviews: [MovieReview] = []

    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    @Published private(set) var isLoadingReviews = false
    @Published private(set) var reviewsErrorMessage: String?

    @Published private(set) var hasMoreReviews = true

    private let interactor: MovieDetailInteracting

    private var currentReviewPage = 0

    init(
        movie: Movie,
        interactor: MovieDetailInteracting
    ) {
        self.movie = movie
        self.interactor = interactor
    }

    // MARK: - Load Movie

    func load() async {

        guard details == nil, !isLoading else {
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            details = try await interactor.fetchDetails(
                movieID: movie.id
            )

        } catch {

            errorMessage = error.localizedDescription
            return
        }

        await loadTrailer()
        await loadReviews(page: 1)
    }

    // MARK: - Load Trailer

    private func loadTrailer() async {

        do {

            let response = try await interactor.fetchVideos(
                movieID: movie.id
            )

            trailer = response.results.first {

                $0.site.lowercased() == "youtube" &&
                $0.type.lowercased() == "trailer"
            }

        } catch {

            trailer = nil
        }
    }

    // MARK: - Reviews

    func loadReviews(page: Int) async {

        guard !isLoadingReviews else {
            return
        }

        isLoadingReviews = true
        reviewsErrorMessage = nil

        defer {
            isLoadingReviews = false
        }

        do {

            let response = try await interactor.fetchReviews(
                movieID: movie.id,
                page: page
            )

            if page == 1 {

                reviews = response.results

            } else {

                let existingIDs = Set(reviews.map(\.id))

                reviews.append(
                    contentsOf: response.results.filter {
                        !existingIDs.contains($0.id)
                    }
                )
            }

            currentReviewPage = response.page

            hasMoreReviews =
                response.page < response.totalPages

        } catch {

            reviewsErrorMessage = error.localizedDescription
        }
    }

    func loadMoreReviewsIfNeeded(
        currentReview review: MovieReview
    ) async {

        guard
            review.id == reviews.last?.id,
            !isLoadingReviews,
            hasMoreReviews
        else {
            return
        }

        await loadReviews(page: currentReviewPage + 1)
    }

    func retryReviews() async {

        await loadReviews(page: max(currentReviewPage + 1, 1))
    }
}
