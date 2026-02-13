//
//  AllFormsView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 11/8/24.
//

import SwiftUI

struct ViewFormsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userVM : UserVM
    @State var addForm = false
    @State var forms : [CustomForm] = []
    @Binding var selectedForm : CustomForm?
    var body: some View {
        NavigationStack {
            if forms.count == 0 {
                
                Text("You haven't published any forms yet!")
                    .bold()
                    .font(.callout)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            if userVM.currentUser?.adminRole == true {
                                Button {
                                    addForm.toggle()
                                } label: {
                                    Image(systemName: "plus")
                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                }
                            }
                        }
                        
                    }
                
            } else {
                ScrollView {
                    ForEach(0..<userVM.allForms.count, id: \.self) {index in
                        Button {
                            selectedForm = userVM.allForms[index]
                            dismiss()
                        } label: {
                            ListItemFormView(form: userVM.allForms[index])
                                .padding([.bottom, .horizontal])
                        }
                        .foregroundStyle(.black)
                        
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        if userVM.currentUser?.adminRole == true {
                            Button {
                                addForm.toggle()
                            } label: {
                                Image(systemName: "plus")
                                    .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            }
                        }
                    }
                    
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Text("Cancel")
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                        }
                    }
                }
                .background {
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color(red: 200/255, green: 240/255, blue: 255/255), location: 0.25), // First color at 25%
                            .init(color: .white, location: 0.50) // Second color starting from 25%
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .edgesIgnoringSafeArea(.all)
                }
                .navigationTitle("Your Published Forms")
                
            }
            
            
        }
        .onAppear {
            Task {
                do {
                    forms = try await userVM.getAllForms()
                } catch {
                    print("ERROR: getting all forms")
                }
            }
        }
        
        
        .fullScreenCover(isPresented: $addForm) {
            CreateFormView(allForms: $forms)
            
        }
    }
        
}

private struct ListItemFormView: View {
    @EnvironmentObject var userVM : UserVM
    var form: CustomForm
    @State var submitFormView = false
    var body: some View {
        ZStack {
            Color(UIColor.secondarySystemBackground)
                .cornerRadius(15)
                .shadow(radius: 2)
            Button {
                submitFormView.toggle()
            } label: {
                HStack {
                    VStack {
                        Text(form.formTitle)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(form.creationDate.formatted(date: .long, time: .omitted))
                            .font(.callout)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                }
                .padding()
            }
                .foregroundStyle(.black)
                .fullScreenCover(isPresented: $submitFormView) {
                    IndividualFormView(form: form)

                }
            
        }
        
    }
}
//
//#Preview {
//    AllFormsView()
//}
