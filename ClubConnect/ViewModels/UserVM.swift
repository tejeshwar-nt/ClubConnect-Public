//
//  UserVM.swift
//  ClubConnect
//
//  Created by Suraj Mehrotra on 9/14/24.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

@MainActor
public class UserVM: ObservableObject {
    var isLoggedIn: Bool = false
    var successfulAuth : Bool = false
    var isSignedUp = false
    @Published var userSession: FirebaseAuth.User?
    @Published var currentUser: User?
    @Published var errorMessage : String = ""
    var hasError : Bool = false
    private let storage = Storage.storage()
    private let db = Firestore.firestore()
    @Published var tags: [Tag] = []
    @Published var allForms : [CustomForm] = []
    
    init() {
        self.userSession = Auth.auth().currentUser
        Task {
            await fetchUser()
            allForms = try await getAllForms()
        }
    }
    
    func fetchUser() async {
        guard let uid = userSession?.uid else { return }
            guard let snapshot = try? await db.collection("users").document(uid).getDocument() else { return }
            self.currentUser = try? snapshot.data(as: User.self)
        
        print("Current user:\(self.userSession)")
        print("Current user:\(String(describing: self.currentUser))")
    }
    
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
//                                        self?.addUserToFirestore(user)
                                        self?.isSignedUp = true
                                        self?.userSession = user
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
    
    func createDocument(firstName: String, lastName: String, image: String, email: String) {
        if let user = userSession {
            do {
                let user = User(id: user.uid, firstName: firstName, lastName: lastName, profileImage: image, email: email)
                let encodedUser = try Firestore.Encoder().encode(user)
                Task {
                    try? await Firestore.firestore().collection("users").document(user.id).setData(encodedUser)
                    await fetchUser()
                }
            } catch {
                print("ERROR")
            }
        }
    }
    
    // Function to handle login
    func login(email: String, password: String) async throws {

        // Ensures fields are not blank and email ends with @gatech.edu
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            return
        }

