//
//  Group.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 11/12/24.
//


//
//  User.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 9/19/24.
//

import Foundation

struct Groups: Identifiable, Codable, Hashable {
    static func == (lhs: Groups, rhs: Groups) -> Bool {
        return lhs.id == rhs.id
        && lhs.clubName == rhs.clubName
        && lhs.name == rhs.name
        && lhs.members == rhs.members
        && lhs.isAdminGroup == rhs.isAdminGroup
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    let id: String
    var clubName: String
    var name: String
    var members: [User]
    var isAdminGroup: Bool
    
    
}
