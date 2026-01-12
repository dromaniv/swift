//
//  LessonSettingsView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct LessonSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let student: Student?

    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var defaultDay: Int = 1
    @State private var defaultStartTime: Date = Date()
    @State private var defaultDuration: Int = 60
    @State private var defaultPrice: String = ""
    @State private var isArchived: Bool = false
    @State private var hasDefaultDay: Bool = false

    private var isNewStudent: Bool {
        student == nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Student Information") {
                    TextField("Name", text: $name)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Default Schedule") {
                    Toggle("Set Default Day", isOn: $hasDefaultDay)

                    if hasDefaultDay {
                        Picker("Day of Week", selection: $defaultDay) {
                            Text("Monday").tag(1)
                            Text("Tuesday").tag(2)
                            Text("Wednesday").tag(3)
                            Text("Thursday").tag(4)
                            Text("Friday").tag(5)
                            Text("Saturday").tag(6)
                            Text("Sunday").tag(7)
                        }

                        DatePicker("Start Time", selection: $defaultStartTime, displayedComponents: .hourAndMinute)
                    }

                    Picker("Duration", selection: $defaultDuration) {
                        Text("30 minutes").tag(30)
                        Text("45 minutes").tag(45)
                        Text("60 minutes").tag(60)
                        Text("90 minutes").tag(90)
                        Text("120 minutes").tag(120)
                    }
                }

                Section("Financial") {
                    TextField("Default Price", text: $defaultPrice)
                        .keyboardType(.decimalPad)

                    if !isNewStudent {
                        HStack {
                            Text("Total Balance:")
                                .bold()
                            Spacer()
                            if let student = student {
                                Text(formatBalance(student.balance))
                                    .foregroundColor(Color.forBalance(student.balance))
                                    .bold()
                            }
                        }
                    }
                }

                if !isNewStudent {
                    Section("Archive") {
                        Toggle("Archive Student", isOn: $isArchived)
                        Text("Archived students are hidden from the main list")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(isNewStudent ? "New Student" : "Edit Student")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveStudent()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let student = student {
                    name = student.name
                    notes = student.notes
                    defaultDay = student.defaultDay ?? 1
                    hasDefaultDay = student.defaultDay != nil
                    defaultStartTime = student.defaultStartTime ?? Date()
                    defaultDuration = student.defaultDuration
                    defaultPrice = String(describing: student.defaultPrice)
                    isArchived = student.isArchived
                }
            }
        }
    }

    private func saveStudent() {
        let price = Decimal(string: defaultPrice) ?? 0

        if let student = student {
            // Update existing student
            student.name = name
            student.notes = notes
            student.defaultDay = hasDefaultDay ? defaultDay : nil
            student.defaultStartTime = hasDefaultDay ? defaultStartTime : nil
            student.defaultDuration = defaultDuration
            student.defaultPrice = price
            student.isArchived = isArchived
        } else {
            // Create new student
            let newStudent = Student(
                name: name,
                notes: notes,
                defaultDay: hasDefaultDay ? defaultDay : nil,
                defaultStartTime: hasDefaultDay ? defaultStartTime : nil,
                defaultDuration: defaultDuration,
                defaultPrice: price,
                isArchived: false
            )
            modelContext.insert(newStudent)
        }
    }

    private func formatBalance(_ balance: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: balance)) ?? "$0.00"
    }
}

