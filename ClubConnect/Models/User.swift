//
//  User.swift
//  ClubConnect
//
//  Created by Tejeshwar Natarajan on 9/19/24.
//

import Foundation

struct User : Identifiable, Codable, Equatable, Hashable {
    let id : String
    var firstName : String
    var lastName : String
    var profileImage : String = ""
    var email : String
    var attendanceRecord : Int = 0
    var adminRole : Bool = false
    var attendedEvents : [String] = []
    var rsvpedEvents : [String] = []
    var groups : [String] = []
    var points : Int = 0
}
