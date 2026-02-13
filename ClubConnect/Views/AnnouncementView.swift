//
//  AnnouncmentView.swift
//  ClubConnect
//
//  Created by Jacob Yoo on 10/24/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct AnnouncementView: View {
    
    var announcement: CCAnnouncement
    @Environment(\.dismiss) var dismiss
    @State private var author: String = "Unknown"
    @State var groups: [String]
    @State var sender: User? = nil
    
    init(announcement: CCAnnouncement) {
        self.announcement = announcement
        _groups = State(initialValue: Array(repeating: "", count: announcement.groups.count))
        UILabel.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).adjustsFontSizeToFitWidth = true
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                HStack(spacing: 10) {
                    if let sender, sender.profileImage != "" {
                        WebImage(url: URL(string: sender.profileImage))
                            .resizable()
                            .background(Color.gray)
                            .clipShape(Circle())
                            .frame(width: 50, height: 50)
                            .padding(.leading, 0)
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .foregroundStyle(.gray)
                            .background(Color.white)
                            .clipShape(Circle())
                            .frame(width: 50, height: 50)
                            .padding(.leading, 0)
                    }
                    VStack(alignment: .leading) {
                        HStack {
                            Text(author)
                                .font(.callout)
                                .bold()
                                .task {
                                    guard announcement.author != "",
                                          let authorUser = await UserVM.fetchUser(withId: announcement.author)
                                    else { return }
                                    
                                    self.author = authorUser.firstName + " " + authorUser.lastName
                                }
                            Spacer()
                            Text("\(announcement.getTimeDifference())")
                                .font(.caption)
                                .bold()
                                .padding(5)
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(20)
                                .task {
                                    if let user = await UserVM.fetchUser(withId: announcement.author) {
                                        sender = user
                                    }
                                }
                        }
                        HStack {
                            Text(announcement.date.formatted(.dateTime.minute().hour().day().month().year()))
                                .font(.callout)
                                .bold()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                    }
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

                        if groups.count >= announcement.groups.count {
                            ForEach(announcement.groups.indices, id: \.self) { i in
                                Text(groups[i])
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1.5)
                                    .background(Color(UIColor.systemGray5))
                                    .cornerRadius(8)
                                    .opacity(groups[i] != "" ? 1 : 0)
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
                
                Spacer()
                    .frame(height: 30.0)
                Text(announcement.description)
                    .multilineTextAlignment(.leading)
                    .font(.body)
                Spacer()
            }
            .padding()
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    VStack {
                        HStack {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark.app.fill")
                                    .foregroundStyle(Color(red: 230/255, green: 70/255, blue: 135/255))
                            }
                            Text(announcement.title)
                                .font(.title)
                                .bold()
                        }
                        .padding(.top, 10)
                    }
                    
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
    }

#Preview {
    AnnouncementView(announcement: CCAnnouncement.testAnnouncements[0])
}
