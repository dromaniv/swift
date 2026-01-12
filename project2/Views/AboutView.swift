//
//  AboutView.swift
//  project2
//
//  Created by Dmytro Romaniv on 12/01/2026.
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                    .padding(.top, 50)

                Text("Tutoring Manager")
                    .font(.largeTitle)
                    .bold()

                Text("Version 1.0")
                    .font(.title3)
                    .foregroundColor(.secondary)

                Spacer()

                VStack(spacing: 10) {
                    Text("Created by")
                        .font(.headline)
                    Text("Dmytro Romaniv")
                        .font(.title2)

                    Text("© 2026 All Rights Reserved")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 20)
                }
                .padding(.bottom, 50)
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AboutView()
}

