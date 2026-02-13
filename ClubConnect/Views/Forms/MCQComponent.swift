//
//  MCQComponent.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import SwiftUI

struct MCQComponent: View {
    @Binding var questions: [any Question]
    let position: Int
    @State var question: MCQ
    @State var selectedAnswerChoice: String = ""
    var body: some View {
        VStack {
            HStack {
                Text(question.question)
                    .bold()
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
            }
            Divider()
            VStack(spacing: 10) {
                ForEach(question.answerChoices, id: \.self) {choice in
                    AnswerChoice(text: choice, isClicked: selectedAnswerChoice == choice)
                        .onTapGesture {
                            withAnimation {
                                selectedAnswerChoice = choice
                                question.selectedChoice = selectedAnswerChoice
                                questions[position] = question
                                
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
        .cornerRadius(15)
    }
}

private struct AnswerChoice: View {
    let text: String
    var isClicked: Bool = false
    var body: some View {
        HStack {
            Image(systemName: isClicked ? "inset.filled.circle" : "circle")
            
            Text(text)
            
            Spacer()
        }
    }
}

//#Preview {
//    MCQComponent(question: .constant(MCQ(question: "How many people are in the room?", answerChoices: ["One person", "Two people", "Three people", "Four people"], isRequired: false)))
//}
