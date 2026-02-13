//
//  SignupView.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 9/10/24.
//
import SwiftUI

struct SignupView: View {
    @State private var signInNavigationLinkActive: Bool = false
    @EnvironmentObject var userVM : UserVM
    @State var email : String = ""
    @State var password : String = ""
    @State var password_confirmed : String = ""
    @State var isSignedUp = false
    @State var showNextSteps: Bool = false
    
    var body: some View {
        // First create a navigation stack with one link to take the user to the CalendarView when they're done signing up and also one link for if they want to log in instead which will take them to the LoginView
        // Add 3 text fields for the user to enter their email, password and a password confirmation and a signup button that will call a function from the viewmodel to sign the user up
        // *Use securefield for the password
        // Add an area to display the error message from the ViewModel
        // Also add a button for people who are already a member that will take them to the login view
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                // Add 2 text fields for the user to enter their email and password and a login button that will call a function from the viewmodel to log the user in
                // *Use securefield for the password
                // Add an area to display the error message from the ViewModel
                // Also add a button for people who aren't a member that will take them to the signup view
                
                Image("LogoV1.5")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(20)
                    .padding(20)
                
                Text("Create an account")
                    .font(.title2)
                    .bold()
//                    .padding(.bottom, 20)

                if showNextSteps {
                    
                }
                Text(userVM.errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .bold()
                
                
                VStack(alignment: .leading) {
                    TextField("Email*", text: $email)
                        .padding()
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .foregroundStyle(.textPrimary)
                        .background(.backgroundTextfield)
                        .cornerRadius(10)
                    
                    Text("* Must be your university .edu email")
                        .font(.caption)
                }
                
                SecureField("Password", text: $password)
                    .padding()
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .foregroundStyle(.textPrimary)
                    .background(.backgroundTextfield)
                    .cornerRadius(10)
                
                SecureField("Confirm password", text: $password_confirmed)
                    .padding()
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .foregroundStyle(.textPrimary)
                    .background(.backgroundTextfield)
                    .cornerRadius(10)
                
                
                NavigationLink(destination: NameSelectView(email: email), isActive: self.$signInNavigationLinkActive) {
                    EmptyView()
                }                        .navigationBarBackButtonHidden(true)
                
                Button(action: {
                    showNextSteps.toggle()
                    if userVM.signUp(email: email, password: password, password_confirmed: password_confirmed) {
                        isSignedUp = true
                    }
                }, label: {
                    Text("Sign up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(.white)
                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                        .cornerRadius(10)
                })

                
                HStack {
                    Text("Already a member?")
                    NavigationLink {
                        LoginView()
                    } label: {
                        Text("Log-in")
                            .underline()
                    }
                }
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
                
        }
        .onChange(of: userVM.isSignedUp) { _, newValue in
            if newValue {
                self.signInNavigationLinkActive = true
            }
        }

        .padding()
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    SignupView()
        .environmentObject(UserVM())
}

