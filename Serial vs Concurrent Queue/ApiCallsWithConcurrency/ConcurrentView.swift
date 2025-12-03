//
//  ConcurrentView.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 18/07/25.
//
import SwiftUI

// MARK: - User Model
struct User2: Identifiable, Codable {
    let id: Int
    let name: String
    let email: String
}

// MARK: - ViewModel
class ConcurrentAPIViewModel: ObservableObject {
    @Published var users: [User2] = []

    private let concurrentQueue = DispatchQueue(label: "com.example.concurrentAPIQueue", attributes: .concurrent)

    func fetchUser(userID: Int) {
        concurrentQueue.async {
            guard let url = URL(string: "https://jsonplaceholder.typicode.com/users/\(userID)") else { return }

            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data {
                    if let user = try? JSONDecoder().decode(User2.self, from: data) {
                        DispatchQueue.main.async {
                            self.users.append(user)
                        }
                    }
                }
            }.resume()
        }
    }

    func fetchAllUsers() {
        users.removeAll()
        for id in 1...3 {
            fetchUser(userID: id)
        }
    }
}

// MARK: - View
struct ConcurrentAPIExampleView: View {
    @StateObject private var viewModel = ConcurrentAPIViewModel()

    var body: some View {
        VStack(spacing: 20) {
            Text("⚡ Concurrent API Calls")
                .font(.title2)
                .bold()

            Button("Fetch Users Concurrently") {
                viewModel.fetchAllUsers()
            }
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)

            List(viewModel.users) { user in
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name).font(.headline)
                    Text(user.email).font(.subheadline).foregroundColor(.gray)
                }
            }
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    ConcurrentAPIExampleView()
}
