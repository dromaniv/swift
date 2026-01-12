//
//  DepositView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct DepositView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let student: Student
    let deposit: Deposit?

    @State private var date: Date = Date()
    @State private var amount: String = ""
    @State private var notes: String = ""

    private var isNewDeposit: Bool {
        deposit == nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Deposit Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)

                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                }

                Section("Notes") {
                    TextField("Comment", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(isNewDeposit ? "New Deposit" : "Edit Deposit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveDeposit()
                        dismiss()
                    }
                }
            }
            .onAppear {
                if let deposit = deposit {
                    date = deposit.date
                    amount = String(describing: deposit.amount)
                    notes = deposit.notes
                }
            }
        }
    }

    private func saveDeposit() {
        let depositAmount = Decimal(string: amount) ?? 0

        if let deposit = deposit {
            // Update existing deposit
            deposit.date = date
            deposit.amount = depositAmount
            deposit.notes = notes
        } else {
            // Create new deposit
            let newDeposit = Deposit(
                date: date,
                amount: depositAmount,
                notes: notes
            )
            newDeposit.student = student
            modelContext.insert(newDeposit)
        }
    }
}

