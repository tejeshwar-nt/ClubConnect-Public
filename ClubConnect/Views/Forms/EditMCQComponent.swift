//
//  EditMCQComponent.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/30/24.
//

import Foundation
import SwiftUI

struct EditMCQComponent: View {
    let question: MCQ
    @State var selectedAnswerChoice: String = ""
    @Binding var questions : [any Question]
    @State var present = false
    let position : Int
    var body: some View {
        VStack {
            HStack {
                Button {
                    questions.remove(at: position)
                } label: {
                    Image(systemName: "trash")
                }
                .foregroundStyle(.red)
                Button {
                    present.toggle()
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                Spacer()
                Button {
                    questions.swapAt(position, position == 0 ? position : position - 1)
                } label: {
                    Image(systemName: "arrow.up")
                }
                .padding(.trailing)
                Button {
                    questions.swapAt(position, position == questions.count - 1 ? position : position + 1)
                } label: {
                    Image(systemName: "arrow.down")
                }
            }
            .padding(.bottom, 5)
            Divider()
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
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
        .fullScreenCover(isPresented: $present) {
            AddQuestion(currQuestions: $questions, question: question.question, answerChoices: question.answerChoices, correctAnswer: question.correctChoice, isMCQ: true, isBeingEdited: true, position: position)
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

#Preview {
    EditMCQComponent(question: MCQ(question: "How many people are in the room?", answerChoices: ["One person", "Two people", "Three people", "Four people"], isRequired: false), questions: .constant([SAQ(question: "Hello?", isRequired: false)]), position: 1)
}
