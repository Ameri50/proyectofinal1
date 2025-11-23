import SwiftUI

struct LaunchLogoView: View {
    @State private var appear = false

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Logo desde Assets
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundStyle(.black)
                    .accessibility(hidden: true)

                VStack(spacing: 8) {
                    Text("Bienvenido")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(.black)
                    
                    Text("Tu tienda de tecnología favorita")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
            }
            .scaleEffect(appear ? 1.0 : 0.90)
            .opacity(appear ? 1.0 : 0.0)
            .animation(.spring(response: 0.7, dampingFraction: 0.85, blendDuration: 0.2), value: appear)
        }
        .onAppear { appear = true }
    }
}

#Preview {
    LaunchLogoView()
}
