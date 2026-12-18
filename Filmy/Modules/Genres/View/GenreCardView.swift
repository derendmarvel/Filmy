import SwiftUI

struct GenreCardView: View {

    let genre: Genre
    let artwork: GenreArtwork?

    private let cardShape = RoundedRectangle(
        cornerRadius: 16,
        style: .continuous
    )

    private var imageURL: URL? {

        if let posterPath = artwork?.posterPath,
           !posterPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {

            return TMDBImageURL.poster(posterPath)
        }

        if let backdropPath = artwork?.backdropPath,
           !backdropPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {

            return TMDBImageURL.backdrop(backdropPath)
        }

        return nil
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomLeading) {

                // Background Image
                backgroundImage
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )

                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.25),
                        .init(color: .black.opacity(0.5), location: 0.6),
                        .init(color: .black.opacity(0.85), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Text(genre.name)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(14)
            }
            .clipShape(cardShape)

            .overlay {
                cardShape.stroke(
                    LinearGradient(
                        stops: [
                            .init(
                                color: .white.opacity(0.65),
                                location: 0.0
                            ),
                            .init(
                                color: .white.opacity(0.12),
                                location: 0.3
                            ),
                            .init(
                                color: .white.opacity(0.3),
                                location: 0.6
                            ),
                            .init(
                                color: .white.opacity(0.08),
                                location: 0.8
                            ),
                            .init(
                                color: .white.opacity(0.5),
                                location: 1.0
                            )
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
            }

            .overlay {

                cardShape.stroke(
                    .white.opacity(0.12),
                    lineWidth: 0.5
                )
                .padding(1)
            }

            .overlay(alignment: .top) {

                LinearGradient(
                    colors: [
                        .white.opacity(0.20),
                        .white.opacity(0.06),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 55)
                .clipShape(cardShape)
                .allowsHitTesting(false)
            }

            // MARK: - Shadow
            .shadow(
                color: .black.opacity(0.25),
                radius: 10,
                x: 0,
                y: 5
            )
        }
        .aspectRatio(0.82, contentMode: .fit)
    }

    @ViewBuilder
    private var backgroundImage: some View {

        if let imageURL {

            AsyncImage(url: imageURL) { phase in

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

        } else {
            placeholder
        }
    }

    // MARK: - Placeholder
    private var placeholder: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        .gray.opacity(0.4),
                        .black.opacity(0.8)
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
#Preview("Filmy Liquid Glass Cards") {

    ZStack {

        Color.black
            .ignoresSafeArea()

        VStack(spacing: 20) {

            GenreCardView(
                genre: Genre(
                    id: 28,
                    name: "Action"
                ),
                artwork: nil
            )
            .frame(width: 180)

            GenreCardView(
                genre: Genre(
                    id: 27,
                    name: "Horror"
                ),
                artwork: nil
            )
            .frame(width: 180)
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
