//
//  IndividualFormView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 11/8/24.
//

import SwiftUI

struct IndividualFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userVM : UserVM
    let form : CustomForm
    @State var questions : [any Question] = []
    @State var showStats = false
    //@Binding var navToForm : Bool
    var body: some View {
        NavigationStack {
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
//                    Button(action: {
//                        dismiss()
//                    }) {
//                        Text("Save Responses")
//                            .frame(minWidth: 0, maxWidth: .infinity - 20)
//                            .padding()
//                            .background(Color.blue)
//                            .foregroundColor(.white)
//                            .cornerRadius(30)
//                    }
                }
            }
            .navigationTitle(form.formTitle)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if userVM.currentUser?.adminRole == true {
                        Button {
                            showStats = true
                        } label: {
                            Image(systemName: "chart.bar.yaxis")
                        }
                    }
                    
                }
            }
            .fullScreenCover(isPresented: $showStats) {
                IndividualFormBreakdownView(form: form)
            }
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
//    IndividualFormView(form: CustomForm(formTitle: "", questions: try []))
//}
