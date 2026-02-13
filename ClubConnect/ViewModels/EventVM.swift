//
//  EventVM.swift
//  ClubConnect
//
//  Created by Akanksh Bandaru on 9/24/24.
//

import Firebase
import FirebaseAuth
import FirebaseFirestore

struct DayMonthYear: Hashable {
    let day: Int
    let month: Int
    let year: Int
    
    init(date: Date) {
        let components = Calendar.current.dateComponents([.day, .month, .year], from: date)
        self.day = components.day ?? 0
        self.month = components.month ?? 0
        self.year = components.year ?? 0
    }
    
    init(day: Int, month: Int, year: Int) {
        self.day = day
        self.month = month
        self.year = year
    }
}
@Observable
class EventViewModel {
    var eventsByDate = [DayMonthYear: [Event]]()
    private let db = Firestore.firestore()
    let calendar = Calendar.current
    var selectedTags: [String] = []
    
    func storeEventFirestore(_ event : Event) {
        do {
            var eventData = try Firestore.Encoder().encode(event)
            db.collection("events").document(event.uid.uuidString).setData(eventData) { error in
                if let error = error {
                    print("Error saving event to Firestore: \(error.localizedDescription)")
                } else {
                    print("Event successfully saved to Firestore!")
                    
                    self.saveEventLocally(event)
                }
            }
        } catch {
            print("Error encoding event: \(error.localizedDescription)")
        }
    }
    
    
    
    func getEventFirestore(_ event : Event) -> Void {
        db.collection("events").document(event.uid.uuidString).getDocument { (document, error) in
            guard let document = document,
                  document.exists,
                  let event = try? document.data(as: Event.self)
            else { return }
        }
    }
    
    static func fetchEvent(_ eventID: String) async throws -> Event {
//        func retrieveForm(id: UUID) async throws -> CustomForm {
//                let snapshot = try await db.collection("forms").document(id.uuidString).getDocument()
//                return try snapshot.data(as: CustomForm.self)
//        }
        let db = Firestore.firestore()
        let snapshot = try await db.collection("events").document(eventID).getDocument()
        let event = try snapshot.data(as: Event.self)
        return event
    }
    
    func fetchEventsWithinDate(startDate : Date, endDate : Date) async throws {
        let snapshot = try await db.collection("events")
            .whereField("eventDate", isGreaterThanOrEqualTo: startDate)
            .whereField("eventDate", isLessThanOrEqualTo: endDate)
            .getDocuments()/* { (snapshot, error) in*/
        
        print("Fetched events within date range: \(startDate) to \(endDate)")
        
        let events = snapshot.documents.compactMap {
            do {
                let event = try $0.data(as: Event.self)
                return event
            } catch {
                print("Error decoding event: \(error.localizedDescription) - \($0.data()["name"] ?? "No name"), \($0.data()["uid"] ?? "No UID")")
                return nil
            }
        }
        let multipliedEvents = self.multiplyRecurringEvents(events)
        for event in multipliedEvents {
            saveEventLocally(event)
        }
    }
    
    func saveEventLocally(_ event: Event) {
        let components = self.calendar.dateComponents([.day, .month, .year], from: event.eventDate)
        if let day = components.day, let month = components.month, let year = components.year {
            let eventDay = DayMonthYear(day: day, month: month, year: year)
            DispatchQueue.main.async {
                if !self.eventsByDate[eventDay, default: []].contains(where: { $0.id == event.id || $0.name == event.name }) {
                    self.eventsByDate[eventDay, default: []].append(event)
                }
            }
        }
    }
    
    func fetchEventsFromDate(startDate : Date) {
        db.collection("events")
            .whereField("eventDate", isEqualTo: startDate)
            .getDocuments() { (snapshot, error) in
                if let error = error {
                    print("Error fetching events: \(error.localizedDescription)")
                    return
                }
                        
                guard let documents = snapshot?.documents else {
                    return
                }
                
                let events = documents.compactMap { try? $0.data(as: Event.self) }
                let multipliedEvents = self.multiplyRecurringEvents(events)
                for event in multipliedEvents {
                    let components = self.calendar.dateComponents([.day, .month, .year], from: event.eventDate)
//                    print("Event: \(event.name), Date: \(event.eventDate)")
                    if let day = components.day, let month = components.month, let year = components.year {
                        let eventDay = DayMonthYear(day: day, month: month, year: year)
                        print("Event: \(event.name), Date: \(eventDay)")
                        self.eventsByDate[eventDay, default: []].append(event)
                    }
                }
            }
    }
    
