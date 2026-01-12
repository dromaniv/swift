//
//  Extensions.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import Foundation
import SwiftUI

extension Decimal {
    var doubleValue: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}

extension Date {
    func startOfMonth() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    func endOfMonth() -> Date {
        let calendar = Calendar.current
        guard let startOfNextMonth = calendar.date(byAdding: DateComponents(month: 1), to: self.startOfMonth()) else {
            return self
        }
        return calendar.date(byAdding: .second, value: -1, to: startOfNextMonth) ?? self
    }
}

extension Color {
    static func forBalance(_ balance: Decimal) -> Color {
        if balance > 0 {
            return .green
        } else if balance < 0 {
            return .red
        } else {
            return .primary
        }
    }
}

