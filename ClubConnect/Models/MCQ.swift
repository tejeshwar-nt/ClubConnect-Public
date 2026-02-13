//
//  MCQ.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import Foundation

struct MCQ: Identifiable, Hashable, Codable, Question {
    let id = UUID()
    var question: String
    var answerChoices: [String]
    var selectedChoice: String = ""
    var correctChoice: String = ""
    var isRequired: Bool
    var responses : [String : Int] = [:]

}


