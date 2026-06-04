import SwiftUI

// Photos feature - placeholder that compiles cleanly
// Full photo management requires camera entitlement
struct PhotosView: View {
    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 52))
                        .foregroundColor(.accentY)
                    Text("Photo Documentation")
                        .font(BPFont.display(22))
                        .foregroundColor(.textPrimary)
                    Text("Add photos of your renovation progress, before/after comparisons, and damage records.")
                        .font(BPFont.body(15))
                        .foregroundColor(.textMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Text("Camera access requires device entitlement.\nAdd NSCameraUsageDescription to Info.plist.")
                        .font(BPFont.caption(12))
                        .foregroundColor(.textMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding()
            }
            .navigationTitle("Photos").navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
