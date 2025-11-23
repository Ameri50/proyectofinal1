import SwiftUI

// MARK: - Helper para imágenes seguras desde Assets
struct SafeImage: View {
    let imageName: String
    let systemName: String?
    let size: CGFloat
    let backgroundColor: Color
    
    init(imageName: String, systemName: String? = nil, size: CGFloat = 75, backgroundColor: Color) {
        self.imageName = imageName
        self.systemName = systemName
        self.size = size
        self.backgroundColor = backgroundColor
    }
    
    var body: some View {
        ZStack {
            backgroundColor
            
            // Verificar si imageName no está vacío Y existe en Assets
            if !imageName.isEmpty {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .onAppear {
                        // Validar que la imagen existe en Assets
                        if UIImage(named: imageName) == nil {
                            print("⚠️ Imagen no encontrada en Assets: \(imageName)")
                        }
                    }
            } else if let systemName = systemName {
                // Usar systemName como fallback
                Image(systemName: systemName)
                    .font(.system(size: size * 0.6))
                    .foregroundStyle(.orange.opacity(0.5))
            } else {
                // Placeholder por defecto
                Image(systemName: "cube.transparent.fill")
                    .font(.system(size: size * 0.6))
                    .foregroundStyle(.orange.opacity(0.5))
            }
        }
        .frame(width: size, height: size)
        .cornerRadius(10)
    }
}
