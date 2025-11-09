import SwiftUI

import SwiftUI
extension Color {
    /// Initialize SwiftUI Color from a hex code (e.g. 0xFF0000) and optional opacity
    init(hex: Int, opacity: Double = 1.0) {
        let red   = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8)  & 0xFF) / 255.0
        let blue  = Double(hex         & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}


struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                Spacer()
                
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 8) {
                        Text("Faceguard")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                        
                        Image(systemName: "shield")
                            .font(.system(size: 70))
                            .foregroundColor(.white)
                    }
                    
                    Text("Slogan")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                        .padding(.top, 10)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                NavigationLink(destination: Allowed_listView()){
                    Text("Get Started")
                        .frame(minWidth: 200, minHeight: 50)
                        .foregroundColor(.purple)
                        .background(Color(hex: 0xFCFAFF))
                        .cornerRadius(25)
                        .padding(.top, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            
                Spacer()
            }
            .frame(width: 375, height: 812)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: 0x7F55D7),
                        Color(hex: 0xB38EFD)
                    ]),
                    startPoint: .top,
                    endPoint: .center
                ),
            )
            .edgesIgnoringSafeArea(.all)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
