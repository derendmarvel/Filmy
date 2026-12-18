//
//  ScreenState.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 18/12/26.
//

import Foundation

enum ScreenState<Value> {

    case idle
    case loading
    case loaded(Value)
    case empty
    case error(String)
}
