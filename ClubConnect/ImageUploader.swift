//
//  ImageUploader.swift
//  ClubConnect
//
//  Created by Nix Pham on 9/23/24.
//
import SwiftUI
import Firebase
import FirebaseStorage
import UIKit

class ImageUploader {
    
    private let storage = Storage.storage()
    private let db = Firestore.firestore()
    
    func uploadImage(image: UIImage, forUser userId: String, eventId: String?, completion: @escaping (Result<String, Error>) -> Void) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "ImageConversion", code: 0, userInfo: [NSLocalizedDescriptionKey: "Image conversion failed."])))
                return
            }
                
        let storageRef = storage.reference().child("images/\(userId)/\(UUID().uuidString).jpg")
                
        storageRef.putData(imageData, metadata: nil) { metadata, error in
            if let error = error {
                completion(.failure(error))
                return
            }
                
            storageRef.downloadURL { url, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                        
                guard let downloadURL = url?.absoluteString else {
                    completion(.failure(NSError(domain: "URLRetrieval", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to retrieve download URL."])))
                    return
                }
                        
                if let eventId = eventId {
                    self.db.collection("events").document(eventId).setData(["imageUrl": downloadURL], merge: true) { error in
                        if let error = error {
                            completion(.failure(error))
                        } else {
                            completion(.success(downloadURL))
                        }
                    }
                } else {
                    self.db.collection("users").document(userId).setData(["profileImage": downloadURL], merge: true) { error in
                        if let error = error {
                            completion(.failure(error))
                        } else {
                            completion(.success(downloadURL))
                        }
                    }
                }
            }
        }
    }
}

