//
//  NameSelectView.swift
//  ClubConnect
//
//  Created by Sameer Arora on 9/24/24.
//

import SwiftUI

struct NameSelectView: View {
    @EnvironmentObject var userVM : UserVM
    @State var first_name : String = ""
    @State var last_name: String = ""
    @State var navigate = false
    let email: String
    
    var body: some View {
        NavigationStack {
            HStack(alignment: .center) {
                Spacer()
                VStack(spacing: 20) {
                    Text("Great, your e-mail has been confirmed! \n Let’s finish creating your profile:")
                        .multilineTextAlignment(.center)
                        .lineLimit(5)
                        .font(.callout)
                    
                    TextField("First Name", text: $first_name)
                        .padding()
                        .keyboardType(.default)
                        .autocapitalization(.words)
                        .foregroundStyle(.textPrimary)
                        .background(.backgroundTextfield)
                        .cornerRadius(10)
                    
                    TextField("Last Name", text: $last_name)
                        .padding()
                        .keyboardType(.default)
                        .autocapitalization(.words)
                        .foregroundStyle(.textPrimary)
                        .background(.backgroundTextfield)
                        .cornerRadius(10)
                    
                    NavigationLink(destination: ImagePickerView(first_name: first_name, last_name: last_name, email: email), isActive: $navigate) {
                        Text("Continue")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.white)
                            .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                            .cornerRadius(50)
                    }
                }
                .frame(maxHeight: .infinity)
                Spacer()
            }
            .frame(maxHeight: .infinity)
            .navigationBarBackButtonHidden(true)
        }
        .padding()
    }
}

#Preview {
    NameSelectView(first_name: "Sameer", last_name: "Arora", navigate: false, email: "sameer@gatech.edu")
        .environmentObject(UserVM())
}
