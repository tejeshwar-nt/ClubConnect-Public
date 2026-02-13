//
//  ContentView.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 9/10/24.
//
import Foundation
import SwiftUI
import FirebaseFirestore

struct CalendarView: View {

    @State var dateString : String = ""
    @State var currDate = Date()
    @State var addEvent = false
    @State var addAnnouncement = false

    @EnvironmentObject var userVM : UserVM
    @StateObject var dateVal = DateVal()
    
    private var events: [DayMonthYear: [Event]] {
        return eventVM.eventsByDate
    }
    
    private var startDateForCurrentView: Date? {
        let daysInMonth = dateVal.daysInMonth(currDate)
        // .emptySpacesInWeek NOT .dayOfWeek
        let startingSpaces = dateVal.dayOfWeek(currDate)
        let prevMonth = dateVal.minusMonth(currDate)
        let daysInPrevMonth = dateVal.daysInMonth(prevMonth)
        
        let firstDay = calculateDay(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: 1, daysInPrevMonth: daysInPrevMonth)
        
        return firstDay.date(currDate: currDate)
    }
    
    private var endDateForCurrentView: Date? {
        let daysInMonth = dateVal.daysInMonth(currDate)
        let startingSpaces = dateVal.dayOfWeek(currDate)
        let prevMonth = dateVal.minusMonth(currDate)
        let daysInPrevMonth = dateVal.daysInMonth(prevMonth)
        
        let lastDay = calculateDay(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: 56, daysInPrevMonth: daysInPrevMonth)
        
        return lastDay.date(currDate: currDate)
    }
    @State var selectedDate : Date?
    @Environment(EventViewModel.self) private var eventVM : EventViewModel
    @State var eventsForDay: [Event] = []
    @State var showingSheet : Bool = false
    @State var chosenDateNum : Int?
    @State var chosenMonth : MonthType?
    let db = Firestore.firestore()
    
    
    var body: some View {

        NavigationStack {
            ZStack {
                VStack {
                    monthScrollView
                    days
                    calendarView
                }
                
                VStack(alignment: .trailing) {
                  Spacer()
                    HStack {
                        Spacer()
                        if (userVM.currentUser?.adminRole == true) {
                            plusView
                        }
                    }
                    
                }
                .padding()
            }
            .fullScreenCover(isPresented: $addEvent, content: {
                EventView()
            })
            .fullScreenCover(isPresented: $addAnnouncement, content: {
                AddAnnouncementView()
            })
            
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .task {
                try? await TagManager.shared.fetchTags()
                guard let firstDate = startDateForCurrentView,
                      let lastDate = endDateForCurrentView else { return }
                try? await eventVM.fetchEventsWithinDate(startDate: firstDate, endDate: lastDate)
            }
            .onChange(of: currDate) {
                Task {
                    guard let firstDate = startDateForCurrentView,
                          let lastDate = endDateForCurrentView else { return }
                    try? await eventVM.fetchEventsWithinDate(startDate: firstDate, endDate: lastDate)
                }
            }
//            .toolbar {
//                
//                ToolbarItem(placement: .navigationBarLeading) {
//                    NavigationLink(destination: ProfileView()) {
//                        Image(systemName: "person.crop.circle")
////                        Text("Profile Settings")
//                    }
//                }
//                
//                ToolbarItem(placement: .principal) {
//                    monthScrollView
//                }
//                
//                
//            }
//            .navigationBarTitleDisplayMode(.inline)
//             .navigationBarBackButtonHidden(true)


        }
        
        
    }
    
    var monthScrollView : some View {
        HStack {
            Spacer()
            Button(action: {
                currDate = dateVal.minusMonth(currDate)
            }, label: {
                Image(systemName: "arrowshape.left")
                    .imageScale(.large)
                    .font(Font.title.weight(.light))
                    .padding(5)
            })
            Text(dateVal.monthYearString(currDate))
                .font(Font.title.weight(.bold))
                .frame(maxWidth: .infinity)
            Button(action: {
                currDate = dateVal.plusMonth(currDate)
            }, label: {
                Image(systemName: "arrowshape.right")
                    .imageScale(.large)
                    .font(Font.title.weight(.light))
                    .padding(5)
            })
            Spacer()
        }
    }
    
