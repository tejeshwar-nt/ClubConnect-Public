//
//  Tag.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/27/24.
//

import Foundation
import SwiftUI

struct Tag: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var weight: Int
    
    var color: Color {
        let hash = id.hash
        let red = Double((hash & 0xFF0000) >> 16) / 255.0
        let green = Double((hash & 0x00FF00) >> 8) / 255.0
        let blue = Double(hash & 0x0000FF) / 255.0
        
        return Color(red: red, green: green, blue: blue)
    }
}
