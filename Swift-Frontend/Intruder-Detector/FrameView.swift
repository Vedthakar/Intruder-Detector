//
//  FrameView.swift
//  Intruder-Detector
//
//  Created by Ved Thakar on 2025-05-25.
//
import SwiftUI

struct FrameView: View {
    var image: CGImage?
    private let label = Text("frame")
    
    var body: some View {
        Group {
                   if let image = image {
                       Image(image, scale: 1.0,orientation: .up, label: Text("balls"))
                           .resizable()
                           .scaledToFit()
                           .frame(height: 250)
                   } else {
                       Rectangle()
                           .background(Image("transparent-photoshop-psd-png-seamless-grid-pattern-background-transparent-photoshop-psd-png-seamless-grid-pattern-background-grey-175598426.webp"))
                           .border(Color(hex: 0x6536CF), width: 2)
                           .frame(height: 250)
                           .cornerRadius(30)
                   }
               }
               // make this view fill its parent and align its content at the top:
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).padding().ignoresSafeArea()
           }
}

struct FrameView_Previews: PreviewProvider {
    static var previews: some View {
        FrameView()
    }
}
