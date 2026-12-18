//
//  GenresRouter.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import SwiftUI
import Combine

@MainActor
final class GenresRouter: ObservableObject {
    @Published var path = NavigationPath()
    
    func showMovies(for genre: Genre){
        path.append(genre)
    }
}
