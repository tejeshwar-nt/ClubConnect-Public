//
//  DashboardView.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 11/14/24.
//

import Foundation
import SwiftUI
import SDWebImageSwiftUI

struct DashboardView: View {
    
    @EnvironmentObject var userVM: UserVM
    let sampleEvent = Event(
        uid: UUID(),
        name: "Demo Day",
        eventDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
        endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        location: "Howey Physics Building L2",
        startTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
        endTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        eventImage: "SampleEvent",
        eventDescription: "Lorem ipsum dolor sit amet, consectetur adipiscing elit...",
        eventTags: ["Important", "CS"],
        rsvpUsers: [],
        clubID: "iOS Club",
        isRecurring: true,
        daysRecuring: [true, false, false, false, false, false, false],
        selectedTag: UserVM.getTagDocumentReference(tagId: "9512C176-1938-456C-8AE1-79B35C858626"),
        isOnline: true,
        attachedFormLink: "https://www.google.com"
    )
    let sampleEvent2 = Event(
        uid: UUID(),
        name: "General Meeting",
        eventDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        location: "Boggs B9",
        startTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
        endTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        eventImage: "SampleEvent",
        eventDescription: "Lorem ipsum dolor sit amet, consectetur adipiscing elit...",
        eventTags: ["Important", "CS"],
        rsvpUsers: [],
        clubID: "iOS Club",
        isRecurring: true,
        daysRecuring: [true, false, false, false, false, false, false],
        selectedTag: UserVM.getTagDocumentReference(tagId: "9512C176-1938-456C-8AE1-79B35C858626"),
        isOnline: true,
        attachedFormLink: "https://www.google.com"
    )
    var body: some View {
        @State var events : [String] = userVM.currentUser?.rsvpedEvents ?? []
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header: Attendance and Next Event
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("iOS Club")
                                .font(.title)
                                .fontWeight(.bold)
                            Spacer()
                                NavigationLink(destination: ProfileView()) {
                                    Image(systemName: "person.crop.circle")
                                        .resizable()
                                        .frame(width: 20, height: 20)
            //                        Text("Profile Settings")
                                }
                        }

                        HStack {
                            FeatureButton(title: "Attendance", imageName: "qrcode.viewfinder")
                                .padding(5)
                            FeatureButton(title: "Forms", imageName: "text.document")
                                .padding(5)
                        }
                    }

                    
                    // Announcements Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Announcements")
                            .font(.title2)
                            .fontWeight(.semibold)
                        AnnouncementCard()
                            .padding(5)
                    }
                    
                    // Incomplete Tasks
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Upcoming Events")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Button(action: {
                            print("Attendance")
                        }) {
                            VStack(alignment: .center) {
                                Spacer()
                                HStack{
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        TaskCard(events: events)
                                            .lineLimit(1)
                                            .truncationMode(.tail)
                                            .padding(.leading, 10)
                                        Spacer()


                                    }
                                    .frame(height: !events.isEmpty ? 200 : 5)
                                }
                                .padding(.horizontal, 0)
                                .padding(.vertical, 20)
                            }
                            .padding(5)
                            .background(Color(UIColor.secondarySystemBackground))
                            .cornerRadius(12)
                            .shadow(radius: 4)
                            .frame(maxWidth: .infinity)

                            }
                        .buttonStyle(PlainButtonStyle())
    //                    HStack {
    //                        TaskCard(events: [sampleEvent, sampleEvent2])
    //                    }
                    }
                }
                .padding()
            }
            .background {
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(red: 200/255, green: 240/255, blue: 255/255), location: 0.25), // First color at 25%
                        .init(color: .white, location: 0.50) // Second color starting from 25%
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .edgesIgnoringSafeArea(.all)
            }


        }
        
    }
}

struct FeatureButton: View {
    @EnvironmentObject var userVM: UserVM
    var title: String
    var imageName: String
    @State private var scannedCode: String?
    @State var isPresentingDetails = false
    @State private var selectedForm: CustomForm? = nil
    @State private var isShowingAlert = false
    @State private var event: Event?

