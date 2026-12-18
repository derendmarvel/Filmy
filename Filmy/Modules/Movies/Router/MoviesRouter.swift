//
//  MoviesRouter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//


import SwiftUI

@MainActor
final class MoviesRouter {

    func makeMovieDetailView(
        for movie: Movie
    ) -> AnyView {

        MovieDetailModuleBuilder.build(movie: movie)
    }
}
