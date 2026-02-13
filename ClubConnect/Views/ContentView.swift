//
//  ContentView.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/5/24.
//

import SwiftUI
import Firebase
import FirebaseAuth

struct ContentView: View {
    @EnvironmentObject var userVM : UserVM
    var body: some View {
        if userVM.currentUser != nil {
            TabView {
                DashboardView()
                    .task {
                        await userVM.fetchUser()
                    }

                    .tabItem{
                        Label("Dashboard", systemImage: "house.fill")
                    }
                CalendarView()
                    .task {
                        await userVM.fetchUser()
                    }
                    .tabItem {
                        Label("Calendar", systemImage: "calendar")
                    }
                PeopleView()
                    .tabItem {
                        Label("People", systemImage: "person")
                    }
//                ScanQRView()
//                    .tabItem {
//                        Label("Attendance", systemImage: "qrcode.viewfinder")
//                    }
//                
                AnnouncementsListView()
                    .tabItem {
                        Label("Announcements", systemImage: "megaphone")
                    }
            }
            .onAppear {
                UITabBar.appearance().backgroundColor = UIColor(Color.white)
            }
            .navigationBarBackButtonHidden(true)
        } else {
            SignupView()
                .task {
                    await userVM.fetchUser()
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(UserVM())
}
