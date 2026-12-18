//
//  MovieDetails.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct MovieDetails: Decodable {
    
    let id: Int
    let title: String
    
    let overview: String?
    let posterPath: String?
    
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?
    
    let voteAverage: Double
    let tagline: String?
    let genres: [Genre]
    
}
