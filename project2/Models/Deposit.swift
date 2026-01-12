//
//  Deposit.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import Foundation
import SwiftData

@Model
final class Deposit {
    var date: Date
    var amount: Decimal
    var notes: String

    var student: Student?

    init(
        date: Date = Date(),
        amount: Decimal = 0,
        notes: String = ""
    ) {
        self.date = date
        self.amount = amount
        self.notes = notes
    }
}

