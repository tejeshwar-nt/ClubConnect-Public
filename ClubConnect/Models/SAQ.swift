//
//  SAQ.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import Foundation

struct SAQ: Identifiable, Hashable, Codable, Question {
    let id = UUID()
    var question: String
    var answer: String = ""
    var isRequired: Bool
    var responses : [FormResponse] = []
    
}

struct FormResponse: Codable, Hashable {
    let userID: String
    let response: String
}
