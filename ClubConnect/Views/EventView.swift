//
//  EventView.swift
//  ClubConnect
//
//  Created by Akanksh Bandaru on 10/1/24.
//
import SwiftUI
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

struct EventView: View {
    @State private var viewModel = EventViewModel()
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var userViewModel : UserVM
    @State private var eventName : String = ""
    @State private var eventLocation : String = ""
    @State private var eventDescription : String = ""
    @State private var eventTag: String = ""
    @State private var eventTags: [String] = []
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var startTime = Date()
    @State private var endTime = Date()
    
    @State private var selectedTag: Tag = Tag(id: UUID().uuidString, name: "General", weight: 1)
    
    @State private var selectedDays: [Bool] = Array(repeating: false, count: 7)
    private let daysOfWeek = ["Sun", "Mon", "Tues", "Wed", "Thu", "Fri", "Sat"]
    
    @State private var isRecurring = false
    @State private var addTag = false
    @State private var newTagTitle: String = ""
    @State private var newTagWeight: Int = 0
    
    @State private var showAlert = false
    @State private var showAlert2 = false
    
    @State private var isOnline = false
    
    
    @State private var editTag = false
    @State private var editTagTitle = ""
    @State private var editTagWeight = 0
    
    @State private var openCameraRoll = false
    @State private var changeEventImage = false
    @State private var imageSelected = UIImage()
    @State private var currentType: UIImagePickerController.SourceType = .photoLibrary
    
    @State private var showDetailedTag : Bool = false
    @State private var detailedTag: Tag = Tag(id: UUID().uuidString, name: "General", weight: 1)
    
    @State private var isCustomForm = false
    @State private var selectingForm = false
    @State private var selectedForm: CustomForm? = nil
    @State var formLink: String = ""
    
    @State private var imageURL: String = ""
    
