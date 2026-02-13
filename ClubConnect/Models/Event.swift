//
//  Event.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 9/19/24.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

struct Event : Codable, Identifiable, Equatable {
    var id: String {
        get {
            return uid.uuidString
        }
        set {
            self.uid = UUID(uuidString: newValue) ?? UUID()
        }
    }
    var uid: UUID
    var name: String
    var eventDate: Date
    var endDate: Date
    var location: String
    var startTime : Date
    var endTime : Date
    var eventImage : String
    var eventDescription : String
    var eventTags : [String]
    var rsvpUsers : [String]
    var clubID: String
    var isRecurring: Bool
    var daysRecuring: [Bool]
    var selectedTag: DocumentReference
    var isOnline: Bool
    var attachedCustomForm: CustomForm?
    var attachedFormLink: String
    var originalEventID: String?
    static func == (lhs: Event, rhs: Event) -> Bool {
        return lhs.uid == rhs.uid
    }
}

extension Event {
    static let example: Event = Event(
        uid: UUID(),
        name: "Event",
        eventDate: Date(),
        endDate: Date().addingTimeInterval(3600),
        location: "CULC 123",
        startTime: Date(),
        endTime: Date().addingTimeInterval(3600),
        eventImage: "",
        eventDescription: "Some description",
        eventTags: [],
        rsvpUsers: [],
        clubID: "",
        isRecurring: false,
        daysRecuring: [],
        selectedTag: Firestore.firestore().collection("tags").document(""),
        isOnline: false,
        attachedFormLink: "")
}
