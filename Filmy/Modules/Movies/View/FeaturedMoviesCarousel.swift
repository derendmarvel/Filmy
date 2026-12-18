//
//  FeaturedMoviesCarousel.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 18/12/26.
//

import SwiftUI

// MARK: - Carousel Item

private struct CarouselItem: Identifiable {

    let movie: Movie
    let slot: Int

    // Identity follows the movie, not its position
    var id: Int {
        movie.id
    }
}

// MARK: - Featured Movies Carousel
struct FeaturedMoviesCarousel<Destination: View>: View {

    let movies: [Movie]
    let destination: (Movie) -> Destination

    @State private var currentIndex = 0
    @State private var dragOffset: CGFloat = 0
    @State private var isAnimating = false

    // MARK: - Visible Items

    private var visibleItems: [CarouselItem] {

        guard !movies.isEmpty else {
            return []
        }

        let slots: [Int]

        switch movies.count {

        case 1:
            slots = [0]

        case 2:
            slots = [-1, 0]

        default:
            slots = [-1, 0, 1]
        }

        return slots.map { slot in

            CarouselItem(
                movie: movies[wrappedIndex(currentIndex + slot)],
                slot: slot
            )
        }
    }

    var body: some View {

        GeometryReader { geometry in

            if !movies.isEmpty {

                let cardWidth = min(
                    geometry.size.width * 0.70,
                    260
                )

                let cardHeight = cardWidth * 1.42
                let spacing = cardWidth * 0.78

                ZStack {

                    // MARK: - Movie Cards

                    ForEach(visibleItems) { item in

                        let relativePosition =
                            CGFloat(item.slot) + dragOffset / spacing

                        NavigationLink(
                            destination: destination(item.movie)
                        ) {

                            FeaturedMoviePosterCard(
                                movie: item.movie
                            )
                        }
                        .buttonStyle(.plain)

                        // Only the center card is clickable
                        .disabled(item.slot != 0)

                        .frame(
                            width: cardWidth,
                            height: cardHeight
                        )

                        // Card Scaling
                        .scaleEffect(
                            scale(for: relativePosition)
                        )

                        // Card Sliding
                        .offset(
                            x: CGFloat(item.slot) * spacing + dragOffset
                        )

                        // Card Opacity
                        .opacity(
                            opacity(for: relativePosition)
                        )

                        // Layering
                        .zIndex(
                            10 - Double(abs(relativePosition))
                        )

                        .allowsHitTesting(item.slot == 0)
                    }
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .contentShape(Rectangle())
                .clipped()

                // MARK: - Swipe Gesture

                .highPriorityGesture(
                    dragGesture(spacing: spacing)
                )
            }
        }
        .frame(height: 400)
        .onChange(of: movies.map(\.id)) { _ in

            currentIndex = 0
            dragOffset = 0
            isAnimating = false
        }
    }

    // MARK: - Infinite Index

    private func wrappedIndex(_ index: Int) -> Int {

        guard !movies.isEmpty else {
            return 0
        }

        return (index % movies.count + movies.count) % movies.count
    }

    // MARK: - Card Scaling

    private func scale(for position: CGFloat) -> CGFloat {

        let distance = min(abs(position), 2)

        if distance <= 1 {
            return 1.0 - (distance * 0.18)
        }

        return 0.82 - ((distance - 1) * 0.14)
    }

    // MARK: - Card Opacity

    private func opacity(for position: CGFloat) -> Double {

        max(
            0.15,
            1.0 - Double(abs(position)) * 0.32
        )
    }

    // MARK: - Drag Gesture

    private func dragGesture(
        spacing: CGFloat
    ) -> some Gesture {

        DragGesture(minimumDistance: 15)

            .onChanged { value in

                guard movies.count > 1,
                      !isAnimating else {
                    return
                }

                // Only horizontal movement
                guard abs(value.translation.width) >
                      abs(value.translation.height) else {
                    return
                }

                dragOffset = min(
                    max(value.translation.width, -spacing * 0.85),
                    spacing * 0.85
                )
            }

            .onEnded { value in

                guard movies.count > 1,
                      !isAnimating else {
                    return
                }

                let horizontal = value.translation.width
                let vertical = value.translation.height

                let threshold = max(35, spacing * 0.16)

                // Ignore vertical movement and short swipes
                guard abs(horizontal) > abs(vertical),
                      abs(horizontal) > threshold else {

                    withAnimation(.spring(
                        response: 0.35,
                        dampingFraction: 0.8
                    )) {
                        dragOffset = 0
                    }

                    return
                }

                // Left = next, Right = previous
                let direction = horizontal < 0 ? 1 : -1

                isAnimating = true

                withAnimation(.easeInOut(duration: 0.35)) {
                    dragOffset = CGFloat(-direction) * spacing
                }

                withAnimation(.snappy(duration: 0.35)) {
                    dragOffset = CGFloat(-direction) * spacing
                } completion: {
                    var transaction = Transaction()
                    transaction.disablesAnimations = true

                    withTransaction(transaction) {
                        currentIndex = wrappedIndex(currentIndex + direction)
                        dragOffset = 0
                        isAnimating = false
                    }
                }
            }
    }
}

// MARK: - Featured Movie Poster
private struct FeaturedMoviePosterCard: View {

    let movie: Movie

    private let cardShape = RoundedRectangle(
        cornerRadius: 20,
        style: .continuous
    )

    var body: some View {

        ZStack(alignment: .bottomLeading) {

            // Poster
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            // Dark gradient
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.35),
                    .init(color: .black.opacity(0.35), location: 0.65),
                    .init(color: .black.opacity(0.95), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Movie Information
            VStack(alignment: .leading, spacing: 10) {

                Spacer()

                Text(movie.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(2)

                HStack(spacing: 6) {

                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)

                    Text(
                        movie.voteAverage.map {
                            String(format: "%.1f", $0)
                        } ?? "N/A"
                    )
                    .foregroundStyle(.white.opacity(0.85))
                    .font(.subheadline)

                    Spacer()

                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
            }
            .padding(18)
        }
        .clipShape(cardShape)

        // Liquid Glass border
        .overlay {

            cardShape.stroke(
                LinearGradient(
                    colors: [
                        .white.opacity(0.65),
                        .white.opacity(0.12),
                        .white.opacity(0.3),
                        .white.opacity(0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.2
            )
        }

        // Top reflection
        .overlay(alignment: .top) {

            LinearGradient(
                colors: [
                    .white.opacity(0.18),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 70)
            .clipShape(cardShape)
            .allowsHitTesting(false)
        }

        .shadow(
            color: .black.opacity(0.4),
            radius: 18,
            x: 0,
            y: 10
        )
    }

    private var placeholder: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        .indigo.opacity(0.5),
                        .purple.opacity(0.3),
                        .black
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {

                Image(systemName: "film")
                    .font(.system(size: 50))
                    .foregroundStyle(.white.opacity(0.25))
            }
    }
}

#Preview("Filmy Featured Carousel") {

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
        )
    ]

    NavigationStack {

        ZStack {

            FilmyBackground()

            FeaturedMoviesCarousel(
                movies: movies
            ) { movie in

                Text(movie.title)
            }
        }
    }
    .preferredColorScheme(.dark)
}
