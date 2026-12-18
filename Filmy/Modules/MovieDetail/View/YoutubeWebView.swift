//
//  YoutubeWebView.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI
import WebKit

struct YouTubeWebView: UIViewRepresentable {

    let videoKey: String

    func makeUIView(context: Context) -> WKWebView {

        let webView = WKWebView()

        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.isScrollEnabled = false

        return webView
    }

    func updateUIView(
        _ webView: WKWebView,
        context: Context
    ) {

        guard let bundleID = Bundle.main.bundleIdentifier else {
            return
        }

        guard let videoURL = URL(
            string: "https://www.youtube.com/embed/\(videoKey)?playsinline=1&rel=0"
        ) else {
            return
        }

        guard webView.url != videoURL else {
            return
        }

        let referrer = "https://\(bundleID.lowercased())"

        var request = URLRequest(url: videoURL)

        request.setValue(
            referrer,
            forHTTPHeaderField: "Referer"
        )

        webView.load(request)
    }
}
