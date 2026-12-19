import SwiftUI

@main
struct LinuxPhoneApp: App {
    var body: some Scene {
        WindowGroup {
            WebContainer()
                .background(Color.black)
                .ignoresSafeArea(.container, edges: .bottom)
                .preferredColorScheme(.dark)
        }
    }
}
