//
//  MovieDetailModuleBuilder.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI

@MainActor
enum MovieDetailModuleBuilder {

    static func build(movie: Movie) -> AnyView {

        do {

            // Create API Client
            let apiClient = try APIClient.makeDefault()

            // Create Interactor
            let interactor = MovieDetailInteractor(
                apiClient: apiClient
            )

            // Create Presenter
            let presenter = MovieDetailPresenter(
                movie: movie,
                interactor: interactor
            )

            // Create Router
            let router = MovieDetailRouter()

            // Return Movie Detail View
            return AnyView(
                MovieDetailView(
                    presenter: presenter,
                    router: router
                )
            )

        } catch {

            // Handle missing or invalid configuration
            return AnyView(
                ConfigurationErrorView(
                    message: error.localizedDescription
                )
            )
        }
    }
}
