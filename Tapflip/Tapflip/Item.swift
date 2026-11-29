//
//  Item.swift
//  Tapflip
//
//  Created by Shabdan Dzhumabekov on 29. 11. 2026..
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
