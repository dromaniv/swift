//
//  LessonDetailsView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct LessonDetailsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let student: Student
    let lesson: Lesson?

    @State private var date: Date = Date()
    @State private var duration: Int = 60
    @State private var price: String = ""
    @State private var notes: String = ""
    @State private var status: LessonStatus = .planned

    private var isNewLesson: Bool {
        lesson == nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Lesson Details") {
                    DatePicker("Date & Time", selection: $date)

                    Picker("Duration", selection: $duration) {
                        Text("30 minutes").tag(30)
                        Text("45 minutes").tag(45)
                        Text("60 minutes").tag(60)
                        Text("90 minutes").tag(90)
                        Text("120 minutes").tag(120)
                    }

                    TextField("Price", text: $price)
                        .keyboardType(.decimalPad)
                }

                Section("Status") {
                    Picker("Status", selection: $status) {
                        ForEach(LessonStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notes") {
                    TextField("Comment", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(isNewLesson ? "New Lesson" : "Edit Lesson")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveLesson()
                        dismiss()
                    }
                }
            }
            .onAppear {
                if let lesson = lesson {
                    date = lesson.date
                    duration = lesson.duration
                    price = String(describing: lesson.price)
                    notes = lesson.notes
                    status = lesson.status
                } else {
                    // Pre-fill with student defaults
                    duration = student.defaultDuration
                    price = String(describing: student.defaultPrice)

                    // If student has a default day and time, set to next occurrence
                    if let defaultDay = student.defaultDay,
                       let defaultStartTime = student.defaultStartTime {
                        date = nextOccurrence(of: defaultDay, at: defaultStartTime)
                    }
                }
            }
        }
    }

    private func saveLesson() {
        let lessonPrice = Decimal(string: price) ?? 0

        if let lesson = lesson {
            // Update existing lesson
            lesson.date = date
            lesson.duration = duration
            lesson.price = lessonPrice
            lesson.notes = notes
            lesson.status = status
        } else {
            // Create new lesson
            let newLesson = Lesson(
                date: date,
                duration: duration,
                price: lessonPrice,
                status: status,
                notes: notes
            )
            newLesson.student = student
            modelContext.insert(newLesson)
        }
    }

    private func nextOccurrence(of weekday: Int, at time: Date) -> Date {
        let calendar = Calendar.current
        let today = Date()
        let currentWeekday = calendar.component(.weekday, from: today)

        // Convert weekday (1=Monday) to Calendar weekday (1=Sunday, 2=Monday, etc.)
        let targetWeekday = weekday == 7 ? 1 : weekday + 1

        var daysToAdd = targetWeekday - currentWeekday
        if daysToAdd <= 0 {
            daysToAdd += 7
        }

        guard let nextDate = calendar.date(byAdding: .day, value: daysToAdd, to: today) else {
            return today
        }

        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        var components = calendar.dateComponents([.year, .month, .day], from: nextDate)
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute

        return calendar.date(from: components) ?? today
    }
}

