//
//  SAQComponent.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import SwiftUI

struct SAQComponent: View {
    @Binding var questions: [any Question]
    let position: Int
    @State var shortQuestion: SAQ
    @State var answer: String = ""
    @State private var typingFinishedTimer: Timer?
    var body: some View {
        VStack {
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
                .multilineTextAlignment(.leading)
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
                .onChange(of: answer) { newValue in
                    // Invalidate any previous timer
                    typingFinishedTimer?.invalidate()
                    
                    // Start a new timer
                    typingFinishedTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { _ in
                        performActionAfterTyping()
                    }
                }
        }
        .padding()
        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
        .cornerRadius(15)
    }
    
    func performActionAfterTyping() {
        shortQuestion.answer = answer
        questions[position] = shortQuestion
    }
}

//#Preview {
//    SAQComponent(shortQuestion: SAQ(question: "How many people are in the room?", isRequired: false))
//}
