//
//  EventDetailView.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 10/8/24.
//
import SwiftUI
import SDWebImageSwiftUI
import FirebaseFirestore
import Firebase

struct EventDetailView: View {
    var name: String = "Demo Day"
    var eventDate: Date = Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 10)) ?? Date.now
    var location: String = "Howey Physics Building L2"
    var startTime : Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 30)) ?? Date.now
    var endTime : Date = Calendar.current.date(from: DateComponents(hour: 19, minute: 30)) ?? Date.now
    var eventImage : String = "SampleEvent"
    var clubIcon : String = "SampleIcon"
    var eventDescription : String = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culp..."
    var eventTags : [String] = ["Important", "CS"]
    var clubID: String = "iOS Club"
    @Binding var event: Event
    @State var selectedTag = ""
    @State var navToForm = false
    @EnvironmentObject var userVM : UserVM
    @Environment(EventViewModel.self) private var eventVM : EventViewModel
    @State private var navToQR: Bool = false
    @State private var attendees: [User] = []
    @State var context = CIContext()
    @State var filter = CIFilter.qrCodeGenerator()

    
    @Binding var isPresentingDetails: Bool
    
    private var isAttending: Bool {
        var id = event.uid.uuidString
        if let ogID = event.originalEventID {
            id = ogID
        }
        return userVM.currentUser?.rsvpedEvents.contains(id) ?? false
    }
    
    private var isAdmin: Bool {
        return userVM.currentUser?.adminRole ?? false
    }

    var body: some View {
        ZStack {
            NavigationStack {
    //            NavigationLink(destination: AttendanceView(event: event), isActive: self.$navToQR) {
    //
    //            }
                VStack(alignment: .leading) {
                    HStack {
                        Button(action: {
                            isPresentingDetails = false
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            Text("Back")
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                        }
                        Spacer()
                        if (userVM.currentUser?.adminRole == true) {
                            Button {
                                navToQR.toggle()
                            } label: {
                                Image(systemName: "qrcode")
                                    .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            }
                        }
                    }
                    .padding(.bottom)
                    .padding(.top)
                    ScrollView {
                        VStack(alignment: .leading) {
                            if event.eventImage.hasPrefix("https://") {
                                WebImage(url: URL(string: event.eventImage))
                                    .resizable()
                                    .scaledToFit()
                                    .cornerRadius(10)
                            } else {
                                Image(eventImage)
                                    .resizable()
                                    .scaledToFit()
                                    .cornerRadius(10)
                            }
                            
                            
                            HStack{
                                Text(event.name)
                                    .font(.largeTitle)
                                    .padding(.top)
                                    .fontWeight(.bold)
                                
                            }
                            HStack(spacing: 10) {
                                Text(selectedTag)
                                    .bold()
                                    .font(.footnote)
                                    .lineLimit(1, reservesSpace: true)
                                    .padding(7)
                                    .foregroundStyle(.black)
                                    .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                                    .cornerRadius(20)
                            }
                            Text(event.eventDescription)
                                .padding(.vertical)
                        }
                    }
                    
                    Spacer()
                    HStack {
                        Image(systemName: "calendar")
                        Text(formatDay(event.eventDate))
                        Spacer()
                        Image(systemName: "clock")
                        Text(formatDate(date: event.startTime) + " - " + formatDate(date: event.endTime))
                    }
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                        Text(event.location)
                    }
                    HStack {
                        attendButton
                        viewAttendeesButton
                    }

                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(20)
                .onAppear {
                    Task {
                        do {
                            selectedTag = try await GetValInDoc.getFieldInDocString(documentRef: event.selectedTag, fieldName: "name")

                        } catch {

                        }
                    }
                }
                .onChange(of: navToForm) { result in
                    if navToForm == false {
                        isPresentingDetails = false
                    }
                }
                .fullScreenCover(isPresented: $navToForm) {
                    SubmitFormView(form: event.attachedCustomForm!)

                }
                .blur(radius: navToQR ? 5 : 0)
            }
            .accentColor(Color(red: 230/255, green: 70/255, blue: 135/255))
            
            if navToQR {
                
                Color.white
                    .opacity(0.001)
                    .onTapGesture {
                        withAnimation {
                            navToQR = false
                        }
                    }
                VStack {
                    Spacer()
                    VStack(alignment: .center, spacing: 16) {
                        if event.name.count > 18 {
                            Text("Attendance code for \(event.name)")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .lineLimit(2, reservesSpace: true)
                                .multilineTextAlignment(.center)
                                .frame(width: 315)
                        } else {
                            Text("Attendance code for \(event.name)")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .frame(width: 315)
                        }

                        Image(uiImage: generateQRCode(from: "\(event.uid)"))
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 250, height: 250)
                            .cornerRadius(15)
                            .contextMenu {
                                Button(action: {
                                    UIPasteboard.general.image = generateQRCode(from: "\(event.uid)")
                                }) {
                                    Text("Copy")
                                    Image(systemName: "doc.on.doc")
                                }
                            }
                    }
                    .frame(maxHeight: 315)
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground))
                            .shadow(radius: 5)
                    )
                    .padding()
                    Spacer()
                }
                .frame(maxHeight: .infinity)
            }
        }
        
        
        
    }
    
    func generateQRCode(from string: String) -> UIImage {
        guard let data = string.data(using: .utf8) else {
            return UIImage(systemName: "xmark.circle") ?? UIImage()
        }

        filter.message = data

        if let outputImage = filter.outputImage,
           let cgImage = context.createCGImage(outputImage, from: outputImage.extent) {
            return UIImage(cgImage: cgImage)
        }

        return UIImage(systemName: "xmark.circle") ?? UIImage()
    }
    
    private var attendButton: some View {
        Button(action: {
            if !isAttending {
                if event.attachedFormLink != "" {
                    UIApplication.shared.open(URL(string: event.attachedFormLink)!)
                    //TODO: Save attendance registration
                    isPresentingDetails = false
                } else if (event.attachedCustomForm != nil) {
                    navToForm = true
                } else {
                    //TODO: Save attendance registration
                    isPresentingDetails = false
                }
                saveAttendance()
            } else {
                removeAttendance()
            }
        }) {
            Text(isAttending ? "Registered" : "RSVP")
                .frame(minWidth: 0, maxWidth: .infinity)
                .padding()
                .background(isAttending ? Color.green : Color(red: 230/255, green: 70/255, blue: 135/255))
                .foregroundColor(.white)
                .cornerRadius(30)
        }
    }
    
    @ViewBuilder
    private var viewAttendeesButton: some View {
        if isAdmin {
            NavigationLink {
                if attendees.isEmpty {
                    ContentUnavailableView {
                        Label("No attendees registered for this event!", systemImage: "person.2.slash.fill")
                    } description: {
                        Text("Please make an announcement to encourage members to sign up!")
                    }
                } else {
                    attendanceView
                        .padding(.horizontal, 10)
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
            } label: {
                Text("View RSVPs")
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .padding()
                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                    .foregroundColor(.white)
                    .cornerRadius(30)
            }
            .task {
                do {
                    try await fetchAttendees()
                } catch {
                    print("Error fetching attendees")
                }
            }
        }
    }

    func formatDate(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMMM d"
        dateFormatter.timeStyle = .short
        return dateFormatter.string(from: date)
    }
    
    func formatDay(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM dd"
        return dateFormatter.string(from: date)
    }

    private func saveAttendance() {
        guard let user = userVM.currentUser else {
            return
        }
        
        // add user id to rsvpUsers
        var id = event.uid.uuidString
        if let ogID = event.originalEventID {
            id = ogID
        }
        Firestore.firestore().collection("events").document(id)
            .updateData(
                [
                    "rsvpUsers": FieldValue.arrayUnion([user.id])
                ])
        
        // add event id to user's rsvpEvents
        Firestore.firestore().collection("users").document(user.id)
            .updateData(
                [
                    "rsvpedEvents": FieldValue.arrayUnion([id])
                ])
        userVM.currentUser?.rsvpedEvents.append(id)
        event.rsvpUsers.append(user.id)
        if let originalEventID = event.originalEventID {
            eventVM.updateAttendanceForRecurringEvent(originalID: originalEventID)
        }
    }
    
    private func removeAttendance() {
        guard let user = userVM.currentUser else {
            return
        }
        
        // add user id to rsvpUsers
        var id = event.uid.uuidString
        if let ogID = event.originalEventID {
            id = ogID
        }
        Firestore.firestore().collection("events").document(id)
            .updateData(
                [
                    "rsvpUsers": FieldValue.arrayRemove([user.id])
                ])
        
        // add event id to user's rsvpEvents
        Firestore.firestore().collection("users").document(user.id)
            .updateData(
                [
                    "rsvpedEvents": FieldValue.arrayRemove([id])
                ])
        if let i = userVM.currentUser?.rsvpedEvents.firstIndex(of: id) {
            userVM.currentUser?.rsvpedEvents.remove(at: i)
        }
        
        if let i = event.rsvpUsers.firstIndex(of: user.id) {
            event.rsvpUsers.remove(at: i)
        }
        
        if let originalEventID = event.originalEventID {
            eventVM.updateAttendanceForRecurringEvent(originalID: originalEventID)
        }
    }
    
    private var attendanceView: some View {
                return ScrollView {
                    ForEach(attendees.sorted(by: { $0.firstName < $1.firstName }), id: \.self) { user in
                        
                        HStack {
                            if user.profileImage != "" {
                                WebImage(url: URL(string: user.profileImage))
                                    .resizable()
                                    .background(Color.gray)
                                    .clipShape(Circle())
                                    .frame(width: 50, height: 50)
                                    .padding(10)
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .foregroundStyle(.gray)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .frame(width: 50, height: 50)
                                    .padding(10)
                            }
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.callout)
                                .bold()
                                .padding(.trailing)
                                .padding(.vertical)
                            
                            Spacer()
                        }
                        .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                        .cornerRadius(20)
                        .padding(.bottom)
                        .shadow(radius: 2)
                    }
                }
                .padding()
                .navigationTitle("Attendees")
                .navigationBarTitleDisplayMode(.large)
            }
    
    private func fetchAttendees() async throws {
        for uid in event.rsvpUsers {
            guard let user = await UserVM.fetchUser(withId: uid),
                  !attendees.contains(user)
            else { continue }
            attendees.append(user)
        }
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
    EventDetailView(event : .constant(sampleEvent), selectedTag: "General", isPresentingDetails: .constant(true))
        .environmentObject(UserVM())
}
