//
//  TagManager.swift
//  ClubConnect
//
//  Created by Gustavo Garfias on 12/11/2024.
//

import Foundation
import Firebase
import FirebaseFirestore
import SwiftUI

@Observable
class TagManager {
    static let shared = TagManager()
    private let db = Firestore.firestore()
    
    var tags: [Tag] = []
    var colors: [String: Color] = [:]
    
    private init() {
    }
    
    func fetchTags() async throws {
        let snapshot = try await db.collection("tags").getDocuments()
        DispatchQueue.main.async {
            self.tags = snapshot.documents.compactMap { try? $0.data(as: Tag.self) }
            for tag in self.tags {
                self.colors[tag.id] = tag.color
            }
        }
    }
}
