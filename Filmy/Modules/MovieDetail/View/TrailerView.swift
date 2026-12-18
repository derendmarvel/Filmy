//
//  TrailerView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

struct TrailerView: View {

    let video: MovieVideo

    var previewMode: Bool = false

    var body: some View {

        Group {
            if previewMode {
                previewPlaceholder
            } else {
                YouTubeWebView(videoKey: video.key)
                    .aspectRatio(16/9, contentMode: .fit)
            }
        }
        .navigationTitle("Trailer")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var previewPlaceholder: some View {

        ZStack {

            Color.black

            VStack(spacing: 12) {

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)

                Text(video.name)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("YouTube Trailer Preview")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
        .aspectRatio(16/9, contentMode: .fit)
    }
}

#Preview {
    NavigationStack {
        TrailerView(
            video: MovieVideo(
                id: "preview-video",
                key: "YoHD9XEInc0",
                name: "Inception Official Trailer",
                site: "YouTube",
                type: "Trailer",
                official: true
            ),
            previewMode: true
        )
    }
}
