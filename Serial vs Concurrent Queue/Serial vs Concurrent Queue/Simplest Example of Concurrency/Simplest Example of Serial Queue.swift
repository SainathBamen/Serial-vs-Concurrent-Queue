//
//  Simplest Example of Serial Queue.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 18/07/25.
//

import SwiftUI

// MARK: - ViewModel with async/await
@MainActor
class AsyncSerialTaskViewModel: ObservableObject {
    @Published var logs: [String] = []

    func runSerialTasks() {
        Task {
            for i in 1...5 {
                logs.append("🔃 Starting Task \(i)")
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 sec delay
                logs.append("✅ Finished Task \(i)")
            }
        }
    }
}

struct SerialQueueView: View {
    @StateObject private var viewModel = AsyncSerialTaskViewModel()

    var body: some View {
        VStack(spacing: 20) {
            Text("🌀 Async/Await Serial Tasks")
                .font(.title2)
                .bold()

            Button("Run Serial Tasks") {
                viewModel.runSerialTasks()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(viewModel.logs, id: \.self) { log in
                        Text(log)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(5)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
        }
        .padding()
    }
}

#Preview {
    SerialQueueView()
}