    var days : some View {
        HStack(spacing: 1) {
            Text("Sun")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Mon")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Tues")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Wed")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Thurs")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Fri")
                .frame(maxWidth:  .infinity)
                .padding(1)
            Text("Sat")
                .frame(maxWidth:  .infinity)
                .padding(1)
            
        }
//        .padding(1)
    }
    
    var calendarView : some View {
        
        VStack(alignment: .center, spacing: 1) {
            let daysInMonth = dateVal.daysInMonth(currDate)
            // .emptySpacesInWeek NOT .dayOfWeek
            let startingSpaces = dateVal.dayOfWeek(currDate)
            let prevMonth = dateVal.minusMonth(currDate)
            let daysInPrevMonth = dateVal.daysInMonth(prevMonth)
            
            ForEach(0..<6) { row in
                HStack(alignment: .top, spacing: 1) {
                    ForEach(1..<8) { col in
                        let count = col + (row * 7)
                        dayView(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: count, daysInPrevMonth: daysInPrevMonth)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
//                            .frame(height: 100, alignment: .top)
                    }
                }
            }
            
        }
        .frame(maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .onChange(of: showingSheet) { newValue in
            if newValue {
                let selectDate = createDateFromInt()
                if let selectDate {
//                    eventVM.fetchEventsFromDate(startDate: selectDate) { events in
//                        self.eventsForDay = events
//                    }
                    self.eventsForDay = eventVM.eventsByDate[DayMonthYear(date: selectDate)] ?? []
                }
            }
        }

    }
  
    var plusView: some View {
        Menu {
            Button("Create Event", action: {
                addEvent.toggle()
            })
            Button("Create Announcement", action: {
                addAnnouncement.toggle()
            })
        } label: {
            Image(systemName: "plus.circle.fill")
                .resizable()
                .frame(width: 50, height: 50)
        }
        .foregroundStyle(Color(red: 230/255, green: 70/255, blue: 135/255))
        .background(.white, in: Circle())
    }

    func createDateFromInt() -> Date? {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        switch chosenMonth {
        case .Previous:
            components = calendar.dateComponents([.year, .month], from: dateVal.minusMonth(currDate))
        case .Next:
            components = calendar.dateComponents([.year, .month], from: dateVal.plusMonth(currDate))
        case .Current:
            components = calendar.dateComponents([.year, .month], from: currDate)
        case .none:
            print("Unexpected")
            break
            // Should not happen
        }
        components.day = chosenDateNum
        return calendar.date(from: components)
    }
    
    @ViewBuilder
    private func dayView(daysInMonth: Int, startingSpaces: Int, count: Int, daysInPrevMonth: Int) -> some View {
        VStack(spacing: 2) {
            DayComponent(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: count, daysInPrevMonth: daysInPrevMonth, referenceDate: currDate, showingSheet: $showingSheet, eventsForDay: $eventsForDay, chooseDateNum: $chosenDateNum, chooseMonthNum: $chosenMonth)
                            .environmentObject(dateVal)
                            .sheet(isPresented: $showingSheet) {
                                let selectDate = createDateFromInt()
                                if let selectDate {
                                    EventSheetView(events: eventsForDay, selectedDate: selectDate)
                                        .presentationDetents([.medium, .large])
                                        .environmentObject(dateVal)
                                }

                            }
            
            let events = eventsForDay(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: count, daysInPrevMonth: daysInPrevMonth).enumerated()
            ForEach(Array(events), id: \.element.uid) { index, event in
                if index < 2 {
                    EventInCalendarView(event: event)
                } else if index == 2 {
                    Text("...")
                        .font(.system(size: 6))
                }
            }
        }
        
        .frame(maxWidth: .infinity, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture {
            let day = calculateDay(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: count, daysInPrevMonth: daysInPrevMonth)
            self.chosenDateNum = day.day
            self.chosenMonth = day.monthType
            self.showingSheet = true
        }
        
    }
    
    private func eventsForDay(daysInMonth: Int, startingSpaces: Int, count: Int, daysInPrevMonth: Int) -> [Event] {
        guard let date = calculateDay(daysInMonth: daysInMonth, startingSpaces: startingSpaces, count: count, daysInPrevMonth: daysInPrevMonth).date(currDate: currDate) else { return [] }
        let dmy = DayMonthYear(date: date)
        
        return events[dmy] ?? []
    }
    
    func calculateDay(daysInMonth: Int, startingSpaces: Int, count: Int, daysInPrevMonth: Int) -> DayStruct {
        let startPos = startingSpaces == 0 ? startingSpaces + 7 : startingSpaces
        if count <= startPos {
            let day = daysInPrevMonth + count - startPos
            return DayStruct(monthType: MonthType.Previous, day: day)
        } else if (count - startPos > daysInMonth) {
            let day = count - startPos - daysInMonth
            return DayStruct(monthType: MonthType.Next, day: day)
        }
        let day = count - startPos
        return DayStruct(monthType: MonthType.Current, day: day)
    }
}
struct EventSheetView: View {
    @EnvironmentObject var dateVal: DateVal
    let events: [Event]
    let selectedDate: Date
    @State var chosenTag : String = ""
    @State private var eventVM = EventViewModel()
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
//    @State var selectedTag : [String] = []
    @State var selectedTag = ""

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Events for \(dateVal.monthYearDayString(selectedDate))")
                    .font(.headline)
                    .padding(.horizontal)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(events.indices, id: \.self) { index in
                            Button(action: {
                                self.selectedEvent = events[index]
                                isPresentingDetails = true
                                print("Selected event: \(events[index].name)")
                                //                                if let selectedEvent = selectedEvent {
                                //                                        print("selectedEvent is now: \(selectedEvent.name), Location: \(selectedEvent.location), Date: \(selectedEvent.eventDate)")
                                //                                    } else {
                                //                                        print("selectedEvent is nil")
                                //                                    }
                            }) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(events[index].name)
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                    
                                    
                                    HStack {
                                        Image(systemName: "mappin.and.ellipse")
                                            .foregroundColor(.secondary)
                                        Text(" \(events[index].location)")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                    }
                                    HStack {
                                        Image(systemName: "timer")
                                        Text(" \(events[index].startTime, style: .time)")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    HStack {
                                        Image(systemName: "tag.fill")
//                                        if selectedTag.count > index {
                                            Text(selectedTag)
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                                .padding(.horizontal, 4)
                                                .background(Color(UIColor.systemGray5))
                                                .cornerRadius(8)
//                                        }

                                    }
                                }
                                .padding()
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(12)
                                .shadow(radius: 4)
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .onAppear {
                                Task {
                                    do {
                                        selectedTag = try await GetValInDoc.getFieldInDocString(documentRef: events[index].selectedTag, fieldName: "name")

                                    } catch {
                                        
                                    }
                                }
                            }


                        }
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top)
            .onChange(of: isPresentingDetails) {
                print(selectedEvent)
            }
            .fullScreenCover(isPresented: $isPresentingDetails) {
                EventDetailView(event: $selectedEvent, isPresentingDetails: $isPresentingDetails)
                    .environment(eventVM)
            }
            .background {
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(red: 200/255, green: 240/255, blue: 255/255), location: 0.25), // First color at 25%
                        .init(color: .white, location: 0.90) // Second color starting from 25%
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .edgesIgnoringSafeArea(.all)
            }
        }
        .navigationTitle("Events")
        .navigationBarTitleDisplayMode(.inline)
//        .onAppear {
//            Task {
//                await eventVM.loadTags(for: events)
//                print(selectedTag.count)
//            }
//
//        }
        
    }
}
#Preview {
    let sampleEvent = Event(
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
    let events = [sampleEvent]
    CalendarView()
        .environmentObject(UserVM())
//    EventSheetView(events: events, selectedDate: Date())
//        .presentationDetents([.medium, .large])
//        .environmentObject(DateVal())
}
