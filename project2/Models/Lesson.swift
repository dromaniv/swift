//
//  Lesson.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import Foundation
import SwiftData

enum LessonStatus: String, Codable, CaseIterable {
    case planned = "Planned"
    case done = "Done"
    case paid = "Paid"
}

@Model
final class Lesson {
    var date: Date
    var duration: Int
    var price: Decimal
    var statusRaw: String
    var notes: String

    var student: Student?

    var status: LessonStatus {
        get {
            LessonStatus(rawValue: statusRaw) ?? .planned
        }
        set {
            statusRaw = newValue.rawValue
        }
    }

    init(
        date: Date = Date(),
        duration: Int = 60,
        price: Decimal = 0,
        status: LessonStatus = .planned,
        notes: String = ""
    ) {
        self.date = date
        self.duration = duration
        self.price = price
        self.statusRaw = status.rawValue
        self.notes = notes
    }
}

