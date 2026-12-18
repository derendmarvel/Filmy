//
//  ReviewRowView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

import SwiftUI

struct ReviewRowView: View {

    let review: MovieReview

    private let cardShape = RoundedRectangle(
        cornerRadius: 18,
        style: .continuous
    )

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            // MARK: - Author and Rating

            HStack(alignment: .center) {

                VStack(alignment: .leading, spacing: 4) {

                    Text(review.author)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)

                    if let username = review.authorDetails?.username {

                        Text("@\(username)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }

                Spacer()

                if let rating = review.authorDetails?.rating {

                    Label(
                        "\(rating, specifier: "%.1f")",
                        systemImage: "star.fill"
                    )
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.orange)
                }
            }

            Divider()
                .overlay(.white.opacity(0.15))

            // MARK: - Review Content

            Text(review.content)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .lineSpacing(5)
                .lineLimit(8)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

            Spacer(minLength: 0)

            // MARK: - Footer

            HStack {

                Image(systemName: "quote.opening")
                    .foregroundStyle(.white.opacity(0.4))

                Text("TMDB User Review")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))

                Spacer()
            }
        }
        .padding(18)
        .frame(
            width: 300,
            height: 240,
            alignment: .topLeading
        )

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

        // MARK: - Inner Highlight

        .overlay {

            cardShape.stroke(
                .white.opacity(0.12),
                lineWidth: 0.5
            )
            .padding(1)
        }

        // MARK: - Top Shine

        .overlay(alignment: .top) {

            LinearGradient(
                colors: [
                    .white.opacity(0.12),
                    .white.opacity(0.04),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 65)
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
}

// MARK: - Preview

#Preview("Filmy Review Card") {

    ZStack {

        FilmyBackground()

        ReviewRowView(
            review: MovieReview(
                id: "preview-review",
                author: "John Doe",
                content: """
                Absolutely fantastic movie! The storytelling,
                cinematography, and performances are incredible.

                Definitely one of my favorite movies of all time.
                """,
                createdAt: "2026-12-17T10:00:00.000Z",
                authorDetails: ReviewAuthorDetails(
                    name: "John Doe",
                    username: "johndoe",
                    rating: 9.0,
                    avatarPath: nil
                )
            )
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Filmy Review Carousel") {

    let reviews = [

        MovieReview(
            id: "1",
            author: "John Doe",
            content: "Absolutely fantastic movie! Incredible cinematography and storytelling.",
            createdAt: nil,
            authorDetails: ReviewAuthorDetails(
                name: "John Doe",
                username: "johndoe",
                rating: 9.0,
                avatarPath: nil
            )
        ),

        MovieReview(
            id: "2",
            author: "Alex",
            content: "One of the greatest cinematic experiences I've ever had. The soundtrack is breathtaking.",
            createdAt: nil,
            authorDetails: ReviewAuthorDetails(
                name: "Alex",
                username: "alex123",
                rating: 10.0,
                avatarPath: nil
            )
        )
    ]

    ZStack {

        FilmyBackground()

        ScrollView(.horizontal, showsIndicators: false) {

            LazyHStack(spacing: 14) {

                ForEach(reviews) { review in
                    ReviewRowView(review: review)
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}
