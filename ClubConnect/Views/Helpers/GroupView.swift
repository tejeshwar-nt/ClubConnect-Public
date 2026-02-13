//
//  GroupView.swift
//  ClubConnect
//
//  Created by Gustavo Garfias on 14/11/2024.
//

import SwiftUI

struct GroupView: View {
    @State var group: Groups
    var isSelected: Bool
    var backgroundColor: Color = Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902)
    
    var body: some View {
        Text(group.name)
            .bold()
            .font(.footnote)
            .lineLimit(1, reservesSpace: true)
            .padding(7)
            .foregroundStyle(isSelected ? .white : .black)
            .background(isSelected ? Color(red: 230/255, green: 70/255, blue: 135/255) : backgroundColor)
            .cornerRadius(20)
    }
}