    var body: some View {
        Button(action: {
            isPresentingDetails = true
        }) {
            VStack(alignment: .center) {
                HStack {
                    Spacer()
                    Text(title)
                        .font(.title2)
                        .fontWeight(.semibold)
                    Spacer()
                }
                Image(systemName: imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
                    .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                .shadow(radius: 4)
                .frame(maxWidth: .infinity)
            }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $isPresentingDetails) {
            if title == "Forms" {
                ViewFormsView(selectedForm: $selectedForm)
            } else {

                QRCodeScannerView(scannedCode: $scannedCode)
                    .onDisappear {
                        if var currentUser = userVM.currentUser {
                            currentUser.attendedEvents.append(scannedCode ?? "")
                            currentUser.points += 10
                            userVM.updateUserDatabase(updatedUser: currentUser)
                        }
                    }
            }
        }
        .alert(isPresented: $isShowingAlert) {
            Alert(
                title: Text("Attendance Complete"),
                message: Text("Attendance for \(event?.name ?? "event") has been successfully recorded."),
                dismissButton: .default(Text("Close"))
            )
        }
        .onChange(of: scannedCode) {
            Task {
                event = try await EventViewModel.fetchEvent(scannedCode ?? "")
            }
            isShowingAlert.toggle()
        }

    }
    
}

struct AnnouncementCard: View {
    private var announcements: [CCAnnouncement] {
        AnnouncementsManager.shared.announcements.sorted(by: { $0.date > $1.date })
    }
    var body: some View {
        Button(action: {
            print("Weekly Announcement")
        }) {
            VStack(alignment: .leading) {
                if announcements.isEmpty {
                    Spacer()
                    HStack {
//                        Spacer()
                        Text("No announcements yet")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                    Spacer()
                } else {
                    AnnouncementListView(announcements: Array(announcements.prefix(3)))
                }

            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
            .shadow(radius: 4)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear()
        .task {
            try? await AnnouncementsManager.shared.fetchAnnouncements()
        }

    }
    
}


struct AnnouncementListView: View {
    var announcements: [CCAnnouncement]
    @State var isPresentingDetails = false
    @State var selectedAnnouncement: CCAnnouncement? = nil
    
    private var shouldShowAnnouncementDetail: Binding<Bool> { Binding (
        get: { return selectedAnnouncement != nil && isPresentingDetails },
        set: { new in
            self.selectedAnnouncement = nil
            self.isPresentingDetails = false
            
        })
    }
    
    var body: some View {
        ForEach(announcements.indices, id: \.self) { index in
            Button {
                self.selectedAnnouncement = announcements[index]
                guard let selectedAnnouncement = self.selectedAnnouncement else { return }
                isPresentingDetails = true
            } label: {
                AnnouncementItemView(announcement: announcements[index], groups: Array(repeating: "", count: announcements[index].groups.count))
            }
            .foregroundStyle(.black)
            
                .onAppear {
//                    let components = announcements[index].author.split(separator: " ")
//                    var firstName = ""
//                    var lastName = ""
//                    if components.count >= 2 {
//                        firstName = String(components[0])
//                        lastName = String(components[1])
//                    } else {
//                        firstName = String(components)
//                    }

//                    GetValInDoc.getFieldInDocString(documentRef: GetValInDoc.getDocumentReference(collection: "users", documentID: announcement.author[i]), fieldName: "profileImage") { result in
//                        switch result {
//                        case .success(let name):
//                            groups[i] = name
//                        case .failure(let error):
//                            print("Error fetching group name: \(error)")
//                        }
//                    }
                }
            
            if index < announcements.count
                - 1 {
                Divider()
            }
        }
        .sheet(isPresented: shouldShowAnnouncementDetail) {
            if let selectedAnnouncement {
                AnnouncementView(announcement: selectedAnnouncement)
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

struct AnnouncementItemView: View {
    @EnvironmentObject var userVM: UserVM
    var announcement: CCAnnouncement
    @State var groups: [String]
    @State var sender: User? = nil
    
    var body: some View {
        HStack {
            if let sender, sender.profileImage != "" {
                WebImage(url: URL(string: sender.profileImage))
                    .resizable()
                    .background(Color.gray)
                    .clipShape(Circle())
                    .frame(width: 50, height: 50)
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundStyle(.gray)
                    .background(Color.white)
                    .clipShape(Circle())
                    .frame(width: 50, height: 50)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(announcement.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .task {
                        if let user = await UserVM.fetchUser(withId: announcement.author) {
                            sender = user
                        }
                    }
                
                Text(announcement.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        Image(systemName: "person.3.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 15, height: 15)
                        if groups.count >= announcement.groups.count {
                            ForEach(announcement.groups.indices, id: \.self) { i in
                                Text(groups[i])
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1.5)
                                    .background(Color(UIColor.systemGray5))
                                    .cornerRadius(8)
                                    .onAppear {
                                        GetValInDoc.getFieldInDoc(documentRef: GetValInDoc.getDocumentReference(collection: "groups", documentID: announcement.groups[i]), fieldName: "name") { result in
                                            switch result {
                                            case .success(let name):
                                                groups[i] = name
                                            case .failure(let error):
                                                print("Error fetching group name: \(error)")
                                            }
                                        }
                                    }
                                    .onChange(of: groups) {
                                        GetValInDoc.getFieldInDoc(documentRef: GetValInDoc.getDocumentReference(collection: "groups", documentID: announcement.groups[i]), fieldName: "name") { result in
                                            switch result {
                                            case .success(let name):
                                                groups[i] = name
                                            case .failure(let error):
                                                print("Error fetching group name: \(error)")
                                            }
                                        }
                                    }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct TopRoundedRectangle: Shape {
    var cornerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRoundedRect(in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height), cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: .continuous)
        path.addRect(CGRect(x: 0, y: rect.height - cornerRadius, width: rect.width, height: cornerRadius))
        return path
    }
}

struct TaskCard: View {
    var events: [String]
    @State var actEvents : [Event?]
//    @State var eventDates: [Date]
//    @State var eventNames: [String]
//    @State var startTimes: [Date]
//    @State var endTimes: [Date]
//    @State var eventImages: [String]
    @State var isPresentingDetails = false
    @State var selectedEvent: Event = Event(
        uid: UUID(),
        name: "Demo Day",
        eventDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10)) ?? Date(),
        endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        location: "Howey Physics Building L2",
        startTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
        endTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        eventImage: "SampleEvent",
        eventDescription: "Lorem ipsum dolor sit amet, consectetur adipiscing elit...",
        eventTags: ["Important", "CS"],
        rsvpUsers: [],
        clubID: "iOS Club",
        isRecurring: true,
        daysRecuring: [true, false, false, false, false, false, false],
        selectedTag: UserVM.getTagDocumentReference(tagId: "9512C176-1938-456C-8AE1-79B35C858626"),
        isOnline: true,
        attachedFormLink: "https://www.google.com"
    )
    
    init(events: [String]) {
        self.events = events
//        _eventDates = State(initialValue: Array(repeating: Date(), count: events.count))
//        _eventNames = State(initialValue: Array(repeating: "", count: events.count))
//        _startTimes = State(initialValue: Array(repeating: Date(), count: events.count))
//        _endTimes = State(initialValue: Array(repeating: Date(), count: events.count))
//        _eventImages = State(initialValue: Array(repeating: "", count: events.count))
        // Initialize selectedEvent here, or make sure it is passed as a parameter
        _actEvents = State(initialValue: Array(repeating: nil, count: events.count))
        _selectedEvent = State(initialValue: Event(
            uid: UUID(),
            name: "Demo Day",
            eventDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10)) ?? Date(),
            endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
            location: "Howey Physics Building L2",
            startTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
            eventImage: "SampleEvent",
            eventDescription: "Lorem ipsum dolor sit amet, consectetur adipiscing elit...",
            eventTags: ["Important", "CS"],
            rsvpUsers: [],
            clubID: "iOS Club",
            isRecurring: true,
            daysRecuring: [true, false, false, false, false, false, false],
            selectedTag: UserVM.getTagDocumentReference(tagId: "9512C176-1938-456C-8AE1-79B35C858626"),
            isOnline: true,
            attachedFormLink: "https://www.google.com"
        ))
    }

    var body: some View {
        VStack {
            if !events.isEmpty {
                if events.count <= actEvents.count {
//                    EventListView(events: events, eventDates: eventDates, eventNames: eventNames, startTimes: startTimes, endTimes: endTimes, eventImages: eventImages, selectedEvent: $selectedEvent, isPresentingDetails: $isPresentingDetails)
                    EventListView(events: events, actEvents: actEvents, selectedEvent: $selectedEvent, isPresentingDetails: $isPresentingDetails)
                }

            } else {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Text("No upcoming events yet")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .onChange(of: events) { newEvents in
            
            initializeStates(newEvents)
        }
        
        


    }
    func initializeStates(_ events: [String]) {
        actEvents = Array(repeating: nil, count: events.count)
//        eventDates = Array(repeating: Date(), count: events.count)
//        eventNames = Array(repeating: "", count: events.count)
//        startTimes = Array(repeating: Date(), count: events.count)
//        endTimes = Array(repeating: Date(), count: events.count)
//        eventImages = Array(repeating: "", count: events.count)
    }


}

struct EventListView: View {
    var events: [String]
//    @State var eventDates: [Date]
//    @State var eventNames: [String]
//    @State var startTimes: [Date]
//    @State var endTimes: [Date]
//    @State var eventImages: [String]
    @State var actEvents : [Event?]
    @Binding var selectedEvent: Event
    @Binding var isPresentingDetails: Bool

    var body: some View {


        HStack(spacing: 0) {
            if events.count <= actEvents.count {
                ForEach(Array(events.prefix(5)).indices, id: \.self) { index in
                    EventItem(index: index, events: events, selectedEvent: $selectedEvent, isPresentingDetails: $isPresentingDetails, actEvents: $actEvents)
                }
            }
        }
        .onChange(of: events) { newEvents in
            initializeStates(newEvents)
        }
        .padding(0)
//        HStack(spacing: 0) {
//            if events.count <= actEvents.count {
//                ForEach(Array(events.prefix(5)).indices, id: \.self) { index in
//                    EventItemView(actEvent: actEvents[index])
//    //                EventItemView(eventDate: eventDates[index], eventName: eventNames[index], startTime: startTimes[index], endTime: endTimes[index], eventImage: eventImages[index])
//                        .onTapGesture {
//                            self.selectedEvent = actEvents[index]
//                            isPresentingDetails = true
//                        }
//                        .onAppear {
//                            Task {
//                                await fetchEventDetails(for: index)
//                            }
//
//                        }
//                        .onChange(of: events) { newEvents in
//                                Task {
//                                    await fetchEventDetails(for: index)
//                                }
//                        }
//                        .fullScreenCover(isPresented: $isPresentingDetails) {
//                            EventDetailView(event: $selectedEvent, isPresentingDetails: $isPresentingDetails)
//                        }
//                }
//            }
//            
//        }
//        .onChange(of: events) { newEvents in
////            Task {
////                await fetchEventDetails(for: index)
////            }
//            initializeStates(newEvents)
//        }
//        
//        .padding(0)
    }
    
    func initializeStates(_ events: [String]) {
        actEvents = Array(repeating: nil, count: events.count)
//        eventDates = Array(repeating: Date(), count: events.count)
//        eventNames = Array(repeating: "", count: events.count)
//        startTimes = Array(repeating: Date(), count: events.count)
//        endTimes = Array(repeating: Date(), count: events.count)
//        eventImages = Array(repeating: "", count: events.count)
    }

    private func fetchEventDetails(for index: Int) async {
        do {
            guard index < events.count && index < actEvents.count else { return }
            actEvents[index] = try await EventViewModel.fetchEvent(events[index])
        } catch {
            actEvents[index] = nil
        }
    }
    

}

struct EventItem: View {
    var index: Int
    var events: [String]
    @Binding var selectedEvent: Event
    @Binding var isPresentingDetails: Bool
    @Binding var actEvents: [Event?]
    let defaultEvent: Event = Event(
        uid: UUID(),
        name: "Demo Day",
        eventDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10)) ?? Date(),
        endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        location: "Howey Physics Building L2",
        startTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 18, minute: 30)) ?? Date(),
        endTime: Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10, hour: 19, minute: 30)) ?? Date(),
        eventImage: "SampleEvent",
        eventDescription: "Lorem ipsum dolor sit amet, consectetur adipiscing elit...",
        eventTags: ["Important", "CS"],
        rsvpUsers: [],
        clubID: "iOS Club",
        isRecurring: true,
        daysRecuring: [true, false, false, false, false, false, false],
        selectedTag: UserVM.getTagDocumentReference(tagId: "9512C176-1938-456C-8AE1-79B35C858626"),
        isOnline: true,
        attachedFormLink: "https://www.google.com"
    )

    var body: some View {
        if index < actEvents.count {
            EventItemView(actEvent: actEvents[index])
                .onTapGesture {
                    self.selectedEvent = actEvents[index] ?? defaultEvent
                    if self.selectedEvent != defaultEvent {
                        isPresentingDetails = true
                    }
                }
                .disabled(actEvents[index] == nil)
                .onAppear {
                    Task {
                        await fetchEventDetails(for: index)
                    }
                }
                .onChange(of: events) { newEvents in
                        Task {
                            await fetchEventDetails(for: index)
                        }
                }
                .fullScreenCover(isPresented: $isPresentingDetails) {
                    EventDetailView(event: $selectedEvent, isPresentingDetails: $isPresentingDetails)
                }
        }
    }
    
    private func fetchEventDetails(for index: Int) async {
        do {
            guard index < events.count && index < actEvents.count else { return }
            actEvents[index] = try await EventViewModel.fetchEvent(events[index])
        } catch {
            actEvents[index] = nil
        }
    }
}




//struct EventListView: View {
//    var events: [String]
//    var actEvents: [Event?]
//    @Binding var selectedEvent: Event
//    @Binding var isPresentingDetails: Bool
//
//    var body: some View {
//        HStack(spacing: 0) {
//            ForEach(Array(events.prefix(5)).indices, id: \.self) { index in
//                EventItemView(event: actEvents[index])
//                    .onTapGesture {
//                        selectedEvent = actEvents[index]
//                        isPresentingDetails = true
//                    }
//                    .onAppear {
//                        Task {
//                            do {
//                                actEvents[index] = try await EventViewModel.fetchEvent(events[index].id)
//                                // Update your event data here
//                            } catch {
//                                print("Error fetching event: \(error)")
//                            }
//                        }
//                    }
//            }
//        }
//        .padding(0)
//    }
//}

struct EventItemView: View {
    var actEvent : Event?
//    var eventDate : Date
//    var eventName : String
//    var startTime : Date
//    var endTime : Date
//    var eventImage : String
    

    var body: some View {
        VStack(spacing: 0) {
            if let endTime = actEvent?.endTime {
//                if DateVal.laterDate(endTime, Date()) == endTime {
                    if let eventImage = actEvent?.eventImage {
                        if eventImage != "" {
                            WebImage(url: URL(string: eventImage))
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 200, height: 150)
                                    .clipShape(TopRoundedRectangle(cornerRadius: 10))
                                    .clipped()
                        } else {
                            ZStack {
                                Image(systemName: "calendar")
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                Rectangle()
                                    .opacity(0)
                                    .frame(width: 60, height: 150)
                            }
                        }

                    } else {
                        ZStack {
                            Image(systemName: "calendar")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 60, height: 60)
                            Rectangle()
                                .opacity(0)
                                .frame(width: 60, height: 150)
                        }

                    }

                    
                    VStack(alignment: .leading) {
                        Text(actEvent?.name ?? "")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.leading, 10)

                        Text(DateVal.formatDateTime(DateVal.combineDateAndTime(datePart: DateVal.laterDate(actEvent?.startTime ?? Date(), Date()), timePart: actEvent?.startTime ?? Date()) ?? actEvent?.eventDate ?? Date()))
                            .font(.subheadline)
                            .foregroundColor(.primary)
                            .padding(.leading, 10)
                        }
                    .frame(width: 200, alignment: .leading)
                    .padding(.vertical)

//                    }
            }

        }
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white).frame(width: 200))
        .shadow(radius: 5)
        .padding(.trailing, 10)
    }
    
            
}

struct EmptyStateView: View {
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Text("No upcoming events yet")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                Spacer()
            }
            Spacer()
        }
    }
}

#Preview {
    DashboardView()
}
