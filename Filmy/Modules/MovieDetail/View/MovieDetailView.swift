//
//  MovieDetailView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct MovieDetailView: View {

    @StateObject private var presenter: MovieDetailPresenter

    private let router: MovieDetailRouter

    init(
        presenter: MovieDetailPresenter,
        router: MovieDetailRouter
    ) {
        _presenter = StateObject(wrappedValue: presenter)
        self.router = router
    }

    var body: some View {
        ZStack{
            FilmyBackground()
        
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack {
                        backdropImage
                        Color.black.opacity(0.7)
                        movieInformation
                    }
                    
                    overviewSection
                    reviewsSection
                }
                .padding(.bottom)
            }
            .safeAreaInset(edge: .bottom) {
                if let trailer = presenter.trailer {
                    NavigationLink(
                        destination: router.makeTrailerView(for: trailer)
                    ) {
                        Label("Watch Trailer", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(6)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                    .background(.bar)
                }
            }
            .navigationTitle(presenter.movie.title)
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await presenter.load()
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Backdrop
    private var backdropImage: some View {
        AsyncImage(
            url: TMDBImageURL.backdrop(
                presenter.details?.backdropPath ??
                presenter.movie.backdropPath
            )
        ) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.2))
            }

        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
        .clipped()
        
    }

    // MARK: - Movie Information

    private var movieInformation: some View {
        HStack(alignment: .top, spacing: 16) {
            AsyncImage(
                url: TMDBImageURL.poster(
                    presenter.details?.posterPath ??
                    presenter.movie.posterPath
                )
            ) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()

                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    .indigo.opacity(0.3),
                                    .black.opacity(0.7)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay {
                            Image(systemName: "film")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.3))
                        }
                    
                }
            }
            .frame(width: 110, height: 165)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 10) {
                Text(
                    presenter.details?.title ??
                    presenter.movie.title
                )
                .font(.title2)
                .bold()

                Label(
                    String(
                        format: "%.1f / 10",
                        presenter.details?.voteAverage ??
                        presenter.movie.voteAverage ?? 0
                    ),
                    systemImage: "star.fill"
                )
                .foregroundStyle(.orange)

                if let date = presenter.details?.releaseDate
                    ?? presenter.movie.releaseDate {

                    Label(
                        date,
                        systemImage: "calendar"
                    )
                    .font(.subheadline)
                }

                if let runtime = presenter.details?.runtime {

                    Label(
                        "\(runtime) minutes",
                        systemImage: "clock"
                    )
                    .font(.subheadline)
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Overview
    private var overviewSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Overview")
                .font(.title3)
                .bold()

            Text(
                presenter.details?.overview ??
                presenter.movie.overview ??
                "No overview available."
            )
            .foregroundStyle(.secondary)

            if let tagline = presenter.details?.tagline,
               !tagline.isEmpty {

                Text("\"\(tagline)\"")
                    .italic()
                    .foregroundStyle(.secondary)
            }

            if let error = presenter.errorMessage {

                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)

                Button("Retry Loading Details") {
                    Task {
                        await presenter.load()
                    }
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Reviews
    private var reviewsSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            // Section heading
            HStack {

                Text("User Reviews")
                    .font(.title3)
                    .bold()

                Spacer()

                if !presenter.reviews.isEmpty {
                    Text("\(presenter.reviews.count) reviews")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Loading state
            if presenter.reviews.isEmpty &&
                presenter.isLoadingReviews {

                ProgressView("Loading reviews...")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)

            // Empty state
            } else if presenter.reviews.isEmpty {

                if let error = presenter.reviewsErrorMessage {

                    VStack(spacing: 10) {

                        Text(error)
                            .foregroundStyle(.secondary)

                        Button("Retry") {
                            Task {
                                await presenter.retryReviews()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                } else {

                    Text("No reviews available.")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 20)
                }

            // Horizontal review carousel
            } else {

                reviewCarousel
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Review Carousel
    private var reviewCards: some View {
        LazyHStack(alignment: .top, spacing: 14) {
            ForEach(presenter.reviews) { review in

                ReviewRowView(review: review)
                    .task {
                        await presenter.loadMoreReviewsIfNeeded(
                            currentReview: review
                        )
                    }
            }

            if presenter.isLoadingReviews {
                ProgressView("Loading more...")
                    .frame(width: 300, height: 240)
                    .background(.regularMaterial)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )
            }

            if let error = presenter.reviewsErrorMessage {

                VStack(spacing: 12) {

                    Image(systemName: "exclamationmark.circle")
                        .font(.largeTitle)

                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)

                    Button("Try Again") {
                        Task {
                            await presenter.retryReviews()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(width: 300, height: 240)
                .background(.regularMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Horizontal Scroll
    @ViewBuilder
    private var reviewCarousel: some View {

        if #available(iOS 17.0, *) {

            ScrollView(.horizontal, showsIndicators: false) {

                reviewCards
                    .scrollTargetLayout()
                    .padding(.horizontal, 1)
            }
            .scrollTargetBehavior(.viewAligned)

        } else {

            ScrollView(.horizontal, showsIndicators: false) {

                reviewCards
                    .padding(.horizontal, 1)
            }
        }
    }
}

private struct MockMovieDetailInteractor: MovieDetailInteracting {

    func fetchDetails(
        movieID: Int
    ) async throws -> MovieDetails {

        MovieDetails(
            id: movieID,
            title: "Interstellar",
            overview: """
            A team of explorers travels beyond this galaxy
            to discover whether mankind has a future among
            the stars.
            """,
            posterPath: nil,
            backdropPath: nil,
            releaseDate: "2014-11-07",
            runtime: 169,
            voteAverage: 8.7,
            tagline: "Mankind was born on Earth. It was never meant to die here.",
            genres: [
                Genre(id: 878, name: "Science Fiction"),
                Genre(id: 18, name: "Drama"),
                Genre(id: 12, name: "Adventure")
            ]
        )
    }

    func fetchReviews(
        movieID: Int,
        page: Int
    ) async throws -> MovieReviewsResponse {

        MovieReviewsResponse(
            page: 1,
            results: [
                MovieReview(
                    id: "review-1",
                    author: "Christopher",
                    content: "One of the greatest cinematic experiences I've ever had. The visuals and soundtrack are breathtaking.",
                    createdAt: "2026-12-17",
                    authorDetails: ReviewAuthorDetails(
                        name: "Christopher",
                        username: "moviefan",
                        rating: 10.0,
                        avatarPath: nil
                    )
                ),
                MovieReview(
                    id: "review-2",
                    author: "Alex",
                    content: "A beautiful exploration of space, time, and human relationships.",
                    createdAt: "2026-12-16",
                    authorDetails: ReviewAuthorDetails(
                        name: "Alex",
                        username: "alex123",
                        rating: 8.5,
                        avatarPath: nil
                    )
                )
            ],
            totalPages: 1,
            totalResults: 2
        )
    }

    func fetchVideos(
        movieID: Int
    ) async throws -> MovieVideosResponse {

        MovieVideosResponse(
            results: [
                MovieVideo(
                    id: "video-1",
                    key: "zSWdZVtXT7E",
                    name: "Interstellar Official Trailer",
                    site: "YouTube",
                    type: "Trailer",
                    official: true
                )
            ]
        )
    }
}

#Preview("Movie Details") {

    NavigationStack {

        MovieDetailView(
            presenter: MovieDetailPresenter(
                movie: Movie(
                    id: 157336,
                    title: "Interstellar",
                    overview: "A team of explorers travels beyond this galaxy.",
                    posterPath: nil,
                    backdropPath: nil,
                    releaseDate: "2014-11-07",
                    voteAverage: 8.7
                ),
                interactor: MockMovieDetailInteractor()
            ),
            router: MovieDetailRouter()
        )
    }
    
}
