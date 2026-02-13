//
//  Question.swift
//  ClubConnect
//
//  Created by Vamsi Putti on 10/30/24.
//

import Foundation
import SwiftUI

protocol Question : Identifiable, Hashable, Codable {
    var id: UUID { get }
    var question : String { get }
    
}

class ThemeColor {
    static let CCPink = Color(red: 1.0, green: 67/255, blue: 131/255)
    static let CCBlue = Color(red: 20/255, green: 206/255, blue: 243/255, opacity: 0.2)
    static let CCLightPink = Color(red: 255/255, green: 209/255, blue: 223/255)
}

