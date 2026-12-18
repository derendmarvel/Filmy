//
//  MoviesView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct MoviesView: View {

    @StateObject private var presenter: MoviesPresenter

    private let router: MoviesRouter

    private let columns = [
        GridItem(.flexible(), spacing: 16, alignment: .top),
        GridItem(.flexible(), spacing: 16, alignment: .top)
    ]

    init(
        presenter: MoviesPresenter,
        router: MoviesRouter
    ) {
        _presenter = StateObject(wrappedValue: presenter)
        self.router = router
    }

    var body: some View {

        ZStack {

            // Filmy Background
            FilmyBackground()

            Group {

                // Initial Loading
                if !presenter.hasLoaded &&
                    presenter.movies.isEmpty {

                    ProgressView("Loading movies...")

                // Initial Error
                } else if presenter.movies.isEmpty,
                          let error = presenter.errorMessage {

                    VStack(spacing: 12) {

                        Text(error)
                            .foregroundStyle(.white)

                        Button("Try Again") {
                            Task {
                                await presenter.loadMovies()
                            }
                        }
                    }

                // Empty State
                } else if presenter.movies.isEmpty {

                    Text("No movies found.")
                        .foregroundStyle(.white.opacity(0.7))

                // Movie Content
                } else {

                    movieGrid
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(presenter.genre.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
        .task {
            await presenter.loadMovies()
        }
    }

    // MARK: - Movie Content

    private var movieGrid: some View {

        let featuredMovies = Array(
            presenter.movies.prefix(3)
        )

        let remainingMovies = Array(
            presenter.movies.dropFirst(3)
        )

        return ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Featured Movies

                VStack(alignment: .leading, spacing: 4) {

                    Text("Featured Movies")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("Popular picks in \(presenter.genre.name)")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal)

                FeaturedMoviesCarousel(
                    movies: featuredMovies
                ) { movie in

                    router.makeMovieDetailView(for: movie)
                }

                // MARK: - More Movies

                if !remainingMovies.isEmpty {

                    VStack(alignment: .leading, spacing: 16) {

                        Text("More to Explore")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        LazyVGrid(
                            columns: columns,
                            spacing: 16
                        ) {

                            ForEach(remainingMovies) { movie in

                                NavigationLink(
                                    destination: router.makeMovieDetailView(
                                        for: movie
                                    )
                                ) {

                                    MovieCardView(movie: movie)
                                }
                                .buttonStyle(.plain)
                                .task {

                                    await presenter.loadNextPageIfNeeded(
                                        currentItem: movie
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // MARK: - Pagination for very small result sets

                if remainingMovies.isEmpty,
                   let lastMovie = presenter.movies.last {

                    Color.clear
                        .frame(height: 1)
                        .task {
                            await presenter.loadNextPageIfNeeded(
                                currentItem: lastMovie
                            )
                        }
                }

                // MARK: - Loading More

                if presenter.isLoadingMore {

                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                }

                // MARK: - Pagination Error

                if let error = presenter.paginationError {

                    VStack(spacing: 8) {

                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))

                        Button("Retry") {
                            Task {
                                await presenter.retryPagination()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
            }
            .padding(.vertical, 20)
        }
        .background(.clear)
    }
}

// MARK: - Preview Mock
private struct MockMoviesInteractor: MoviesInteracting {

    func fetchMovies(
        genreID: Int,
        page: Int
    ) async throws -> MoviesResponse {

        let movies = [

            Movie(
                id: 1,
                title: "Interstellar",
                overview: "A journey beyond the stars.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2014-11-07",
                voteAverage: 8.7
            ),

            Movie(
                id: 2,
                title: "Inception",
                overview: "Dreams within dreams.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2010-07-16",
                voteAverage: 8.8
            ),

            Movie(
                id: 3,
                title: "The Dark Knight",
                overview: "A hero rises.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2008-07-18",
                voteAverage: 9.0
            ),

            Movie(
                id: 4,
                title: "Fight Club",
                overview: "An underground fight club.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "1999-10-15",
                voteAverage: 8.4
            ),

            Movie(
                id: 5,
                title: "The Matrix",
                overview: "Discover the truth.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "1999-03-31",
                voteAverage: 8.2
            ),

            Movie(
                id: 6,
                title: "Gladiator",
                overview: "A story of revenge.",
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2000-05-05",
                voteAverage: 8.5
            )
        ]

        return MoviesResponse(
            page: 1,
            results: page == 1 ? movies : [],
            totalPages: 1,
            totalResults: movies.count
        )
    }
}

// MARK: - Preview
#Preview("Filmy Movies Screen") {

    NavigationStack {

        MoviesView(
            presenter: MoviesPresenter(
                genre: Genre(
                    id: 28,
                    name: "Action"
                ),
                interactor: MockMoviesInteractor()
            ),
            router: MoviesRouter()
        )
    }
    .preferredColorScheme(.dark)
}
