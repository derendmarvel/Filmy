//
//  MoviesResponse.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct MoviesResponse: Decodable {
    
    let page: Int
    let results: [Movie]
    
    let totalPages: Int
    let totalResults: Int
    
}
