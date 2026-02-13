//
//  AddAnnouncementView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/28/24.
//

import SwiftUI

struct AddAnnouncementView: View {
    @EnvironmentObject var userViewModel : UserVM
    @Environment(\.dismiss) var dismiss
    
    @State private var title: String = ""
    @State private var description: String = ""    
    
    // handle group logic
    @State private var selectedGroups = Set<Groups>()
    @StateObject private var peopleVM = PeopleVM()
    @State private var allGroups = [Groups]()
    
    // handle forms logic
    @State private var isCustomForm = false
    @State private var selectingForm = false
    @State private var selectedForm: CustomForm? = nil
    @State var formLink: String = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("Announcement Title", text: $title)
                        .font(.title)
                        .bold()
                        .ignoresSafeArea(.keyboard)
                    
                    descriptionView
                    
                    groupsView
                        .task {
                            if self.allGroups.isEmpty,
                               let groups = try? await peopleVM.getGroups() {
                                self.allGroups = groups.sorted { $0.name < $1.name }
                            }
                        }
                    
                    formsView
                        .fullScreenCover(isPresented: $selectingForm) {
                            AllFormsView(selectedForm: $selectedForm)
                        }
                    
                    Button {
                        let announcement = CCAnnouncement(
                            author: userViewModel.currentUser?.id ?? "",
                            title: title,
                            date: Date.now,
                            description: description,
                            groups: selectedGroups.compactMap(\.id))
                        AnnouncementsManager.shared.saveAnnouncement(announcement)
                        
                        dismiss()
                    } label: {
                        Text("Create Announcement")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isValidForm ? Color(red: 230/255, green: 70/255, blue: 135/255) : .gray)
                            .cornerRadius(20)
                            .animation(.snappy, value: isValidForm)
                    }
                    .disabled(!isValidForm) // Disable button if fields are empty
                    .animation(.snappy, value: isValidForm)
                    
                    Spacer()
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
            .padding()
            .background(Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
            .navigationTitle("Add New Announcement")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var isValidForm: Bool {
        return !title.isEmpty && !description.isEmpty
    }
    
    @ViewBuilder
    private var groupsView: some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(allGroups, id: \.self) { tag in
                    GroupView(group: tag, isSelected: selectedGroups.contains(tag), backgroundColor: .white)
                        .onTapGesture {
                            if selectedGroups.contains(tag) {
                                withAnimation {
                                    selectedGroups = selectedGroups.subtracting([tag])
                                }
                            } else {
                                withAnimation {
                                    selectedGroups = selectedGroups.union([tag])
                                }
                            }
                            
                        }
                }
            }
            .padding(.bottom, 5)
        }
    }
    
    @ViewBuilder
    private var formsView: some View {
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
                        .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                    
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
                .cornerRadius(5)
                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
        }
    }
    
    private var descriptionView: some View {
        TextEditor(text: $description)
            .font(.callout)
            .cornerRadius(10)
            .frame(height: 300) // Set height for the text editor
            .overlay {
                if description == "" {
                    VStack {
                        HStack {
                            Text("Enter your description here")
                                .foregroundStyle(Color.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 5)
                        .padding(.vertical, 5)
                        Spacer()
                    }
                }
            }
    }
}

#Preview {
    AddAnnouncementView()
}
