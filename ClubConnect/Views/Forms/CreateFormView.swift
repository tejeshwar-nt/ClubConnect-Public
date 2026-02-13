//
//  CreateFormView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/29/24.
//

import SwiftUI

struct CreateFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userVM : UserVM
    @Binding var allForms : [CustomForm]
    @State var formTitle = ""
    @State var questions : [any Question] = []
    @State var addQ = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    VStack {
                        TextField("Your Form Title", text: $formTitle)
                            .font(.title)
                            .bold()
                            .ignoresSafeArea(.keyboard)
                    }
                    .padding()
                    Spacer()
                    VStack {
                        if questions.count != 0 {
                            ScrollView {
                                VStack {
                                    ForEach(0..<questions.count, id: \.self) {index in
                                        if let mcq = questions[index] as? MCQ {
                                            EditMCQComponent(question: mcq, questions: $questions, position: index)
                                        }
                                        if let saq = questions[index] as? SAQ {
                                            EditSAQComponent(shortQuestion: saq, questions: $questions, position: index)
                                        }
                                        
                                    }
                                }
                                .padding()
                            }
                            .navigationTitle("Create New Form")
                            .navigationBarTitleDisplayMode(.inline)
                        } else {
                            Text("You currently have no questions in your form!")
                                .font(.subheadline)
                                .bold()
                                .navigationTitle("Create New Form")
                                .navigationBarTitleDisplayMode(.inline)
                            Spacer()
                        }
                    }
                }
                VStack {
                    Spacer()
                    
                    Button {
                        do {
                            let currForm = try CustomForm(id: UUID(), formTitle: formTitle, questions: questions)
                            allForms.append(currForm)
                            Task {
                                try await userVM.saveForm(currForm)
                            }
                            dismiss()
                        } catch {
                            print("ERROR")
                        }
                    } label: {
                        Text("Create Form")
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                    .foregroundStyle(.white)
                    .cornerRadius(20)
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addQ.toggle()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .foregroundStyle(.red)
                }
            }
            Spacer()
            
            .fullScreenCover(isPresented: $addQ) {
                AddQuestion(currQuestions: $questions, isBeingEdited: false, position: -1)
            }
            
            
        }
    }
}

#Preview {
    CreateFormView(allForms: .constant([]))
}
