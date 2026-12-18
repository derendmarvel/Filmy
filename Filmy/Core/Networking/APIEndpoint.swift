//
//  APIEndpoint.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct APIEndpoint {

    let path: String
    var queryItems: [URLQueryItem] = []
}

extension APIEndpoint {

    static let movieGenres = APIEndpoint(
        path: "3/genre/movie/list",
        queryItems: [
            URLQueryItem(
                name: "language",
                value: "en-US"
            )
        ]
    )

    static func discoverMovies(
        genreID: Int,
        page: Int
    ) -> APIEndpoint {

        APIEndpoint(
            path: "3/discover/movie",
            queryItems: [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "sort_by", value: "popularity.desc"),
                URLQueryItem(name: "with_genres", value: "\(genreID)"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        )
    }

    static func movieDetails(movieID: Int) -> APIEndpoint {

        APIEndpoint(
            path: "3/movie/\(movieID)",
            queryItems: [
                URLQueryItem(name: "language", value: "en-US")
            ]
        )
    }

    static func movieReviews(
        movieID: Int,
        page: Int
    ) -> APIEndpoint {

        APIEndpoint(
            path: "3/movie/\(movieID)/reviews",
            queryItems: [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        )
    }

    static func movieVideos(movieID: Int) -> APIEndpoint {

        APIEndpoint(
            path: "3/movie/\(movieID)/videos",
            queryItems: [
                URLQueryItem(name: "language", value: "en-US")
            ]
        )
    }
}
