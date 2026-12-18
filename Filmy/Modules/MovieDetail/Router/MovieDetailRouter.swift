//
//  MovieDetailRouter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

@MainActor
final class MovieDetailRouter {

    func makeTrailerView(
        for video: MovieVideo
    ) -> TrailerView {

        TrailerView(video: video)
    }
}
