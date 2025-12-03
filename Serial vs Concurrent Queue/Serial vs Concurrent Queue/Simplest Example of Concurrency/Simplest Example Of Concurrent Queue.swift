//
//  Simplest Example Of Concurrent Queue.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 18/07/25.
//

import SwiftUI

class TaskViewModel: ObservableObject {
    @Published var logs: [String] = []

    func runTasks() {
        logs.removeAll()
        
        Task {
            await withTaskGroup(of: String.self) { group in
                // 5 tasks add karo
                for i in 1...5 {
                    group.addTask {
                        let seconds = Int.random(in: 1...3)
                        try? await Task.sleep(nanoseconds: UInt64(seconds) * 1_000_000_000)
                        return "✅ Task \(i) done in \(seconds) sec"
                    }
                }
                
                // results logs mai add karo
                for await result in group {
                    logs.append(result)
                }
            }
        }
    }
}


struct SimpleConcurrentView: View {
    @StateObject var viewModel = TaskViewModel()

    var body: some View {
        VStack {
            Button("Run Tasks") {
                viewModel.runTasks()
            }
            .padding()
            .background(.blue)
            .foregroundColor(.white)
            .cornerRadius(10)

            ScrollView {
                ForEach(viewModel.logs, id: \.self) { log in
                    Text(log)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .padding()
        }
        .padding()
    }
}

#Preview {
    SimpleConcurrentView()
}
