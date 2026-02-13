//
//  GetValInDoc.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 11/12/24.
//

import Foundation
import FirebaseFirestore

struct GetValInDoc {
    
    static func getDocumentReference(collection: String, documentID: String) -> DocumentReference {
        let db = Firestore.firestore()
        return db.collection(collection).document(documentID)
    }
    
    static func getFieldInDocString(documentRef: DocumentReference, fieldName: String) async throws -> String{
        do {
            let snapshot = try await documentRef.getDocument()
            guard snapshot.exists else {
                throw NSError(domain: "FirestoreError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Document does not exist"])
            }
            guard let value = snapshot.get(fieldName) as? String else {
                throw NSError(domain: "FirestoreError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Field not found or is of unexpected type"])
            }
            return value
        } catch {
            throw error
        }
    }
    
    static func getFieldInDoc(documentRef: DocumentReference, fieldName: String, completion: @escaping (Result<String, Error>) -> Void) {
        documentRef.getDocument { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let snapshot = snapshot, snapshot.exists else {
                let error = NSError(domain: "FirestoreError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Document does not exist"])
                completion(.failure(error))
                return
            }
            guard let value = snapshot.get(fieldName) as? String else {
                let error = NSError(domain: "FirestoreError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Field not found or is of unexpected type"])
                completion(.failure(error))
                return
            }
            completion(.success(value))
        }
    }
    
    
    static func getFieldInDocDate(documentRef: DocumentReference, fieldName: String, completion: @escaping (Result<Date, Error>) -> Void) {
        documentRef.getDocument { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let snapshot = snapshot, snapshot.exists else {
                let error = NSError(domain: "FirestoreError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Document does not exist"])
                completion(.failure(error))
                return
            }
            guard let value = snapshot.get(fieldName) as? Date else {
                let error = NSError(domain: "FirestoreError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Field not found or is of unexpected type"])
                completion(.failure(error))
                return
            }
            completion(.success(value))
        }
    }
    
    static func getFieldInDocInt(documentRef: DocumentReference, fieldName: String) async throws -> Int {
        do {
            let snapshot = try await documentRef.getDocument()
            guard snapshot.exists else {
                throw NSError(domain: "FirestoreError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Document does not exist"])
            }
            guard let value = snapshot.get(fieldName) as? Int else {
                throw NSError(domain: "FirestoreError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Field not found or is of unexpected type"])
            }
            return value
        } catch {
            throw error
        }
    }
    
    static func getFieldInDocDate(documentRef: DocumentReference, fieldName: String) async throws -> Date {
        do {
            let snapshot = try await documentRef.getDocument()
            guard snapshot.exists else {
                throw NSError(domain: "FirestoreError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Document does not exist"])
            }
            guard let value = snapshot.get(fieldName) as? Date else {
                throw NSError(domain: "FirestoreError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Field not found or is of unexpected type"])
            }
            return value
        } catch {
            throw error
        }
    }
    
    
    
}
