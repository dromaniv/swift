//
//  ReportsView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct ReportsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Student.name) private var students: [Student]

    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var selectedMonth: Int = 0 // 0 = All months
    @State private var selectedStudent: Student?
    @State private var showingShareSheet = false
    @State private var csvToShare: String = ""

    private var availableYears: [Int] {
        var years = Set<Int>()
        for student in students {
            for lesson in student.lessons {
                let year = Calendar.current.component(.year, from: lesson.date)
                years.insert(year)
            }
        }
        return years.sorted().reversed()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Filters") {
                    Picker("Year", selection: $selectedYear) {
                        ForEach(availableYears, id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }

                    Picker("Month", selection: $selectedMonth) {
                        Text("All").tag(0)
                        ForEach(1...12, id: \.self) { month in
                            Text(monthName(month)).tag(month)
                        }
                    }
                }

                Section("Generate Report") {
                    Button("Generate All Students") {
                        csvToShare = generateAllStudentsReport()
                        showingShareSheet = true
                    }

                    Button("Generate Single Student") {
                        if let student = selectedStudent {
                            csvToShare = generateStudentReport(student: student)
                            showingShareSheet = true
                        }
                    }
                    .disabled(selectedStudent == nil)

                    Picker("Select Student", selection: $selectedStudent) {
                        Text("None").tag(nil as Student?)
                        ForEach(students) { student in
                            Text(student.name).tag(student as Student?)
                        }
                    }

                    Button("Generate All Time") {
                        csvToShare = generateAllTimeReport()
                        showingShareSheet = true
                    }
                }
            }
            .navigationTitle("Reports")
            .sheet(isPresented: $showingShareSheet) {
                ShareSheetWrapper(csvContent: csvToShare)
            }
        }
    }

    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        var components = DateComponents()
        components.month = month
        let date = Calendar.current.date(from: components) ?? Date()
        return formatter.string(from: date)
    }

    private func generateAllStudentsReport() -> String {
        var csv = "Student;Date;Duration;Price;Status;Notes\n"

        let filteredStudents = students.sorted { $0.name < $1.name }

        for student in filteredStudents {
            let lessons = filterLessons(student.lessons)
            for lesson in lessons.sorted(by: { $0.date < $1.date }) {
                csv += formatLessonRow(student: student, lesson: lesson)
            }
        }

        return csv
    }

    private func generateStudentReport(student: Student) -> String {
        var csv = "Student;Date;Duration;Price;Status;Notes\n"

        let lessons = filterLessons(student.lessons)
        for lesson in lessons.sorted(by: { $0.date < $1.date }) {
            csv += formatLessonRow(student: student, lesson: lesson)
        }

        return csv
    }

    private func generateAllTimeReport() -> String {
        var csv = "Student;Date;Duration;Price;Status;Notes\n"

        let filteredStudents = students.sorted { $0.name < $1.name }

        for student in filteredStudents {
            let lessons = student.lessons.sorted { $0.date < $1.date }
            for lesson in lessons {
                csv += formatLessonRow(student: student, lesson: lesson)
            }
        }

        return csv
    }

    private func filterLessons(_ lessons: [Lesson]) -> [Lesson] {
        return lessons.filter { lesson in
            let calendar = Calendar.current
            let lessonYear = calendar.component(.year, from: lesson.date)
            let lessonMonth = calendar.component(.month, from: lesson.date)

            if lessonYear != selectedYear {
                return false
            }

            if selectedMonth != 0 && lessonMonth != selectedMonth {
                return false
            }

            return true
        }
    }

    private func formatLessonRow(student: Student, lesson: Lesson) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        let dateStr = dateFormatter.string(from: lesson.date)

        let priceStr = String(describing: lesson.price)
        let notesStr = lesson.notes.replacingOccurrences(of: ";", with: ",")

        return "\(student.name);\(dateStr);\(lesson.duration);\(priceStr);\(lesson.status.rawValue);\(notesStr)\n"
    }
}

#Preview {
    ReportsView()
        .modelContainer(for: [Student.self, Lesson.self, Deposit.self])
}

// Helper wrapper to handle share sheet with CSV content
struct ShareSheetWrapper: View {
    let csvContent: String

    var body: some View {
        if let data = csvContent.data(using: .utf8) {
            let tempURL = createTempFile(data: data)
            // Share both URL and text for better simulator compatibility
            ShareSheet(activityItems: [tempURL, csvContent as Any])
        } else {
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 50))
                    .foregroundColor(.orange)
                Text("Error Creating CSV")
                    .font(.headline)
                Text("Unable to generate CSV file")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }

    private func createTempFile(data: Data) -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HHmmss"
        let filename = "tutoring_report_\(formatter.string(from: Date())).csv"

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(filename)

        do {
            try data.write(to: tempURL, options: .atomic)
        } catch {
            print("⚠️ Error writing CSV file: \(error.localizedDescription)")
        }

        return tempURL
    }
}

