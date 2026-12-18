//
//  GenresModuleBuilder.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//


import SwiftUI

@MainActor
enum GenresModuleBuilder {

    static func build() -> AnyView {

        do {

            let apiClient = try APIClient.makeDefault()

            let interactor = GenresInteractor(
                apiClient: apiClient
            )

            let presenter = GenresPresenter(
                interactor: interactor
            )

            let router = GenresRouter()

            return AnyView(
                GenresView(
                    presenter: presenter,
                    router: router
                )
            )

        } catch {

            return AnyView(
                ConfigurationErrorView(
                    message: error.localizedDescription
                )
            )
        }
    }
}

