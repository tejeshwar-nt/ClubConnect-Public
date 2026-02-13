//
//  EventInCalendarView.swift
//  ClubConnect
//
//  Created by Gustavo Garfias on 12/11/2024.
//

import SwiftUI

struct EventInCalendarView: View {
    var event: Event
    
    private var color: Color {
        return TagManager.shared.colors[event.selectedTag.documentID] ?? Color(red: 230/255, green: 70/255, blue: 135/255)
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Text(event.name)
                .lineLimit(2, reservesSpace: true)
                .frame(maxWidth: .infinity, alignment: .leading) // Ensures left alignment
            
            if event.isRecurring {
                Image(systemName: "repeat")
                    .font(.system(size: 5))
                    .bold()
                    .padding([.bottom, .trailing], 2) // Adjust padding as needed
            }
        }
        .font(.system(size: 8))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(4)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.2))
        }
    }
    
    var timeForEvent: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: event.startTime)
    }
}

#Preview {
    EventInCalendarView(event: Event.example)
}
