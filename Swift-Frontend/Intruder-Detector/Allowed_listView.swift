
import SwiftUI

struct Allowed_listView: View {
    @State private var participantName: String = ""

    var body: some View {
        NavigationStack {
            VStack {
                // Navigation Row with Title and Icon
                HStack {
                    NavigationLink(destination: ContentView()) {
                        Spacer()
                        Text("FaceGuard")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: "shield") // Placeholder for the icon
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                .padding(.top, 50)

                Spacer().frame(height: 40)

                // Main Title
                Text("Welcome User!")
                    .font(.system(size: 60))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer().frame(height: 20)

                // Add Photo Section
                VStack {
                    Image("Profile Pic")
                        .frame(width: 200, height: 200)
                }
                .padding(.bottom, 20)

                // Text Field for Participant's Na
                HStack{
                    NavigationLink(destination: Add_Image_To_List()){
                        Text("Allowed")
                            .frame(minWidth: 170, minHeight: 50)
                            .foregroundColor(.purple)
                            .background(Color(hex: 0xFCFAFF))
                            .cornerRadius(25)
                    }
                    .padding(.top, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer()
                    
                    NavigationLink(destination: Add_Image_To_List()) {
                        Text("Not Allowed")
                            .frame(minWidth: 170, minHeight: 50)
                            .foregroundColor(.purple)
                            .background(Color(hex: 0xFCFAFF))
                            .cornerRadius(25)
                    }
                    .padding(.top, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer()
                }.frame(width: .infinity, height: 50, alignment: .center)
                Spacer()
                Spacer()
                // Confirm Button
                Button(action: {
                    // Action for Confirm button
                    print("Confirm tapped with name: \(participantName)")
                })  {
                    Text("Confirm")
                        .frame(minWidth: 220, minHeight: 55)
                        .font(.system(size: 30))
                        .foregroundColor(.purple)
                        .background(Color(hex: 0xFCFAFF))
                        .cornerRadius(25)
                }
                .padding(.top, 20)
                .frame(maxWidth: .infinity, alignment: .center)

                Spacer()
            }
            .frame(width: 375, height: 812)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: 0xB38EFD),
                        Color(hex: 0x794FD3)
                    ]),
                    startPoint: .top,
                    endPoint: .center
                ),
            )
            .edgesIgnoringSafeArea(.all)
        }
    }
}

struct Allowed_listView_Previews: PreviewProvider {
    static var previews: some View {
        Allowed_listView()
    }
}
