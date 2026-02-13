//
//  AnnouncmentsView.swift
//  ClubConnect
//
//  Created by Jacob Yoo on 10/24/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct AnnouncementsListView: View {
//    @State var announcements: [CCAnnouncement]
    @State var isPresented = false
    @State var addAnnouncement = false
    @State var clickedAnnouncement: CCAnnouncement? = nil
    @EnvironmentObject var userVM : UserVM

    private var announcements: [CCAnnouncement] {
        AnnouncementsManager.shared.announcements.sorted(by: { $0.date > $1.date })
    }
    
    private var shouldShowAnnouncementDetail: Binding<Bool> { Binding (
        get: { return clickedAnnouncement != nil && isPresented },
        set: { new in
            self.clickedAnnouncement = nil
            self.isPresented = false
            
        })
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    ForEach(announcements.indices, id: \.self) { index in
                        VStack {
                            Button {
                                clickedAnnouncement = announcements[index]
                                isPresented.toggle()
                            } label: {
                                ListItemAnnouncementView(ann: announcements[index], groups: Array(repeating: "", count: announcements[index].groups.count))
                                    .padding(.horizontal)
                            }
                        }
                        .foregroundStyle(.black)
                    }
                }
                
            }
            .sheet(isPresented: shouldShowAnnouncementDetail) {
                if let clickedAnnouncement = clickedAnnouncement {
                    AnnouncementView(announcement: clickedAnnouncement)
                        .presentationDetents([.medium, .large])
                }
            }
            .fullScreenCover(isPresented: $addAnnouncement) {
                AddAnnouncementView()
            }
            .navigationTitle("Club Announcements")
            .task {
                try? await AnnouncementsManager.shared.fetchAnnouncements()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if (userVM.currentUser?.adminRole == true) {
                        Button {
                            addAnnouncement.toggle()
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.large)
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
    
    struct AnnouncementRow: View {
        
        var announcement: CCAnnouncement
        
        var body: some View {
            NavigationLink(value: announcement) {
                VStack {
                    Text(announcement.title)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(announcement.author)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

private struct ListItemAnnouncementView: View {
    let ann: CCAnnouncement
    @State var groups: [String]
    @State var sender: User? = nil
    var body: some View {
        ZStack {
            Color(UIColor.secondarySystemBackground)
                .cornerRadius(15)
                .shadow(radius: 2)
            HStack(spacing:15) {
                if let sender, sender.profileImage != "" {
                    WebImage(url: URL(string: sender.profileImage))
                        .resizable()
                        .background(Color.gray)
                        .clipShape(Circle())
                        .frame(width: 60, height: 60)
                        .padding(.leading, 15)
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundStyle(.gray)
                        .background(Color.white)
                        .clipShape(Circle())
                        .frame(width: 60, height: 60)
                        .padding(.leading, 15)
                }
                
                VStack(alignment: .leading) {
                    HStack {
                        Text(ann.title)
                            .font(.headline)
                            .lineLimit(1)
                            .bold()
                            .task {
                                if let user = await UserVM.fetchUser(withId: ann.author) {
                                    sender = user
                                }
                            }
                        Spacer()
                        Text(ann.getTimeDifference())
                            .font(.caption)
                            .bold()
                            .padding(5)
                            .cornerRadius(20)
                    }
                    HStack {
                        Text(ann.description)
                            .lineLimit(1)
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            if groups.count > 0 {
                                if groups[0] != "" {
                                    Image(systemName: "person.3.fill")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 15, height: 15)
                                }
                            }

                            if groups.count >= ann.groups.count {
                                ForEach(ann.groups.indices, id: \.self) { i in
                                    Text(groups[i])
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1.5)
                                        .background(Color(UIColor.systemGray5))
                                        .cornerRadius(8)
                                        .opacity(groups[i] != "" ? 1 : 0)
                                        .onAppear {
                                            GetValInDoc.getFieldInDoc(documentRef: GetValInDoc.getDocumentReference(collection: "groups", documentID: ann.groups[i]), fieldName: "name") { result in
                                                switch result {
                                                case .success(let name):
                                                    groups[i] = name
                                                case .failure(let error):
                                                    print("Error fetching group name: \(error)")
                                                }
                                            }
                                        }
                                        .onChange(of: groups) {
                                            GetValInDoc.getFieldInDoc(documentRef: GetValInDoc.getDocumentReference(collection: "groups", documentID: ann.groups[i]), fieldName: "name") { result in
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
                .padding(.top)
                .padding(.bottom)
                .padding(.trailing)
            }
            
        }


        
    }
}

#Preview {
    AnnouncementsListView()
        .environmentObject(UserVM())
}
