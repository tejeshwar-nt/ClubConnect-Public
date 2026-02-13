//
//  SubmitFormView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 11/9/24.
//

import SwiftUI

struct SubmitFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userVM : UserVM
    let form : CustomForm
    @State var questions : [any Question] = []
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack {
                        ForEach(0..<questions.count, id: \.self) {index in
                            if let mcq = questions[index] as? MCQ {
                                MCQComponent(questions: $questions, position: index, question: mcq)
                                    .padding([.horizontal, .bottom])
                            }
                            if let saq = questions[index] as? SAQ {
                                SAQComponent(questions: $questions, position: index, shortQuestion: saq)
                                    .padding([.horizontal, .bottom])
                            }
                        }
                    }
                }
                VStack {
                    Spacer()
                    Button {
                        dismiss()

                        for i in 0..<questions.count {
                            if var mcq = questions[i] as? MCQ {
                                if mcq.responses.keys.contains(mcq.selectedChoice) {
                                    mcq.responses[mcq.selectedChoice] = mcq.responses[mcq.selectedChoice]! + 1
                                } else {
                                    mcq.responses[mcq.selectedChoice] = 1
                                }
                                questions[i] = mcq
                            }
                            if var saq = questions[i] as? SAQ {
                                saq.responses.append(FormResponse(userID: "\(userVM.currentUser?.firstName) \(userVM.currentUser?.lastName)" ?? "", response: saq.answer))
                                questions[i] = saq
                            }
                        }
                        do {
                            let newWrappers = try form.recreateQuestionWrappers(questions)
                            Task {
                                try await userVM.updateForm(form: form, wrappers: newWrappers)
                            }
                        } catch {
                            
                        }
                        
                    } label: {
                        Text("Submit")
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                    .foregroundStyle(.white)
                    .cornerRadius(20)
                }
                .padding()
                
            }
            
            .navigationTitle(form.formTitle)
        }
        .onAppear {
            Task {
                do {
                    questions = try await form.questions
                    
                } catch {
                    print("ERROR: Unable to get questions")
                }
            }
        }
    }
}

//#Preview {
//    SubmitFormView()
//}
