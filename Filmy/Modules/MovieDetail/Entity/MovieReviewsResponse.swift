//
//  MovieReviewsResponse.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

struct MovieReviewsResponse: Decodable {

    let page: Int
    let results: [MovieReview]
    let totalPages: Int
    let totalResults: Int
}

struct MovieReview: Identifiable, Decodable {

    let id: String
    let author: String
    let content: String
    let createdAt: String?
    let authorDetails: ReviewAuthorDetails?
}

struct ReviewAuthorDetails: Decodable {

    let name: String?
    let username: String?
    let rating: Double?
    let avatarPath: String?
}