        guard email.hasSuffix("@gatech.edu") else {
            errorMessage = "Email must end with @gatech.edu."
            return
        }
        
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.userSession = result.user
            guard let snapshot = try? await db.collection("users").document(userSession?.uid ?? "").getDocument() else { return }
            await fetchUser()
        } catch {
            print("DEBUG: Failed to log in with error \(error.localizedDescription)")
        }
    }
    
    func updateUserData() -> Void {
        db.collection("users").document(currentUser!.id).getDocument { (document, error) in
            
            guard let document = document, document.exists,
                  let user = try? document.data(as: User.self)
            else { return }
            self.currentUser! = user
            
        }
        
    }
    
    func saveForm(_ form: CustomForm) async throws {
        try await db.collection("forms").document(form.id.uuidString).setData(from: form)
        allForms = try await getAllForms()
    }
    
    func updateForm(form : CustomForm, wrappers: [QuestionWrapper]) async throws {
        
        let documentRef = db.collection("forms").document(form.id.uuidString)
        let wrappersData = try wrappers.map { wrapper -> [String: Any] in
                let jsonData = try JSONEncoder().encode(wrapper)
                guard let dictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
                    throw NSError(domain: "SerializationError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to serialize wrapper"])
                }
                return dictionary
            }

            // Update Firestore with the converted data
            try await documentRef.updateData([
                "questionWrappers": wrappersData
            ])
        allForms = try await getAllForms()
    }
    
    func retrieveForm(id: UUID) async throws -> CustomForm {
            let snapshot = try await db.collection("forms").document(id.uuidString).getDocument()
            return try snapshot.data(as: CustomForm.self)
    }
    
    func getAllForms() async throws -> [CustomForm] {
            let snapshot = try await db.collection("forms").getDocuments()
    
//            return try snapshot.documents.map { try $0.data(as: CustomForm.self) }
        return try snapshot.documents.map { document in
                    // 1. Get the raw data
                    let rawData = document.data()
                    
                    // 2. Convert to CustomForm
                    let form = try document.data(as: CustomForm.self)
                    
                    return form
                }
        }
    
    func storeTag(_ tag: Tag) {
        do {
            let tagData = try Firestore.Encoder().encode(tag)
            db.collection("tags").document(tag.id).setData(tagData) { error in
                if let error = error {
                    print("Error saving event to Firestore: \(error.localizedDescription)")
                } else {
                    self.fetchTags()
                    print("Event successfully saved to Firestore!")
                }
            }
        } catch {
            print("Error encoding event: \(error.localizedDescription)")
        }
    }
    
    func removeTag(_ tag: Tag) async {
            // Delete from Firestore
//        db.collection("tags").document(tag.id.uuidString).delete { error in
//                if let error = error {
//                    print("Error deleting tag: \(error)")
//                    return
//                }
//
//                // Remove from the local array if deletion from Firestore succeeds
//                DispatchQueue.main.async {
//                    self.tags.removeAll { $0.id == tag.id }
//                }
//            }
        do {
            try await db.collection("tags").document(tag.id).delete()
            fetchTags()
          print("Document successfully removed!")
        } catch {
          print("Error removing document: \(error)")
        }
        }
    
    func fetchTags() {
            db.collection("tags").getDocuments { (snapshot, error) in
                if let error = error {
                    print("Error fetching tags: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("No documents found")
                    return
                }
                
                self.tags = documents.compactMap { doc -> Tag? in
                    let data = doc.data()
                    guard let name = data["name"] as? String,
                          let weight = data["weight"] as? Int else {
                        return nil
                    }
                    
                    return Tag(id: doc.documentID, name: name, weight: weight)
                }
            }
        }
    
    static func getTagDocumentReference(tagId: String) -> DocumentReference {
        return Firestore.firestore().collection("tags").document(tagId)
    }
    
    func updateUserDatabase(updatedUser: User) {
        try? db.collection("users").document(currentUser!.id).setData(from: updatedUser)
        self.currentUser = updatedUser
    }
    
    func loadUserProfile() {
        guard let user = Auth.auth().currentUser else { return }
//        self.currentUser!.uid = UUID(uuidString: user.id) ?? UUID()
        updateUserData()

//            db.collection("users").document(user.uid).getDocument { document, error in
//                if let document = document, document.exists {
//                    self.nickname = document.get("name") as? String ?? ""
//                    print(self.nickname)
//                    self.email = user.email ?? ""
//
//                    let pfpRef = Storage.storage().reference(withPath: document.get("avatar") as? String ?? "")
//                    pfpRef.getData(maxSize: 1 * 1024 * 1024) { data, error in
//                        if let data = data {
//                            self.avatar = UIImage(data: data) ?? UIImage(systemName: "person.circle.fill")!
//                        }
//                    }
//                }
//            }
    }
    
    func deleteUserAccount() {
        guard let user = Auth.auth().currentUser else { return }
        user.delete { error in
            if let error = error {
                self.hasError = true
                self.errorMessage = "Error: " + error.localizedDescription
            } else {
                self.hasError = false
                return
            }
        }
    }

    func signOut() {
        let firebaseAuth = Auth.auth()
        do {
          try firebaseAuth.signOut()
            self.currentUser = nil
            self.userSession = nil
        } catch let signOutError as NSError {
          print("Error signing out: %@", signOutError)
        }
    }
    

    
    func uploadImage(firstName: String, lastName: String, email: String, image: UIImage) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return
        }
        let userId = Auth.auth().currentUser?.uid ?? ""
        let storageRef = storage.reference().child("users/\(userId)/profileImage\(UUID().uuidString).jpg")
        
        storageRef.putData(imageData, metadata: nil) { metadata, error in
            if error != nil {
                return
            }
            
            storageRef.downloadURL { url, error in
                if error != nil {
                    return
                }
                
                guard let downloadURL = url?.absoluteString else {
                    return
                }
                
                self.createDocument(firstName: firstName, lastName: lastName, image: downloadURL, email: email)
            }
        }
    }
    
    func editImage(firstName: String, lastName: String, email: String, image: UIImage) {
        let imageUploader = ImageUploader()
        let userId = Auth.auth().currentUser?.uid ?? ""
        
        imageUploader.uploadImage(image: image, forUser: userId, eventId: nil) { result in
            switch result {
            case .success(let url):
                print("Uploaded Image!")
                self.currentUser?.profileImage = url
            case .failure(let error):
                print("Image upload failed: \(error.localizedDescription)")
            }
        }
        
    }
    
    func editNickName(firstName: String, lastName: String) async  {
        var first: String = firstName
        var last: String = lastName
        if firstName.isEmpty {
            first = self.currentUser!.firstName
        }
        
        if lastName.isEmpty {
            last = self.currentUser!.lastName
        }
            
        do {
            let userId = Auth.auth().currentUser?.uid ?? ""
            try? await db.collection("users").document(userId).updateData(["firstName": first, "lastName": last])
            await fetchUser()
        }
    }
    
    func editPassword(currentPassword: String, newPassword: String) async  {
        //TODO: Add password changing functionality
//        do {
//            let userId = Auth.auth().currentUser?.uid ?? ""
//            try? await db.collection("users").document(userId).updateData(["firstName": firstName, "lastName": lastName])
//            await fetchUser()
//        }
    }
    
    static func fetchUser(withId id: String) async -> User? {
        let db = Firestore.firestore()
        
        guard !id.isEmpty else { return nil }
        guard let snapshot = try? await db.collection("users").document(id).getDocument() else { return nil }
        return try? snapshot.data(as: User.self)
    }
}
