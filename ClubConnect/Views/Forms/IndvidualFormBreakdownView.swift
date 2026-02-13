//
//  IndvidualFormDataView.swift
//  ClubConnect
//
//  Created by Jacob Yoo on 11/12/24.
//

import SwiftUI
import Charts

struct IndividualFormBreakdownView: View {
    @Environment(\.dismiss) var dismiss
    let form : CustomForm
    @State var questions : [any Question] = []
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    ForEach(0..<questions.count, id: \.self) {index in
                        if let mcq = questions[index] as? MCQ {
                            MCQBreakdownComponent(questions: $questions, position: index, question: mcq)
                                .padding([.horizontal, .bottom])
                        }
                        if let saq = questions[index] as? SAQ {
                            SAQBreakdownComponent(questions: $questions, position: index, shortQuestion: saq)
                                .padding([.horizontal, .bottom])
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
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

private struct MCQBreakdownComponent: View {
    @Binding var questions: [any Question]
    let position: Int
    var question: MCQ
    
    private var responsePercentages: [String:Float] {
        var totalResponses = question.responses.values.reduce(0, +)
        if totalResponses == 0 { totalResponses = 1 }
        return Dictionary(uniqueKeysWithValues: question.responses.map { key, value in
            (key, (Float(value) / Float(totalResponses) * 100))
        })
    }
    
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
            Chart(question.answerChoices, id:\.self) { choice in
                BarMark (
                    x: .value("Percentage", responsePercentages[choice] ?? 0),
                    y: .value("Choice", choice)
                )
                .foregroundStyle(by: .value("Choice", choice))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .annotation(position: .trailing) {
                    Text(verbatim:
                        String(format: "%.2f", responsePercentages[choice] ?? 0) + "%").font(.caption)
                }
            }
            .frame(width: UIScreen.main.bounds.width * 0.8, height: UIScreen.main.bounds.width * 0.8)
        }
        .padding()
        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
        .cornerRadius(15)
    }
}

private struct SAQBreakdownComponent: View {
    @Binding var questions: [any Question]
    let position: Int
    var shortQuestion: SAQ
    var answer: String = ""
    @State var more = false
    @State var maxHeight: CGFloat = 300
    var body: some View {
        VStack {
            HStack {
                Text("\(shortQuestion.question)")
                    .bold()
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
            }
            Divider()
            .padding(.horizontal)
            
            ScrollView() {
                ForEach(Array(shortQuestion.responses.enumerated()), id: \.offset) { index, formResponse in
                    if formResponse.response != "" {
                        HStack {
                            Text("\(formResponse.response)")
                                .padding()
                                .font(.callout)
                                .bold()
                            Spacer()
                        }
                        .background(.white)
                        .cornerRadius(20)
                        .padding(.bottom)
                    }

                }
            }
            
            if more {
                Button("Less") {
                    more = false
                    maxHeight = 300
                }
            } else {
                Button("More") {
                    more = true
                    maxHeight = .infinity
                }
            }
        }
        .padding()
        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
        .cornerRadius(15)
        .frame(maxHeight: maxHeight)
        .animation(.default, value: more)
    }
}

//#Preview {
//    let mcqQuestion = MCQ(
//        question: "What is the capital of France?",
//        answerChoices: ["Paris", "London", "Berlin", "Rome"],
//        selectedChoice: "",
//        correctChoice: "Paris",
//        isRequired: true,
//        responses: ["Paris": 21, "London": 32, "Berlin": 11, "Rome": 3]
//    )
//    
//    let saqQuestion = SAQ(
//        question: "Describe the process of photosynthesis.",
//        answer: "",
//        isRequired: false,
//        responses: [
//            "It is the process by which green plants make their food.",
//            "Plants use sunlight to convert carbon dioxide into oxygen.",
//            "It is a type of flavor of ice cream that is very yummy yummy.",
//            "What we didn't learn this in class???",
//            "Photosynthesis happens in the chloroplasts.",
//            "It provides energy for the plant to grow.",
//            "I think it's something about plants and light.",
//            "Can’t remember, maybe something related to biology?",
//            "Plants make food using sunlight and water."
//        ]
//    )
//    
//    // Initialize CustomForm with the mock questions
//    let customForm: CustomForm
//    do {
//        customForm = try CustomForm(
//            id: UUID(),
//            formTitle: "Sample Quiz",
//            questions: [mcqQuestion, saqQuestion]
//        )
//    } catch {
//        fatalError("Failed to create CustomForm: \(error)")
//    }
//    
//    IndividualFormBreakdownView(form: customForm)
//}
