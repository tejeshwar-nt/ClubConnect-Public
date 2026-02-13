//
//  LoginVM.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 9/10/24.
//
import Firebase
import FirebaseAuth

extension LoginView {
    @Observable
    class LoginViewModel {
        var errorMessage: String?
        var isLoggedIn: Bool = false

        
        
        // Function to handle login
        func login(email: String, password: String) {

            // Ensures fields are not blank and email ends with @gatech.edu
            guard !email.isEmpty, !password.isEmpty else {
                errorMessage = "Please fill in all fields."
                return
            }

            guard email.hasSuffix("@gatech.edu") else {
                errorMessage = "Email must end with @gatech.edu."
                return
            }

            Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }

                // Succesful login
                self?.errorMessage = nil
                self?.isLoggedIn = true
                print("User logged in successfully.")
            }
        }
    }
}
