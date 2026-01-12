//
//  ContentView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            MainView()
                .tabItem {
                    Label("Students", systemImage: "person.3.fill")
                }

            ReportsView()
                .tabItem {
                    Label("Reports", systemImage: "chart.bar.doc.horizontal")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Student.self, Lesson.self, Deposit.self])
}
