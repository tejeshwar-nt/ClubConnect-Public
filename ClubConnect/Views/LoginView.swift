//
//  LoginView.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 9/10/24.
//
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var userVM : UserVM
    @State private var email: String = ""
    @State private var password: String = ""


    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image("LogoV1.5")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(20)
                    .padding(20)
                
                //  Title
                Text("Login To Your Account")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 20)

                //  Text fields for the user to enter their email and password
                VStack(alignment: .leading, spacing: 5) {
                    TextField("Email*", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(.backgroundTextfield)
                        .foregroundStyle(.textPrimary)
                        .cornerRadius(8)

                    Text("*Must be your gatech.edu email")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }

                VStack(alignment: .leading, spacing: 5) {
                    SecureField("Password", text: $password)
                        .padding()
                        .background(.backgroundTextfield)
                        .foregroundStyle(.textPrimary)
                        .cornerRadius(8)
                }


                // Login button
                Button(action: {
                    Task {
                        try await userVM.login(email: email, password: password)
                    }
                    userVM.isLoggedIn = true
                }) {
                    Text("Log In")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                        .cornerRadius(8)
                }
                .padding(.top, 20)

                // Button for people who aren't a member that will take them to the signup view
                HStack {
                    Text("Not a member?")
                        .font(.callout)
                        .foregroundColor(.gray)

                    NavigationLink(destination: SignupView()) {
                        Text("Sign up")
                            .font(.callout)
                            .bold()
                            .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                    }
                    .navigationBarBackButtonHidden(true)
                }
                .padding(.top, 10)

                Spacer()
            }
            .padding()
            .fullScreenCover(isPresented: $userVM.isLoggedIn) {
                ContentView()
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(UserVM())
}
