//
//  Student.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import Foundation
import SwiftData

@Model
final class Student {
    var id: UUID
    var name: String
    var notes: String
    var defaultDay: Int?
    var defaultStartTime: Date?
    var defaultDuration: Int
    var defaultPrice: Decimal
    var isArchived: Bool

    @Relationship(deleteRule: .cascade, inverse: \Lesson.student)
    var lessons: [Lesson] = []

    @Relationship(deleteRule: .cascade, inverse: \Deposit.student)
    var deposits: [Deposit] = []

    init(
        id: UUID = UUID(),
        name: String = "",
        notes: String = "",
        defaultDay: Int? = nil,
        defaultStartTime: Date? = nil,
        defaultDuration: Int = 60,
        defaultPrice: Decimal = 0,
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.defaultDay = defaultDay
        self.defaultStartTime = defaultStartTime
        self.defaultDuration = defaultDuration
        self.defaultPrice = defaultPrice
        self.isArchived = isArchived
    }

    // Computed property for balance
    var balance: Decimal {
        let totalDeposits = deposits.reduce(Decimal(0)) { $0 + $1.amount }
        let totalLessonsCost = lessons
            .filter { $0.status == .done || $0.status == .paid }
            .reduce(Decimal(0)) { $0 + $1.price }
        return totalDeposits - totalLessonsCost
    }

    // Calculate carryover balance up to a specific date
    func carryoverBalance(before date: Date) -> Decimal {
        let depositsBeforeDate = deposits
            .filter { $0.date < date }
            .reduce(Decimal(0)) { $0 + $1.amount }
        let lessonsCostBeforeDate = lessons
            .filter { ($0.status == .done || $0.status == .paid) && $0.date < date }
            .reduce(Decimal(0)) { $0 + $1.price }
        return depositsBeforeDate - lessonsCostBeforeDate
    }

    // Calculate balance for a specific month
    func balanceForMonth(year: Int, month: Int) -> Decimal {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1

        guard let startDate = calendar.date(from: components),
              let endDate = calendar.date(byAdding: DateComponents(month: 1), to: startDate) else {
            return 0
        }

        let depositsInMonth = deposits
            .filter { $0.date >= startDate && $0.date < endDate }
            .reduce(Decimal(0)) { $0 + $1.amount }
        let lessonsCostInMonth = lessons
            .filter { ($0.status == .done || $0.status == .paid) && $0.date >= startDate && $0.date < endDate }
            .reduce(Decimal(0)) { $0 + $1.price }
        return depositsInMonth - lessonsCostInMonth
    }
}

