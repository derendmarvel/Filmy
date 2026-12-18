//
//  MovieVideosResponse.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct MovieVideosResponse: Decodable {

    let results: [MovieVideo]
}

struct MovieVideo: Identifiable, Decodable {

    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool?
    
}
