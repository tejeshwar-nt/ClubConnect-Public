//
//  SignupVM.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 9/10/24.
//
import Firebase
import FirebaseAuth

extension SignupView {
    @Observable
    class SignupViewModel: ObservableObject {
        var errorMessage: String?
        var successfulAuth : Bool = false
        var isSignedUp = false

        func signUp(email: String, password: String, password_confirmed: String) -> Bool {
            guard !email.isEmpty, !password.isEmpty, !password_confirmed.isEmpty else {
                errorMessage = "Please fill in all fields."
                return false
            }
            
            guard email.hasSuffix("@gatech.edu") else {
                errorMessage = "Must use a @gatech.edu email."
                return false
            }
            
            guard password == password_confirmed else {
                errorMessage = "Passwords do not match."
                return false
            }
            
            Auth.auth().createUser(withEmail: email, password: password) {authResult, error in
                if let error = error {
                    self.errorMessage = "\(error.localizedDescription)"
                } else {
                    // Send email verification
                    if let user = authResult?.user {
                        user.sendEmailVerification { error in
                            if let error = error {
                                self.errorMessage = "Error sending email verification: \(error.localizedDescription)"
                            } else {
                                self.errorMessage = "Check your email for the verification link."
                                Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { timer in
                                    // Check if the user's email is verified
                                    user.reload { [weak self] error in
                                        if let error = error {
                                            print("Error reloading user: \(error.localizedDescription)")
                                        } else if user.isEmailVerified {
                                            // Email is verified, invalidate the timer and add user data to Firestore
                                            timer.invalidate()
                                            //self?.addUserToFirestore(user)
                                            self?.isSignedUp = true
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        // Handle the case where authResult?.user is nil
                        self.errorMessage = "Error: Auth result user is nil."
                    }
                }
            }
            
            return successfulAuth
        }
    }
}