    private let imageUploader = ImageUploader()
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                VStack {
                    VStack(alignment: .leading) {
                        TextField("Your Event Title", text: $eventName)
                            .font(.title)
                            .bold()
                            .ignoresSafeArea(.keyboard)
                        
                        TextField("Enter Event Description", text: $eventDescription, axis: .vertical)
                            .lineLimit(7, reservesSpace: true)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
    //                        .frame(maxWidth: .infinity)
                            .font(.callout)
                            .padding(.top)
                        ScrollView(.horizontal) {
                            HStack {
                                Image(systemName: "plus")
                                    .bold()
                                    .font(.footnote)
                                    .padding(10)
                                    .foregroundStyle(.black)
                                    .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                                    .cornerRadius(20)
                                    .onTapGesture {
                                        withAnimation {
                                            addTag = true
                                        }
                                    }
                                
                                ForEach(userViewModel.tags, id: \.self) {tag in
                                    TagView(tag: tag, isSelected: selectedTag == tag)
                                        .onTapGesture(perform: {
                                            withAnimation {
                                                selectedTag = tag
                                            }
                                        })
                                        .onLongPressGesture(perform: {
                                            withAnimation {
                                                showDetailedTag = true
                                                detailedTag = tag
                                            }
                                        })
                                }
                            }
                                .padding(.bottom, 5)
                        }
                        
                        Spacer()
                          
                        Button(action: {
                            openCameraRoll = true
                        }) {
                            if changeEventImage {
                                Image(uiImage: imageSelected)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .clipped()
                                    .cornerRadius(8)
                            } else {
                                HStack {
                                    Image(systemName: "photo.badge.plus.fill")
                                        .frame(width: 30, height: 30)
                                        .foregroundColor(.white)
                                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                                        .clipShape(Circle())
                                    
                                    
                                    Text("Attach Image")
                                        .font(.callout)
                                        .bold()
                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                }
                                .ignoresSafeArea(.keyboard)
                                .frame(height: 200)
                                .frame(maxWidth: .infinity)
                                .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                                .cornerRadius(20)
                                .padding(.bottom)
                            }
                        }
                        HStack {
                            DatePicker("Date", selection: $startDate, in: Date.now..., displayedComponents: [.date])
                            Text("to")
                            DatePicker("Event Date", selection: $endDate, in: startDate..., displayedComponents: [.date])
                                .labelsHidden()
                        }
                        HStack {
                            DatePicker("Time", selection: $startTime, in: timeRange(for: startDate), displayedComponents: [.hourAndMinute])
                            Text("to")
                            DatePicker("", selection: $endTime, in: startTime...,  displayedComponents: [.hourAndMinute])
                                .labelsHidden()
                        }
                        Spacer()
                    }
                    .ignoresSafeArea(.keyboard)
                    Spacer()
                    HStack {
                        Text("Recurring Event?")
//                            .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                        Spacer()
                        Button {
                            withAnimation {
                                isRecurring.toggle()
                            }
                        } label: {
                            Image(systemName: isRecurring ? "checkmark.square.fill" : "square")
                                .frame(width: 35, height: 35)
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                        }
                    }
                    VStack(spacing: 15) {
                        if isRecurring {
                                HStack(spacing: 25) {
                                    ForEach(0..<4, id: \.self) { index in
                                        Toggle(isOn: $selectedDays[index]) {
                                            Text(daysOfWeek[index])
                                                .font(.body)
                                                .padding(.leading, 4)
                                        }
                                        .toggleStyle(CheckboxToggleStyle())
                                    }
                                }
                                HStack(spacing: 25) {
                                    ForEach(4..<7, id: \.self) { index in
                                        Toggle(isOn: $selectedDays[index]) {
                                            Text(daysOfWeek[index])
                                                .font(.body)
                                                .padding(.leading, 4)
                                        }
                                        .toggleStyle(CheckboxToggleStyle())
                                    }
                                }
                        }
                        
                        HStack {
                            Text("Location")
                            Spacer()
                            Text("Online?")
//                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            Button {
                                withAnimation {
                                    isOnline.toggle()
                                }
                            } label: {
                                Image(systemName: isOnline ? "checkmark.square.fill" : "square")
                                    .frame(width: 35, height: 35)
                                    .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            }
                        }
                        TextField(isOnline ? "Meeting Link" : "Building and Room", text: $eventLocation)
                            .font(.body)
                            .padding(5)
                            .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                            .cornerRadius(5)
                        
                        HStack {
                            Text("RSVP Form")
                            Spacer()
                            Button {
                                withAnimation {
                                    isCustomForm.toggle()
                                }
                            } label: {
                                HStack {
                                    Text("Custom Form?")
                                        .foregroundColor(.black)
//                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    
                                    Image(systemName: isCustomForm ? "checkmark.square.fill" : "square")
                                        .frame(width: 35, height: 35)
                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                }
                            }
                        }
                        
                        if isCustomForm {
                            Button {
                                selectingForm.toggle()
                            } label: {
                                HStack {
                                    Text(selectedForm?.formTitle ?? "No Selected Form")
                                        .bold()
                                        .font(.callout)
                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                }
                            }
                        } else {
                            TextField("Form Link", text: $formLink)
                                .font(.body)
                                .padding(5)
                                .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                                .cornerRadius(5)
                        }
                        
                            
                        
                        Button(action: {
                            validateAndSaveEvent()
                            
                            //TODO: Must not dismiss if user gets an alert
                            dismiss()
                        }) {
                            Text("Save Event")
                                .padding()
                                .alert(isPresented: $showAlert) {
                                    Alert(
                                        title: Text("Invalid Date/Time"),
                                        message: Text("Start date and start time must be earlier than end date and end time."),
                                        dismissButton: .default(Text("OK"))
                                    )
                                }
                                .alert(isPresented: $showAlert2) {
                                    Alert(
                                        title: Text("Missing Information"),
                                        message: Text("Please fill in all fields (Name, Location, Description) before saving the event."),
                                        dismissButton: .default(Text("OK"))
                                    )
                                }
                                .frame(alignment: .center)
                        }
                        .frame(maxWidth: .infinity)
                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                        .foregroundStyle(.white)
                        .cornerRadius(20)
                        .sheet(isPresented: $openCameraRoll) {
                            ProfileImagePicker(selectedImage: $imageSelected, sourceType: $currentType)
                                .onDisappear {
                                    if imageSelected != UIImage() {
                                        changeEventImage = true
                                    }
                                }
                        }
                    }
                    
                }
                .blur(radius: showDetailedTag || editTag || addTag ? 5 : 0)
                .ignoresSafeArea(.keyboard)
                .padding(.horizontal)
                .onAppear {
                    userViewModel.fetchTags()
                }
            }
                .navigationTitle("Add New Event")
                .navigationBarTitleDisplayMode(.inline)
                
                if showDetailedTag {
                    Color.white
                        .opacity(0.001)
                        .onTapGesture {
                            withAnimation {
                                showDetailedTag = false
                            }
                        }
                    VStack {
                        HStack {
                            Button {
                                withAnimation {
                                    editTag = true
                                    showDetailedTag = false
                                    editTagTitle = detailedTag.name
                                    editTagWeight = detailedTag.weight
                                }
                            } label: {
                                Image(systemName: "pencil")
                            }
                            
                            Spacer()
                            Text("Event Tag:")
                                .font(.subheadline)
                            
                            Spacer()
                            
                            Button {
                                showDetailedTag = false
                                Task {
                                    await userViewModel.removeTag(detailedTag)
                                }
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        
                        Text(detailedTag.name)
                            .font(.headline)
                            .padding(.bottom, 5)
                        
                        Text("Weight: \(detailedTag.weight)")
                    }
                    .frame(maxWidth: 200)
                    .padding()
                    .background(.white)
                    .cornerRadius(29)
                }
                
                if editTag {
                    Color.white
                        .opacity(0.001)
                        .onTapGesture {
                            withAnimation {
                                editTag = false
                            }
                        }
                    
                    VStack(alignment: .center, spacing: 16) {
                            Text("Edit Tag")
                                .font(.headline)
                                .padding(.bottom, 10)

                            Group {
                                TextField("New Tag Name", text: $editTagTitle)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                
                                TextField("Tag Weight", value: $editTagWeight, format: .number)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                    .keyboardType(.numberPad)
                            }
                            .font(.callout)

                            Button(action: {
                                detailedTag.name = editTagTitle
                                detailedTag.weight = editTagWeight
                                userViewModel.storeTag(detailedTag)
                                withAnimation {
                                    editTag = false
                                }
                            }) {
                                Text("Save Tag")
                                    .font(.body)
                                    .bold()
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemBackground))
                                .shadow(radius: 5)
                        )
                        .padding()
                }
                
                if addTag {
                    Color.white
                        .opacity(0.001)
                        .onTapGesture {
                            withAnimation {
                                addTag = false
                            }
                        }
                    
                    VStack(alignment: .center, spacing: 16) {
                            Text("Add New Tag")
                                .font(.headline)
                                .padding(.bottom, 10)

                            Group {
                                TextField("New Tag Name", text: $newTagTitle)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                
                                TextField("Tag Weight", value: $newTagWeight, format: .number)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                    .keyboardType(.numberPad)
                            }
                            .font(.callout)

                            Button(action: {
                                userViewModel.storeTag(Tag(id: UUID().uuidString, name: newTagTitle, weight: newTagWeight))
                                withAnimation {
                                    addTag = false
                                }
                            }) {
                                Text("Save Tag")
                                    .font(.body)
                                    .bold()
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemBackground))
                                .shadow(radius: 5)
                        )
                        .padding()
                    
                }
                
                    
                
            }
        
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }
                }
            }
            .fullScreenCover(isPresented: $selectingForm) {
                SelectFormView(selectedForm: $selectedForm)
            }
        }
    }
    
    private func validateAndSaveEvent() {
        print(startDate)
        print(endDate)
        if eventName.isEmpty || eventLocation.isEmpty || eventDescription.isEmpty {
            showAlert2 = true
        } else if startDate >= endDate && startTime >= endTime {
            showAlert = true
        } else {
            handleImageUpload()
        }
    }
    
    private func handleImageUpload() {
        if imageSelected != UIImage() {
            let userId = "yourUserId"
            let eventId = UUID().uuidString

            imageUploader.uploadImage(image: imageSelected, forUser: userId, eventId: eventId) { result in
                switch result {
                case .success(let url):
                    imageURL = url
                    saveEvent(eventId: eventId)
                case .failure(let error):
                    print("Image upload failed: \(error.localizedDescription)")
                }
            }
        } else {
            saveEvent(eventId: UUID().uuidString)
        }
    }

    private func saveEvent(eventId: String) {
        let tagRef = UserVM.getTagDocumentReference(tagId: selectedTag.id)
        if isCustomForm {
            formLink = ""
        } else {
            selectedForm = nil
        }
        
        let event = Event(
            uid: UUID(uuidString: eventId) ?? UUID(),
            name: eventName,
            eventDate: startDate,
            endDate: endDate,
            location: eventLocation,
            startTime: startTime,
            endTime: endTime,
            eventImage: imageURL,
            eventDescription: eventDescription,
            eventTags: eventTags,
            rsvpUsers: [],
            clubID: "",
            isRecurring: isRecurring,
            daysRecuring: selectedDays,
            selectedTag: tagRef,
            isOnline: isOnline,
            attachedCustomForm: selectedForm,
            attachedFormLink: formLink
        )
        
        viewModel.storeEventFirestore(event)
        print("Event Saved")
    }
    
    private func timeRange(for date: Date) -> ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date()) // Start of today's date
        let selectedDay = calendar.startOfDay(for: date) // Start of selected date

        if today == selectedDay {
            // If the selected date is today, start the time picker from now
            return Date()...Date().addingTimeInterval(60 * 60 * 24) // Range: now to 24 hours from now
        } else {
            // If the selected date is not today, allow the full day starting from 12 AM
            return selectedDay...selectedDay.addingTimeInterval(60 * 60 * 24 - 1) // Range: 12 AM to 11:59 PM
        }
    }
}

private struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Image(systemName: configuration.isOn ? "checkmark.square" : "square")
                .foregroundColor(configuration.isOn ? Color(red: 230/255, green: 70/255, blue: 135/255) : .gray)
                .onTapGesture { configuration.isOn.toggle() }
            
            configuration.label
        }
    }
}