    func fetchEventsFromDate(startDate: Date, completion: @escaping ([Event]) -> Void) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: startDate)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)
        else {
            completion([])
            return
        }
        
        db.collection("events")
            .whereField("eventDate", isGreaterThanOrEqualTo: startOfDay)
            .whereField("eventDate", isLessThan: endOfDay)
            .getDocuments { (snapshot, error) in
                if let error = error {
                    print("Error fetching events: \(error.localizedDescription)")
                    completion([])
                    return
                }
                guard let documents = snapshot?.documents else {
                    print("No documents found for this date range.")
                    completion([])
                    return
                }
                let events = documents.compactMap { try? $0.data(as: Event.self) }
                let multipliedEvents = self.multiplyRecurringEvents(events)
                print("Fetched events: \(events)")
                completion(multipliedEvents)
            }
    }
    
    func loadTags(for events: [Event]) async {
        for event in events {
            do {
                let tagName = try await GetValInDoc.getFieldInDocString(documentRef: event.selectedTag, fieldName: "name")
                DispatchQueue.main.async {
                    self.selectedTags.append(tagName)
                }
            } catch {
                DispatchQueue.main.async {
                    self.selectedTags.append("")
                }
            }
        }
    }
    
    func updateAttendanceForRecurringEvent(originalID: String) {
        for (key, events) in self.eventsByDate {
            for (index, event) in events.enumerated() {
                if event.originalEventID == originalID {
                    guard self.eventsByDate[key]?[index].originalEventID == originalID else {
                        continue
                    }
                    self.eventsByDate[key]?[index].rsvpUsers = event.rsvpUsers
                }
            }
        }
    }
    
    func multiplyRecurringEvents(_ events: [Event]) -> [Event] {
        var multipliedEvents = [Event]()
        for event in events {
            if event.isRecurring {
                let recurringEvents = multiplyRecurringEvent(event)
                multipliedEvents.append(contentsOf: recurringEvents)
            } else {
                multipliedEvents.append(event)
            }
        }
        
        return multipliedEvents
    }
    
    func multiplyRecurringEvent(_ event: Event, limitInWeeks: Int = 26) -> [Event] {
        var result = [Event]()
        guard event.isRecurring else {
            return result
        }

        let originalWeekday = Calendar.current.component(.weekday, from: event.eventDate) // Sunday = 1, Monday = 2, ..., Saturday = 7
        
        for week in 0...limitInWeeks {
            for (index, isRecurringDay) in event.daysRecuring.enumerated() {
                if isRecurringDay {
                    // Calculate the offset in days from the original date
                    let dayOffset = (index + 1) - originalWeekday
                    let totalOffset = (week * 7) + dayOffset
                    
                    // Adjust for negative offsets (e.g., recurring on a day before the original weekday)
                    let adjustedOffset = totalOffset >= 0 ? totalOffset : totalOffset + 7
                    
                    // Calculate the new event date
                    if let newEventDate = Calendar.current.date(byAdding: .day, value: adjustedOffset, to: event.eventDate),
                       let endDate = Calendar.current.date(byAdding: .second, value: Int(event.endTime.timeIntervalSince(event.startTime)), to: newEventDate)
                    {
                        var newEvent = event
                        newEvent.eventDate = newEventDate
                        newEvent.endDate = endDate
                        newEvent.startTime = newEventDate
                        newEvent.endTime = event.endTime
                        newEvent.originalEventID = event.id
                        newEvent.id = UUID().uuidString
                        result.append(newEvent)
                    }
                }
            }
        }
        
        return result
    }
}
