//
//  Add_Image_To_List.swift
//  Intruder-Detector
//
//  Created by Ved Thakar on 2025-05-22.
//
import SwiftUI
import UIKit
import PhotosUI

struct Add_Image_To_List: View {
    @State private var photosPickerItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var uploadStatus: String?
    
    var body: some View {
        VStack {
            Text("Add to your list…")
                .font(.system(size: 70))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .fontWeight(.bold)
                .foregroundColor(Color(hex: 0x6536CF))
            
            Text("placeholder…")
              .font(.system(size: 40))
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding()
              .foregroundColor(Color(hex: 0x6536CF))
            Spacer()
            PhotosPicker(
                selection: $photosPickerItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(hex: 0x6536CF), lineWidth: 2)
                    .frame(width: 300, height: 300)
                    .overlay {
                        if let img = selectedImage {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 280, height: 280)
                        } else {
                            Text("+")
                                .font(.system(size: 150))
                                .foregroundColor(Color(hex: 0x6536CF))
                        }
                    }
            }
            .onChange(of: photosPickerItem) { oldItem, newItem in
                print("balls")
                // only run when the picker actually changed
                guard oldItem != newItem else { return }
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        selectedImage = uiImage
                    }
                }
            }
            // ——— Upload Button ———
            if selectedImage != nil {
                Button("Upload Image") {
                    uploadImage()
                }
                .padding(.top)
            }
            
            // ——— Status Feedback ———
            if let status = uploadStatus {
                Text(status)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
            
            Spacer()
            
            // ——— Confirm Navigation ———
            NavigationLink(destination: Main_Page()) {
                Text("Confirm")
                    .font(.system(size: 30, weight: .bold))
                    .frame(width: 230, height: 70)
                    .background(selectedImage == nil
                                ? Color.gray.opacity(0.5)
                                : Color(hex: 0x6536CF))
                    .foregroundColor(.white)
                    .cornerRadius(30)
            }
            .disabled(selectedImage == nil)
            .padding(.bottom, 50)
        }
        .navigationTitle("Add to your list…")
    }
    
    private func uploadImage() {
        guard let image = selectedImage,
              let data = image.pngData()
        else {
            uploadStatus = "No image to upload"
            return
        }
        print("uploading…")

        let url = URL(string: "http://172.20.10.6:5001/upload")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("image/png", forHTTPHeaderField: "Content-Type")
        request.httpBody = data
        print("before URLSESSON")
        URLSession.shared.dataTask(with: request) { data, response, error in
            print("Before e")
            if let e = error {
                print("📡 Error:", e)
                uploadStatus = "Error: \(e.localizedDescription)"
                return
            }
            guard let http = response as? HTTPURLResponse else {
                uploadStatus = "No HTTP response"
                return
            }
            print("📡 Status code:", http.statusCode)
            if http.statusCode == 200 {
                uploadStatus = "Upload succeeded!"
            } else {
                let body = String(data: data ?? Data(), encoding: .utf8) ?? ""
                print("📡 Response body:", body)
                uploadStatus = "Upload failed (\(http.statusCode))"
            }
        }
        .resume()
    }
}
