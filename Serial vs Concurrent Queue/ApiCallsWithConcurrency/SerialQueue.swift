//
//  SerialQueue.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 18/07/25.
//

//import SwiftUI
//
//// MARK: - ViewModel with Serial Queue + async/await
//class SerialAPIAsyncViewModel: ObservableObject {
//    private let serialQueue = DispatchQueue(label: "com.example.serialAPIAsyncQueue")
//    
//    func fetchUser(id: Int) async throws -> String {
//        let urlString = "https://jsonplaceholder.typicode.com/users/\(id)"
//        guard let url = URL(string: urlString) else {
//            throw URLError(.badURL)
//        }
//        
//        let (data, _) = try await URLSession.shared.data(from: url)
//        return String(data: data, encoding: .utf8) ?? "⚠️ Failed to decode"
//    }
//    
//    func startSerialAPICalls() {
//        serialQueue.async {
//            Task {
//                for id in 1...3 {
//                    print("📡 Starting API call for User \(id)")
//                    do {
//                        let result = try await self.fetchUser(id: id)
//                        print("✅ User \(id) Data:\n\(result)")
//                    } catch {
//                        print("❌ Error for User \(id): \(error.localizedDescription)")
//                    }
//                }
//            }
//        }
//    }
//}
//
//// MARK: - SwiftUI View
//struct SerialAPIAsyncView: View {
//    @StateObject private var viewModel = SerialAPIAsyncViewModel()
//    
//    var body: some View {
//        VStack(spacing: 20) {
//            Text("🌐 Serial API Calls using async/await")
//                .font(.headline)
//            
//            Button("Start Serial Calls") {
//                viewModel.startSerialAPICalls()
//            }
//            .padding()
//            .background(Color.orange)
//            .foregroundColor(.white)
//            .cornerRadius(10)
//        }
//        .padding()
//    }
//}
//
//// MARK: - Preview
//#Preview {
//    SerialAPIAsyncView()
//}
//
//

import SwiftUI

// MARK: - User Model (Decodable)
struct User: Decodable, Identifiable {
    let id: Int
    let name: String
    let email: String
}

// MARK: - ViewModel with Serial Queue + async/await
class SerialAPIAsyncViewModel: ObservableObject {
    @Published var users: [User] = []
    private let serialQueue = DispatchQueue(label: "com.example.serialAPIAsyncQueue")
    
    func fetchUser(id: Int) async throws -> User {
        let urlString = "https://jsonplaceholder.typicode.com/users/\(id)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(User.self, from: data)
    }
    
    func startSerialAPICalls() {
        users.removeAll()
        
        serialQueue.async {
            Task { @MainActor in
                for id in 1...3 {
                    print("📡 Starting API call for User \(id)")
                    do {
                        let user = try await self.fetchUser(id: id)
                        print("✅ Got User \(user.name)")
                        self.users.append(user)
                    } catch {
                        print("❌ Error for User \(id): \(error.localizedDescription)")
                    }
                }
            }
        }
    }
}

// MARK: - SwiftUI View
struct SerialAPIAsyncView: View {
    @StateObject private var viewModel = SerialAPIAsyncViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("🌐 Serial API Calls using async/await")
                .font(.headline)
            
            Button("Start Serial Calls") {
                viewModel.startSerialAPICalls()
            }
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            List(viewModel.users) { user in
                VStack(alignment: .leading) {
                    Text("👤 \(user.name)")
                        .font(.headline)
                    Text("📧 \(user.email)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 5)
            }
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    SerialAPIAsyncView()
}
