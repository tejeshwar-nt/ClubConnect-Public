//
//  NameSelectorVM.swift
//  ClubConnect
//
//  Created by Sameer Arora on 10/1/24.
//

import Firebase
import FirebaseAuth

extension NameSelectView {
    @Observable
    class NameSelectViewModel: ObservableObject {
        // Create a signup function to be called that will take in the email, password and password confirmation input and update a variable if the user was signed up (Take a look at firebase documentation for email/password signup for iOS)
        // Within the function add guards to ensure the email ends in @gatech.edu, that fields aren't empty and the passwords match
        // Make sure to have a variable for the error message so you can let the user know any mistakes they made
        var errorMessage = ""
        
        func saveNames(first_name: String, last_name: String) -> Bool {
            guard !first_name.isEmpty, !last_name.isEmpty else {
                errorMessage = "Please fill in all fields."
                return false
            }
            //TODO: Save first/last name in User object
            return true
        }
    }
}
