//
//  NotAllowed_ListView.swift
//  Intruder-Detector
//
//  Created by Ved Thakar on 2025-05-22.
//
import SwiftUI

struct Main_Page: View {
    @State private var toggle1 = false
    @State private var toggle2 = false
    var image: CGImage?
    @StateObject private var model = FrameHandler()

    var body: some View {
        NavigationStack(){
            VStack(alignment: .leading, spacing: 20) {
                Text("Room Name")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: 0x6536CF))
                FrameView(image: model.frame).ignoresSafeArea(.all)
                Toggle("placeholders", isOn: $toggle1)
                    .font(.system(size: 35))
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: 0x6536CF)))
                
                Toggle("placeholder", isOn: $toggle2)
                    .font(.system(size: 35))
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: 0x6536CF)))
                Toggle("placeholder", isOn: $toggle2)
                    .font(.system(size: 35))
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: 0x6536CF)))
                
                HStack {
                    Button(action: {
                        print("Encrpt Button Tapped")
                    }) {
                        Text("Encrpt")
                            .font(.title)
                            .frame(maxWidth: 150)
                            .padding()
                            .background(Color(hex: 0x6536CF))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    Spacer()
                    Button(action: {
                        print("Reset Password Button Tapped")
                    }) {
                        Text("Reset")
                            .font(.title)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: 0x6536CF))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .padding(.top, 20)
                
                Spacer()
                
                HStack {
                    Button(action: {
                        print("Home Button Tapped")
                    }) {
                        Image(systemName: "house").font(.system(size: 30))
                    }.padding()
                    Spacer()
                    Button(action: {
                        print("Add Button Tapped")
                    }) {
                        Image(systemName: "plus").font(.system(size: 30))
                    }.padding()
                    Spacer()
                    Button(action: {
                        print("Settings Button Tapped")
                    }) {
                        Image(systemName: "gearshape").font(.system(size: 30))
                    }.padding()
                }.frame(maxWidth: .infinity, maxHeight: 600, alignment: .center)
                    .background(Color(hex: 0xF2F1F8))
                    .cornerRadius(20)
                    .padding()
            }
            .padding()
            .background(Color.white)
        }
    }
}

struct Main_Page_Previews: PreviewProvider {
    static var previews: some View {
        Main_Page()
    }
}
