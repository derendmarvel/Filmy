//
//  GenreArtwork.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct GenreArtwork: Decodable {

    let posterPath: String?
    let backdropPath: String?

    var imagePath: String? {

        if let posterPath,
           !posterPath.trimmingCharacters(
               in: .whitespacesAndNewlines
           ).isEmpty {

            return posterPath
        }

        if let backdropPath,
           !backdropPath.trimmingCharacters(
               in: .whitespacesAndNewlines
           ).isEmpty {

            return backdropPath
        }

        return nil
    }
}

struct GenreArtworkResponse: Decodable {

    let page: Int
    let results: [GenreArtwork]
    let totalPages: Int
}
