//
//  GenresView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct GenresView: View {

    @StateObject private var presenter: GenresPresenter
    @StateObject private var router: GenresRouter

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    init(
        presenter: GenresPresenter,
        router: GenresRouter
    ) {
        _presenter = StateObject(wrappedValue: presenter)
        _router = StateObject(wrappedValue: router)
    }

    // MARK: - Body

    var body: some View {

        NavigationStack(path: $router.path) {

            ZStack {

                FilmyBackground()

                screenContent
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Genres")
            .navigationBarTitleDisplayMode(.inline)

            // MARK: - Filmy Logo

            .toolbar {

                ToolbarItem(placement: .topBarLeading) {

                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 42)
                        .accessibilityLabel("Filmy")
                }
            }

            .toolbarBackground(
                .hidden,
                for: .navigationBar
            )

            // MARK: - Navigation

            .navigationDestination(for: Genre.self) { genre in
                MoviesModuleBuilder.build(genre: genre)
            }
        }
        .preferredColorScheme(.dark)

        // MARK: - Initial Loading

        .task {

            if case .idle = presenter.state {
                await presenter.loadGenres()
            }
        }
    }

    // MARK: - Screen Content

    @ViewBuilder
    private var screenContent: some View {

        switch presenter.state {

        case .idle, .loading:

            loadingView

        case .loaded(let genres):

            genreList(genres)

        case .empty:

            emptyView

        case .error(let message):

            errorView(message)
        }
    }

    // MARK: - Loading View

    private var loadingView: some View {

        ProgressView("Loading genres...")
            .tint(.white)
            .foregroundStyle(.white)
    }

    // MARK: - Empty View

    private var emptyView: some View {

        ContentUnavailableView {

            Label(
                "No Genres Available",
                systemImage: "film"
            )

        } description: {

            Text(
                "There are currently no movie genres to display."
            )

        } actions: {

            Button("Try Again") {

                Task {
                    await presenter.loadGenres()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
    }

    // MARK: - Error View

    private func errorView(_ message: String) -> some View {

        ContentUnavailableView {

            Label(
                "Couldn't Load Genres",
                systemImage: "wifi.slash"
            )

        } description: {

            Text(message)

        } actions: {

            Button("Try Again") {

                Task {
                    await presenter.loadGenres()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
    }

    // MARK: - Genre List

    private func genreList(_ genres: [Genre]) -> some View {

        ScrollView {

            VStack {

                // MARK: - Header

                VStack(spacing: 12) {

                    HStack {

                        Image("AppLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 50)

                        Text("Filmy")
                            .font(.largeTitle)
                            .bold()
                    }

                    Text("Discover your next favorite movie.")
                        .foregroundStyle(.white.opacity(0.65))
                }
                .frame(height: 300)

                // MARK: - Genre Grid

                LazyVGrid(
                    columns: columns,
                    spacing: 12
                ) {

                    ForEach(genres) { genre in

                        Button {

                            router.showMovies(for: genre)

                        } label: {

                            GenreCardView(
                                genre: genre,
                                artwork: presenter.artworkPaths[genre.id]
                            )
                        }
                        .buttonStyle(.plain)

                        // Load artwork independently.
                        .task {
                            await presenter.loadArtwork(for: genre)
                        }
                    }
                }
                .padding()
            }
        }
        .background(.clear)
    }
}



// MARK: - Preview Mock

enum GenresPreviewMode {
    case loaded
    case empty
    case failure
}

struct MockGenresInteractor: GenresInteracting {

    let mode: GenresPreviewMode

    func fetchGenres() async throws -> [Genre] {

        switch mode {

        case .loaded:

            return [
                Genre(id: 28, name: "Action"),
                Genre(id: 35, name: "Comedy"),
                Genre(id: 18, name: "Drama"),
                Genre(id: 27, name: "Horror"),
                Genre(id: 878, name: "Science Fiction"),
                Genre(id: 53, name: "Thriller")
            ]

        case .empty:

            return []

        case .failure:

            throw PreviewError.failed
        }
    }

    func fetchArtwork(
        for genreID: Int,
        page: Int
    ) async throws -> GenreArtworkResponse {

        GenreArtworkResponse(
            page: page,
            results: [],
            totalPages: 1
        )
    }
}

private enum PreviewError: LocalizedError {

    case failed

    var errorDescription: String? {
        "Unable to connect. Please check your internet connection."
    }
}

// MARK: - Preview Factory

func makeGenresPreview(
    mode: GenresPreviewMode
) -> GenresView {

    GenresView(
        presenter: GenresPresenter(
            interactor: MockGenresInteractor(mode: mode)
        ),
        router: GenresRouter()
    )
}

// MARK: - Previews

#Preview("Genres - Success") {

    makeGenresPreview(mode: .loaded)
        .preferredColorScheme(.dark)
}

#Preview("Genres - Empty") {

    makeGenresPreview(mode: .empty)
        .preferredColorScheme(.dark)
}

#Preview("Genres - Error") {

    makeGenresPreview(mode: .failure)
        .preferredColorScheme(.dark)
}

