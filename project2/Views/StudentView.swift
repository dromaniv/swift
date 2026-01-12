//
//  StudentView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct StudentView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var student: Student

    @State private var selectedDate = Date()
    @State private var showAllLessons = false
    @State private var showingAddLesson = false
    @State private var showingEditStudent = false
    @State private var showingAddDeposit = false
    @State private var selectedLesson: Lesson?

    private var calendar: Calendar {
        Calendar.current
    }

    private var currentYear: Int {
        calendar.component(.year, from: selectedDate)
    }

    private var currentMonth: Int {
        calendar.component(.month, from: selectedDate)
    }

    private var filteredLessons: [Lesson] {
        if showAllLessons {
            return student.lessons.sorted { $0.date > $1.date }
        } else {
            let startOfMonth = selectedDate.startOfMonth()
            let endOfMonth = selectedDate.endOfMonth()
            return student.lessons
                .filter { $0.date >= startOfMonth && $0.date <= endOfMonth }
                .sorted { $0.date > $1.date }
        }
    }

    private var carryoverBalance: Decimal {
        let startOfMonth = selectedDate.startOfMonth()
        return student.carryoverBalance(before: startOfMonth)
    }

    private var currentMonthBalance: Decimal {
        student.balanceForMonth(year: currentYear, month: currentMonth)
    }

    var body: some View {
        List {
            // Balance Section
            Section {
                HStack {
                    Text("Carryover Balance:")
                    Spacer()
                    Text(formatBalance(carryoverBalance))
                        .foregroundColor(Color.forBalance(carryoverBalance))
                }
                HStack {
                    Text("Current Month:")
                    Spacer()
                    Text(formatBalance(currentMonthBalance))
                        .foregroundColor(Color.forBalance(currentMonthBalance))
                }
                HStack {
                    Text("Total Balance:")
                        .bold()
                    Spacer()
                    Text(formatBalance(student.balance))
                        .bold()
                        .foregroundColor(Color.forBalance(student.balance))
                }
            }

            // Lessons Section
            Section {
                ForEach(filteredLessons) { lesson in
                    Button(action: { selectedLesson = lesson }) {
                        HStack {
                            statusIcon(for: lesson.status)
                            VStack(alignment: .leading) {
                                Text(formatDate(lesson.date))
                                    .font(.headline)
                                if !lesson.notes.isEmpty {
                                    Text(lesson.notes)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            Text(formatBalance(lesson.price))
                                .foregroundColor(.primary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteLesson)
            } header: {
                HStack {
                    if !showAllLessons {
                        Button(action: previousMonth) {
                            Image(systemName: "chevron.left")
                        }
                        Text(formatMonthYear(selectedDate))
                        Button(action: nextMonth) {
                            Image(systemName: "chevron.right")
                        }
                    } else {
                        Text("All Lessons")
                    }
                }
            }
        }
        .navigationTitle(student.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingAddLesson = true }) {
                        Label("Add Lesson", systemImage: "calendar.badge.plus")
                    }
                    Button(action: { showingEditStudent = true }) {
                        Label("Edit Student", systemImage: "person.circle")
                    }
                    Button(action: { showingAddDeposit = true }) {
                        Label("Add Deposit", systemImage: "dollarsign.circle")
                    }
                    Divider()
                    Button(action: { showAllLessons.toggle() }) {
                        Label(showAllLessons ? "Show Current Month" : "Show All", systemImage: "calendar")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddLesson) {
            LessonDetailsView(student: student, lesson: nil)
        }
        .sheet(isPresented: $showingEditStudent) {
            LessonSettingsView(student: student)
        }
        .sheet(isPresented: $showingAddDeposit) {
            DepositView(student: student, deposit: nil)
        }
        .sheet(item: $selectedLesson) { lesson in
            LessonDetailsView(student: student, lesson: lesson)
        }
    }

    private func statusIcon(for status: LessonStatus) -> some View {
        let color: Color
        let icon: String

        switch status {
        case .paid:
            color = .green
            icon = "checkmark.circle.fill"
        case .done:
            color = .red
            icon = "circle.fill"
        case .planned:
            color = .blue
            icon = "circle"
        }

        return Image(systemName: icon)
            .foregroundColor(color)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func formatMonthYear(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }

    private func formatBalance(_ balance: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: balance)) ?? "$0.00"
    }

    private func previousMonth() {
        if let newDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) {
            selectedDate = newDate
        }
    }

    private func nextMonth() {
        if let newDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) {
            selectedDate = newDate
        }
    }

    private func deleteLesson(at offsets: IndexSet) {
        for index in offsets {
            let lesson = filteredLessons[index]
            modelContext.delete(lesson)
        }
    }
}

