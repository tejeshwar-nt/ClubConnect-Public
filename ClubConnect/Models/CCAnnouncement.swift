//
//  CCAnnouncement.swift
//  ClubConnect
//
//  Created by Gustavo Garfias on 10/11/2024.
//

import Foundation
import FirebaseFirestore

struct CCAnnouncement: Identifiable, Hashable, Codable {
    let author: String
    let title: String
    let date: Date
    var id: String = UUID().uuidString
    var clubIcon: String = "questionmark.circle.fill"
    var description: String = 
    """
    """
    var groups : [String] = []
    var clubID: String = ""
    var isFormAvaliable: Bool = false
    
    func getTimeDifference() -> String {
        let timeInterval = Calendar.current.dateComponents([.year, .day, .hour, .minute], from: date, to: .now)
        if let days = timeInterval.day, days > 0 {
            if days < 30 {
                return "\(days)d ago"
            } else {
                if days / 30 > 5 {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "MM/dd/yyyy"
                    return formatter.string(from: date)
                } else {
                    if days / 30 == 1 {
                        return "\(days / 30) month ago"
                    } else {
                        return "\(days / 30) months ago"
                    }
                }
            }
            } else if let hours = timeInterval.hour, hours > 0 {
                return "\(hours)h ago"
            } else if let minutes = timeInterval.minute, minutes > 0 {
                return "\(minutes)m ago"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd/yyyy"
                return formatter.string(from: date)
            }
    }
    
    static var testAnnouncements: [CCAnnouncement] = [
        .init(author: "Johnny Appleseed", title: "Kick Off!!!", date: Calendar.current.date(from: DateComponents(year: 2024, month: 8, day: 20)) ?? Date()),
        .init(author: "Alice Wonder", title: "Welcome Meeting", date: Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 5)) ?? Date()),
        .init(author: "Bob Stone", title: "Midterm Review", date: Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 15)) ?? Date()),
        .init(author: "Johnny Appleseed", title: "Fall Fest", date: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 1)) ?? Date()),
        .init(author: "Alice Wonder", title: "Guest Speaker Event", date: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10)) ?? Date()),
        .init(author: "Bob Stone", title: "Project Showcase", date: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 20)) ?? Date()),
        .init(author: "Johnny Appleseed", title: "Thanksgiving Potluck", date: Calendar.current.date(from: DateComponents(year: 2024, month: 11, day: 15)) ?? Date()),
        .init(author: "Alice Wonder", title: "End-of-Semester Celebration", date: Calendar.current.date(from: DateComponents(year: 2024, month: 12, day: 1)) ?? Date()),
        .init(author: "Bob Stone", title: "Final Exam Prep", date: Calendar.current.date(from: DateComponents(year: 2024, month: 12, day: 10)) ?? Date()),
        .init(author: "Johnny Appleseed", title: "Holiday Gathering", date: Calendar.current.date(from: DateComponents(year: 2024, month: 12, day: 15)) ?? Date())
    ]
    
}

extension CCAnnouncement {
    static let DEFAULT = CCAnnouncement(author: "Johnny Appleseed", title: "Kick Off!!!", date: Calendar.current.date(from: DateComponents(year: 2024, month: 8, day: 20)) ?? Date())
}
