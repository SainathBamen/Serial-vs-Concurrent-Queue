//
//  TasGroup.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 26/09/25.
//

import SwiftUI

// 1️⃣ Data Model
struct User3: Identifiable {
    let id = UUID()
    let url: String
    let data: String
}

// 2️⃣ ViewModel
class UsersTaskViewModel: ObservableObject {
    @Published var logs: [String] = []
    @Published var users: [User3] = []
    
    let urls = [
        "https://api.example.com/user/1",
        "https://api.example.com/user/2",
        "https://api.example.com/user/3",
        "https://api.example.com/user/4",
        "https://api.example.com/user/5"
    ]
    
    func fetchUsers() {
        logs.removeAll()
        users.removeAll()
        
        for url in urls {
            // हर URL के लिए एक नया Task
            Task {
                let delay = Int.random(in: 1...3)
                try? await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000_000)
                
                let user = User3(url: url, data: "User data from \(url) fetched in \(delay)s")
                
                // Main thread पर update करना ज़रूरी है
                await MainActor.run {
                    self.users.append(user)
                    self.logs.append("✅ Fetched: \(user.url)")
                }
            }
        }
    }
}

// 3️⃣ SwiftUI View
struct UsersTaskView: View {
    @StateObject var viewModel = UsersTaskViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Button("Fetch Users") {
                viewModel.fetchUsers()
            }
            .padding()
            .background(.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Text("Logs")
                .font(.headline)
                .padding(.top)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.logs, id: \.self) { log in
                        Text(log)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
            }
            
            Divider()
            
            Text("Fetched Users")
                .font(.headline)
            
            List(viewModel.users) { user in
                VStack(alignment: .leading) {
                    Text(user.data)
                        .font(.subheadline)
                }
            }
        }
        .padding()
    }
}

#Preview {
    UsersTaskView()
}
