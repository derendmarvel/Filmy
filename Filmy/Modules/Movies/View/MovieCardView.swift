//
//  MovieCardView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct MovieCardView: View {

    let movie: Movie

    private let cardShape = RoundedRectangle(
        cornerRadius: 16,
        style: .continuous
    )

    // MARK: - Main View

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            // MARK: - Poster
            poster

            // MARK: - Title
            Text(movie.title)
                .font(.headline)
                .fontWeight(.semibold)
                .lineLimit(1)
                .foregroundStyle(.white)
                .frame(
                    maxWidth: .infinity,
                    alignment: .topLeading
                )
                .frame(height: 24, alignment: .topLeading)

            // MARK: - Rating

            HStack(spacing: 5) {

                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)

                Text(
                    movie.voteAverage.map {
                        String(format: "%.1f", $0)
                    } ?? "N/A"
                )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            }
            .frame(height: 18)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .topLeading)

        // MARK: - Glass Background
        .background(
            .ultraThinMaterial.opacity(0.2),
            in: cardShape
        )

        // MARK: - Reflective Border
        .overlay {

            cardShape.stroke(
                LinearGradient(
                    colors: [
                        .white.opacity(0.5),
                        .white.opacity(0.08),
                        .white.opacity(0.2),
                        .white.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
        }

        // MARK: - Top Shine
        .overlay(alignment: .top) {

            LinearGradient(
                colors: [
                    .white.opacity(0.08),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 60)
            .clipShape(cardShape)
            .allowsHitTesting(false)
        }

        // MARK: - Shadow

        .shadow(
            color: .black.opacity(0.2),
            radius: 10,
            x: 0,
            y: 5
        )
    }

    // MARK: - Poster Image

    private var poster: some View {

        GeometryReader { geometry in

            AsyncImage(
                url: TMDBImageURL.poster(movie.posterPath)
            ) { phase in

                switch phase {

                case .empty:
                    placeholder

                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .failure:
                    placeholder

                @unknown default:
                    placeholder
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipped()
        }
        .aspectRatio(2.0 / 3.0, contentMode: .fit)
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    .white.opacity(0.2),
                    lineWidth: 0.8
                )
        }
    }

    // MARK: - Placeholder

    private var placeholder: some View {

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

// MARK: - Preview
#Preview("Filmy Movie Grid") {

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
            title: "The Lord of the Rings: The Fellowship of the Ring",
            overview: "An epic fantasy adventure.",
            posterPath: nil,
            backdropPath: nil,
            releaseDate: "2001-12-19",
            voteAverage: 8.9
        ),

        Movie(
            id: 3,
            title: "Inception",
            overview: "Dreams within dreams.",
            posterPath: nil,
            backdropPath: nil,
            releaseDate: "2010-07-16",
            voteAverage: 8.8
        ),

        Movie(
            id: 4,
            title: "The Dark Knight",
            overview: "A hero rises.",
            posterPath: nil,
            backdropPath: nil,
            releaseDate: "2008-07-18",
            voteAverage: 9.0
        )
    ]

    ZStack {

        FilmyBackground()

        ScrollView {

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 16),
                    GridItem(.flexible(), spacing: 16)
                ],
                spacing: 16
            ) {

                ForEach(movies) { movie in
                    MovieCardView(movie: movie)
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}
