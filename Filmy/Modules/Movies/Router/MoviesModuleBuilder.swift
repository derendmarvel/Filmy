//
//  MoviesModuleBuilder.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//


import SwiftUI

@MainActor
enum MoviesModuleBuilder {

    static func build(genre: Genre) -> AnyView {

        do {

            // Create API Client
            let apiClient = try APIClient.makeDefault()

            // Create Interactor
            let interactor = MoviesInteractor(
                apiClient: apiClient
            )

            // Create Presenter
            let presenter = MoviesPresenter(
                genre: genre,
                interactor: interactor
            )

            // Create Router
            let router = MoviesRouter()

            // Return Movies View
            return AnyView(
                MoviesView(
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
