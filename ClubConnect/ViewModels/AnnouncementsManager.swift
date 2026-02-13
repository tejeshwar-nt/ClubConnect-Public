//
//  AnnouncementsManager.swift
//  ClubConnect
//
//  Created by Gustavo Garfias on 10/11/2024.
//

import Foundation
import Firebase
import FirebaseFirestore

@Observable
class AnnouncementsManager {
    var announcements: [CCAnnouncement] = []
    
    static var shared = AnnouncementsManager()
    
    private let baseRef = Firestore.firestore().collection("announcements")
    
    private init() {
    }
    
    func fetchAnnouncements() async throws {
        let documents = try await baseRef.getDocuments()
        announcements = documents.documents.compactMap { try? $0.data(as: CCAnnouncement.self) }
    }
    
    func saveAnnouncement(_ announcement: CCAnnouncement) {
        do {
            try baseRef.addDocument(from: announcement)
            guard !self.announcements.contains(announcement) else { return }
            DispatchQueue.main.async {
                self.announcements.append(announcement)
            }
        } catch {
            print("Error saving announcement: \(error.localizedDescription)")
        }
    }
}
