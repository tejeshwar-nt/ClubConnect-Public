//
//  EditSAQComponent.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/30/24.
//

import SwiftUI

struct EditSAQComponent: View {
    var shortQuestion: SAQ
    @State var answer: String = ""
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
                Text(shortQuestion.question)
                    .bold()
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
            }
            Divider()
            .padding(.horizontal)
            
            TextEditor(text: $answer)
                .font(.callout)
                .cornerRadius(12)
                .frame(height: 200)
                .overlay {
                    if answer == "" {
                        VStack {
                            HStack {
                                Text("Enter your answer here")
                                    .foregroundStyle(Color.secondary)
                                Spacer()
                            }
                            .padding(.horizontal, 5)
                            .padding(.vertical, 5)
                            Spacer()
                        }
                    }
                }
        }
        .padding()
        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
        .cornerRadius(15)
        .fullScreenCover(isPresented: $present) {
            AddQuestion(currQuestions: $questions, question: shortQuestion.question, isMCQ: false, isBeingEdited: true, position: position)
        }
    }
}

#Preview {
    EditSAQComponent(shortQuestion: SAQ(question: "How many people are in the room?", isRequired: false), questions: .constant([SAQ(question: "Hello?", isRequired: false)]), position: 1)
}
