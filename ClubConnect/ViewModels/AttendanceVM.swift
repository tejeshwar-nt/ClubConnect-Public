//
//  AttendanceVM.swift
//  SBE-Internal
//
//  Created by Akshat Shenoi on 11/10/24.
//

import Foundation
import Firebase
import FirebaseAuth

extension AttendanceView {
    @Observable
    class AttendanceVM: ObservableObject {
        func fetchEvents() async throws -> [Event] {
            let docs = try await Firestore.firestore().collection("events").getDocuments()
            let events = docs.documents.compactMap {try? $0.data(as: Event.self)}
            return events
        }
    }
}
