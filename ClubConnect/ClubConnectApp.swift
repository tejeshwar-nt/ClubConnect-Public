//
//  ClubConnectApp.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 9/10/24.
//

import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    // swiftlint:disable unused_parameter indentation_width
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        return true
    }
    // swiftlint:enable unused_parameter indentation_width
}

@main
struct ClubConnectApp: App {
    @StateObject var userVM = UserVM()
    @State private var eventVM: EventViewModel
    
    init() {
        FirebaseApp.configure()
        self._eventVM = State(initialValue: EventViewModel())
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userVM)
                .environment(eventVM)
                .accentColor(Color(red: 230/255, green: 70/255, blue: 135/255))
        }
    }
}
