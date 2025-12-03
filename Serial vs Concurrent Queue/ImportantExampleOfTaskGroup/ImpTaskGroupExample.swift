//
//  ImpTaskGroupExample.swift
//  Serial vs Concurrent Queue
//
//  Created by Sainath bamen on 27/09/25.
//

import SwiftUI

class TaskGroupDataManager{
    
    func fetchImagesAsyncWithLet()async throws -> [UIImage]{
        async let fetchImage1 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage2 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage3 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage4 = fetchImage(urlString: "https://picsum.photos/300")
        let (image1, image2, image3, image4) = await (try fetchImage1, try fetchImage2, try fetchImage3, try fetchImage4)
        return [image1, image2, image3, image4]
            
    }
    
    func fetchImagesWithTaskGroup() async throws -> [UIImage]{
        return try await withThrowingTaskGroup(of: UIImage.self){ group in
            var images: [UIImage] = []
            
            group.addTask {
                try await self.fetchImage(urlString: "https://picsum.photos/300")
            }
            
            group.addTask {
                try await self.fetchImage(urlString: "https://picsum.photos/300")
            }
            group.addTask {
                try await self.fetchImage(urlString: "https://picsum.photos/300")
            }
            group.addTask {
                try await self.fetchImage(urlString: "https://picsum.photos/300")
            }
            
            for try await imagesTask in group{
                images.append(imagesTask)
            }
            
            return images
        }
        
    }
    
    func fetchImage(urlString: String) async throws -> UIImage{
        guard let url = URL(string: urlString) else{
            throw URLError(.badURL)
        }
        do{
            let (data, _) = try await URLSession.shared.data(from: url, delegate: nil)
            if let image = UIImage(data: data){
                return image
            }else{
                throw URLError(.badURL)
            }
        }catch{
            throw error
        }
    }
}

class MyTaskGroupViewModel: ObservableObject{
    @Published var images: [UIImage] = []
    
    let manager = TaskGroupDataManager()
    
    func getImages() async {
        if let images = try? await manager.fetchImagesWithTaskGroup(){
            self.images.append(contentsOf: images)
        }
    }
}

struct ImpTaskGroupExample: View {
    //Object Of MyTaskGroupViewModel.
    @StateObject private var viewModel = MyTaskGroupViewModel()
    

    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        NavigationStack{
            ScrollView{
                LazyVGrid(columns: columns){
                    ForEach(viewModel.images, id: \.self){ image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                    }
                    
                }
            }
            .navigationTitle("Task Group")

        }
        .task {
            await viewModel.getImages()
        }
    }
}

#Preview {
    ImpTaskGroupExample()
}


/*import SwiftUI
 
 // MARK: - Models
 struct ImageModel: Identifiable {
     let id = UUID()
     let url: String
 }

 struct NameModel: Identifiable {
     let id = UUID()
     let name: String
 }

 // MARK: - Enum Wrapper
 enum FetchResult {
     case image(ImageModel)
     case name(NameModel)
 }

 // MARK: - ViewModel
 class MixedTaskGroupViewModel: ObservableObject {
     @Published var images: [ImageModel] = []
     @Published var names: [NameModel] = []
     @Published var logs: [String] = []
     
     let imageURLs = [
         "https://example.com/img1.png",
         "https://example.com/img2.png"
     ]
     
     let nameURLs = [
         "https://example.com/user1",
         "https://example.com/user2",
         "https://example.com/user3"
     ]
     
     func fetchAll() {
         images.removeAll()
         names.removeAll()
         logs.removeAll()
         
         Task {
             await withTaskGroup(of: FetchResult.self) { group in
                 // 🟢 Image URLs
                 for url in imageURLs {
                     group.addTask {
                         let delay = Int.random(in: 1...2)
                         try? await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000_000)
                         let img = ImageModel(url: url)
                         return .image(img)
                     }
                 }
                 
                 // 🔵 Name URLs
                 for url in nameURLs {
                     group.addTask {
                         let delay = Int.random(in: 1...3)
                         try? await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000_000)
                         let name = NameModel(name: "Name from \(url)")
                         return .name(name)
                     }
                 }
                 
                 // Collect results
                 for await result in group {
                     await MainActor.run {
                         switch result {
                         case .image(let img):
                             images.append(img)
                             logs.append("🖼️ Image fetched: \(img.url)")
                         case .name(let nm):
                             names.append(nm)
                             logs.append("👤 Name fetched: \(nm.name)")
                         }
                     }
                 }
             }
         }
     }
 }

 // MARK: - SwiftUI View
 struct MixedTaskGroupView: View {
     @StateObject var vm = MixedTaskGroupViewModel()
     
     var body: some View {
         VStack {
             Button("Fetch Data") { vm.fetchAll() }
                 .padding()
                 .background(.blue)
                 .foregroundColor(.white)
                 .cornerRadius(10)
             
             Text("Logs")
                 .font(.headline)
             
             ScrollView {
                 ForEach(vm.logs, id: \.self) { log in
                     Text(log)
                         .padding(5)
                         .frame(maxWidth: .infinity, alignment: .leading)
                         .background(Color.gray.opacity(0.2))
                         .cornerRadius(8)
                 }
             }
             .frame(height: 200)
             
             Divider()
             
             Text("Images")
                 .font(.headline)
             ForEach(vm.images) { img in
                 Text(img.url)
             }
             
             Text("Names")
                 .font(.headline)
             ForEach(vm.names) { name in
                 Text(name.name)
             }
         }
         .padding()
     }
 }

 #Preview {
     MixedTaskGroupView()
 }
*/
