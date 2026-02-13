//
//  CustomForm.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import Foundation

struct CustomForm: Identifiable, Hashable, Codable {
    var id : UUID = UUID()
    var formTitle: String
    var questionWrappers: [QuestionWrapper]
    var creationDate: Date = Date()
//    var completedUsers : [String] = []
    
    init(id: UUID, formTitle: String, questions: [any Question]) throws {
        self.id = id
        self.formTitle = formTitle
        self.questionWrappers = try questions.map { try QuestionWrapper(question: $0) }
    }
    
    // Computed property to access typed questions
    var questions: [any Question] {
        get throws {
            try questionWrappers.map { try $0.decode() }
        }
    }
    func recreateQuestionWrappers(_ newQuestions : [any Question]) throws -> [QuestionWrapper] {
        return try newQuestions.map { try QuestionWrapper(question: $0) }
    }
}

enum QuestionType: String, Codable {
    case multipleChoice
    case textEntry
}

struct QuestionWrapper: Codable, Hashable {
    let type: QuestionType
    let questionData: Data
    
    init(question: any Question) throws {
        switch question {
        case let q as MCQ:
            type = .multipleChoice
            questionData = try JSONEncoder().encode(q)
        case let q as SAQ:
            type = .textEntry
            questionData = try JSONEncoder().encode(q)
        default:
            throw EncodingError.invalidValue(question, EncodingError.Context(
                codingPath: [],
                debugDescription: "Unsupported question type"
            ))
        }
    }
    
    func decode() throws -> any Question {
        switch type {
        case .multipleChoice:
            return try JSONDecoder().decode(MCQ.self, from: questionData)
        case .textEntry:
            return try JSONDecoder().decode(SAQ.self, from: questionData)
        }
    }
}

