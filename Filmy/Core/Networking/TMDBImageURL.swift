//
//  TMDBImageURL.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

enum TMDBImageURL {
    
    static func poster(_ path: String? ) -> URL? {
        
        guard let path else { return nil }
        
        return URL(
            string: "https://image.tmdb.org/t/p/w500\(path)"
        )
        
    }
    
    static func backdrop(_ path: String?) -> URL? {
        
        guard let path else { return nil }
        
        return URL(
            string: "https://image.tmdb.org/t/p/w780\(path)"
        )
        
    }
    
}
