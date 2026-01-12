//
//  MainView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Student.name) private var allStudents: [Student]
    @State private var showingAbout = false
    @State private var showingAddStudent = false
    @State private var deleteError: String?

    private var activeStudents: [Student] {
        allStudents.filter { !$0.isArchived }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(activeStudents) { student in
                    NavigationLink(destination: StudentView(student: student)) {
                        HStack {
                            Text(student.name)
                                .font(.headline)
                            Spacer()
                            Text(formatBalance(student.balance))
                                .foregroundColor(Color.forBalance(student.balance))
                                .font(.subheadline)
                        }
                    }
                }
                .onDelete(perform: deleteStudent)
            }
            .navigationTitle("Students")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingAbout = true }) {
                        Image(systemName: "info.circle")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddStudent = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
            .sheet(isPresented: $showingAddStudent) {
                LessonSettingsView(student: nil)
            }
            .alert("Cannot Delete Student", isPresented: .constant(deleteError != nil)) {
                Button("OK") {
                    deleteError = nil
                }
            } message: {
                if let error = deleteError {
                    Text(error)
                }
            }
        }
    }

    private func deleteStudent(at offsets: IndexSet) {
        for index in offsets {
            let student = activeStudents[index]
            if student.lessons.count > 0 {
                deleteError = "Cannot delete \(student.name). Student has \(student.lessons.count) lesson(s)."
            } else {
                modelContext.delete(student)
            }
        }
    }

    private func formatBalance(_ balance: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: balance)) ?? "$0.00"
    }
}

#Preview {
    MainView()
        .modelContainer(for: [Student.self, Lesson.self, Deposit.self])
}

