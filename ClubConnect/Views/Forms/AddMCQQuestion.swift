//
//  AddMCQQuestion.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/30/24.
//

import SwiftUI
import Foundation

struct AddQuestion: View {
    @Environment(\.dismiss) var dismiss
    @Binding var currQuestions: [any Question]
    @State var question : String = ""
    @State var answerChoices : [String] = []
    @State var correctAnswer : String = ""
    @State var isMCQ = true
    @State var addingChoice = ""
    @State var choiceSelection = 0
    let isBeingEdited : Bool
    let position : Int
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Picker("Choose a Question Type", selection: $choiceSelection) {
                                    Text("Short Answer").tag(0)
                                    Text("Multiple Choice").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom)

                    VStack {
                        HStack {
                            Text("Question")
                                .bold()
                                .font(.headline)
                            
                            Spacer()
                        }
                        
                        TextField("Enter your question here", text: $question)
                    }
                    .padding(.bottom, 30)
                    
                    if choiceSelection == 1 {
                        VStack {
                            HStack {
                                Text("Set Answer Choices")
                                    .bold()
                                    .font(.headline)
                                
                                Spacer()
                            }
                            .padding(.bottom)
                            
                            HStack {
                                TextField("Enter new answer choice here", text: $addingChoice)
                                
                                Spacer()
                                Button {
                                    if addingChoice != "" && answerChoices.count < 4 {
                                        answerChoices.append(addingChoice)
                                        addingChoice = ""
                                    }
                                } label : {
                                    Image(systemName: "plus")
                                    
                                }
                            }
                            .padding(.bottom)
                            
                            ForEach(0..<answerChoices.count, id: \.self) {index in
                                HStack {
                                    Button {
                                        answerChoices.remove(at: index)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                    }
                                    .foregroundStyle(correctAnswer == answerChoices[index] ? .white : .black)
                                    .padding(.trailing, 5)
                                    
                                    Button {
                                        withAnimation {
                                            correctAnswer = answerChoices[index]
                                        }
                                    } label: {
                                        HStack {
                                            Text(answerChoices[index])
                                                .font(.callout)
                                            Spacer()
                                        }
                                    }
                                    .foregroundStyle(correctAnswer == answerChoices[index] ? .white : .black)
                                    
                                }
                                .padding()
                                
                                .background(correctAnswer == answerChoices[index] ? Color(red: 230/255, green: 70/255, blue: 135/255) : Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                                .cornerRadius(20)
                                
                            }
                            
                            Text(answerChoices.count < 2 ? "Add answer choices to get started. You must have at least 2 answer choices to proceed." : "Tap an answer choice to deem it as the correct choice for this question. You can have a maximum of four choices.")
                                .font(.caption)
                        }
                    }
                    
                    Spacer()
                    
                    Button {
                        if question != "" {
                            if choiceSelection == 1 && answerChoices.count >= 2 {
                                if isBeingEdited {
                                    currQuestions[position] = MCQ(question: question, answerChoices: answerChoices, correctChoice: correctAnswer, isRequired: false)
                                } else {
                                    currQuestions.append(MCQ(question: question, answerChoices: answerChoices, correctChoice: correctAnswer, isRequired: false))
                                }
                                dismiss()
                            } else {
                                if isBeingEdited {
                                    currQuestions[position] = SAQ(question: question, isRequired: false)
                                } else {
                                    currQuestions.append(SAQ(question: question, isRequired: false))
                                }
                                dismiss()
                            }
                            
                        }
                    } label: {
                        Text(isBeingEdited ? "Edit Question" : "Add Question")
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                    .foregroundStyle(.white)
                    .cornerRadius(20)
                    
                    .navigationTitle("Add Question")
                    .navigationBarTitleDisplayMode(.inline)
                    
                }
                
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .foregroundStyle(.red)
                }
            }
        }
        
        .padding()
    }
}

#Preview {
    AddQuestion(currQuestions: .constant([SAQ(question: "Hello?", isRequired: false)]), isBeingEdited: false, position: 0)
}
