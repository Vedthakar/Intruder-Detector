//
//  NotAllowedListView.swift
//  Intruder-Detector
//
//  Created by Ved Thakar on 2025-05-22.
//
import SwiftUI

struct NotAllowedListView: View {
    @State private var participantName: String = ""
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Button(action: {
                    // Action for going back
                }) {
                    Text("< Back")
                        .foregroundColor(.white)
                }

                Spacer()

                Text("FaceGuard")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "shield")
                    .foregroundColor(.white)
                    .padding()
            }
            .padding()

            // Spacer for some height
            Spacer(minLength: 30)

            // Title for Not Allowed area
            Text("Stranger Danger")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Spacer().frame(height: 20)

            // Placeholder for User Icon
            Rectangle()
                .fill(Color.black)
                .frame(width: 100, height: 100)
                .cornerRadius(12)
                .overlay(Text("+ Add Photo").foregroundColor(.gray).font(.subheadline))

            Spacer().frame(height: 20)

            // Text Field for Participant's Name
            VStack(alignment: .leading) {
                Text("Add Participant’s Name")
                    .foregroundColor(.white)
                TextField("Enter name...", text: $participantName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(5)
            }
            .padding(.horizontal)

            // Confirm Button
            Button(action: {
                // Confirm action logic
            }) {
                Text("Confirm")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal)

            Spacer()

            // Footer
            Text("FaceGuard")
                .font(.footnote)
                .foregroundColor(.white)
                .padding(.bottom, 10)
        }
        .padding()
        .background(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]), startPoint: .top, endPoint: .bottom))
        .ignoresSafeArea()
    }
}

struct NotAllowedListView_Previews: PreviewProvider {
    static var previews: some View {
        NotAllowedListView()
    }
}
