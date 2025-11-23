import SwiftUI
import WebKit

// MARK: - Componente 3D para WebView con Three.js
struct Spline3DViewContainer: UIViewRepresentable {
    let modelURL: String
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = WKWebsiteDataStore.nonPersistent()
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.backgroundColor = UIColor.clear
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        
        let htmlString = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html, body { 
                    width: 100%; 
                    height: 100%; 
                    background: transparent;
                    overflow: hidden;
                }
                canvas { 
                    width: 100% !important; 
                    height: 100% !important; 
                    display: block;
                }
                .loader {
                    position: absolute;
                    top: 50%;
                    left: 50%;
                    transform: translate(-50%, -50%);
                    width: 40px;
                    height: 40px;
                    border: 3px solid rgba(255, 165, 0, 0.3);
                    border-top: 3px solid #FFA500;
                    border-radius: 50%;
                    animation: spin 1s linear infinite;
                }
                @keyframes spin {
                    0% { transform: translate(-50%, -50%) rotate(0deg); }
                    100% { transform: translate(-50%, -50%) rotate(360deg); }
                }
            </style>
        </head>
        <body>
            <div class="loader"></div>
            <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
            <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/GLTFLoader.js"></script>
            <script>
                // Configuración de escena optimizada
                const scene = new THREE.Scene();
                const camera = new THREE.PerspectiveCamera(
                    75, 
                    window.innerWidth / window.innerHeight, 
                    0.1, 
                    1000
                );
                const renderer = new THREE.WebGLRenderer({ 
                    antialias: true, 
                    alpha: true,
                    powerPreference: 'high-performance',
                    precision: 'mediump'
                });
                
                renderer.setSize(window.innerWidth, window.innerHeight);
                renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
                renderer.setClearColor(0x000000, 0);
                document.body.appendChild(renderer.domElement);
                
                // Iluminación optimizada
                const directionalLight = new THREE.DirectionalLight(0xffffff, 1.0);
                directionalLight.position.set(5, 5, 5);
                scene.add(directionalLight);
                
                const ambientLight = new THREE.AmbientLight(0xffffff, 0.8);
                scene.add(ambientLight);
                
                // Variables globales
                let model;
                let isLoaded = false;
                let autoRotate = true;
                let rotation = { x: 0, y: 0 };
                let targetRotation = { x: 0, y: 0 };
                
                // Cargar modelo glTF/GLB CON CACHÉ
                const loader = new THREE.GLTFLoader();
                
                loader.load(
                    '\(modelURL)',
                    (gltf) => {
                        model = gltf.scene;
                        scene.add(model);
                        
                        // Escalar automáticamente
                        const box = new THREE.Box3().setFromObject(model);
                        const size = box.getSize(new THREE.Vector3());
                        const maxDim = Math.max(size.x, size.y, size.z);
                        const scale = 2 / maxDim;
                        model.scale.multiplyScalar(scale);
                        
                        // Centrar modelo
                        const center = box.getCenter(new THREE.Vector3());
                        model.position.sub(center.multiplyScalar(scale));
                        
                        camera.position.z = 3;
                        isLoaded = true;
                        autoRotate = true;
                        
                        // Remover loader rápidamente
                        const loaderEl = document.querySelector('.loader');
                        if (loaderEl) {
                            loaderEl.style.opacity = '0';
                            loaderEl.style.transition = 'opacity 0.3s';
                            setTimeout(() => loaderEl.remove(), 300);
                        }
                        
                        animate();
                    },
                    (progress) => {
                        const percent = Math.round((progress.loaded / progress.total) * 100);
                        console.log('Cargando: ' + percent + '%');
                    },
                    (error) => {
                        console.error('Error cargando modelo:', error);
                        const loaderEl = document.querySelector('.loader');
                        if (loaderEl) {
                            loaderEl.textContent = '❌';
                            loaderEl.style.fontSize = '40px';
                        }
                    }
                );
                
                // Interacción táctil mejorada
                let touchStartX = 0;
                let touchStartY = 0;
                let isTouching = false;
                
                document.addEventListener('touchstart', (e) => {
                    touchStartX = e.touches[0].clientX;
                    touchStartY = e.touches[0].clientY;
                    isTouching = true;
                    autoRotate = false;
                });
                
                document.addEventListener('touchmove', (e) => {
                    if (!isLoaded || !isTouching) return;
                    e.preventDefault();
                    
                    const deltaX = e.touches[0].clientX - touchStartX;
                    const deltaY = e.touches[0].clientY - touchStartY;
                    
                    targetRotation.y += deltaX * 0.015;
                    targetRotation.x += deltaY * 0.015;
                    
                    touchStartX = e.touches[0].clientX;
                    touchStartY = e.touches[0].clientY;
                });
                
                document.addEventListener('touchend', () => {
                    isTouching = false;
                    autoRotate = true;
                });
                
                // Interacción con mouse
                let mouseDown = false;
                let mouseX = 0;
                let mouseY = 0;
                
                document.addEventListener('mousedown', (e) => {
                    mouseDown = true;
                    mouseX = e.clientX;
                    mouseY = e.clientY;
                    autoRotate = false;
                });
                
                document.addEventListener('mousemove', (e) => {
                    if (!isLoaded || !mouseDown) return;
                    
                    const deltaX = e.clientX - mouseX;
                    const deltaY = e.clientY - mouseY;
                    
                    targetRotation.y += deltaX * 0.01;
                    targetRotation.x += deltaY * 0.01;
                    
                    mouseX = e.clientX;
                    mouseY = e.clientY;
                });
                
                document.addEventListener('mouseup', () => {
                    mouseDown = false;
                    autoRotate = true;
                });
                
                // Animación optimizada
                let lastTime = Date.now();
                let frameCount = 0;
                const targetFPS = 60;
                
                function animate() {
                    requestAnimationFrame(animate);
                    
                    if (model) {
                        // Auto-rotación suave
                        if (autoRotate && isLoaded) {
                            targetRotation.y += 0.008;
                        }
                        
                        // Interpolación suave
                        rotation.y += (targetRotation.y - rotation.y) * 0.12;
                        rotation.x += (targetRotation.x - rotation.x) * 0.12;
                        
                        // Limitar rotación en X
                        rotation.x = Math.max(-Math.PI / 4, Math.min(Math.PI / 4, rotation.x));
                        
                        model.rotation.y = rotation.y;
                        model.rotation.x = rotation.x;
                    }
                    
                    renderer.render(scene, camera);
                }
                
                // Responsivo
                window.addEventListener('resize', () => {
                    camera.aspect = window.innerWidth / window.innerHeight;
                    camera.updateProjectionMatrix();
                    renderer.setSize(window.innerWidth, window.innerHeight);
                });
                
                animate();
            </script>
        </body>
        </html>
        """
        
        webView.loadHTMLString(htmlString, baseURL: nil)
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - Tarjeta de Producto con 3D (Solo modelos 3D, sin imágenes)
struct ProductImageCard3D: View {
    @EnvironmentObject var themeManager: ThemeManager
    let modelURL: String?
    let imageName: String
    
    var body: some View {
        ZStack {
            if let modelURL = modelURL {
                // Mostrar modelo 3D
                Spline3DViewContainer(modelURL: modelURL)
                    .frame(width: 280, height: 280)
                    .background(Color(UIColor { _ in
                        themeManager.isDarkMode ? UIColor(white: 0.12, alpha: 1) : UIColor(white: 0.97, alpha: 1)
                    }))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(themeManager.isDarkMode ? 0.3 : 0.08), radius: 10, x: 0, y: 4)
            } else {
                // Placeholder si no hay modelo 3D disponible
                ZStack {
                    Color(UIColor { _ in
                        themeManager.isDarkMode ? UIColor(white: 0.12, alpha: 1) : UIColor(white: 0.97, alpha: 1)
                    })
                    
                    VStack(spacing: 12) {
                        Image(systemName: "cube.transparent.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(.orange.opacity(0.4))
                        
                        Text("Modelo 3D")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.gray)
                        
                        Text(imageName)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(.gray.opacity(0.7))
                    }
                }
                .frame(width: 280, height: 280)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(themeManager.isDarkMode ? 0.3 : 0.08), radius: 10, x: 0, y: 4)
            }
        }
    }
}

// MARK: - ProductDetailView
struct ProductDetailView: View {
    @AppStorage("appFontSize") private var fontSize: Double = 16
    @EnvironmentObject var themeManager: ThemeManager
    
    let product: SeedProduct
    @EnvironmentObject var cartManager: CartManager
    @State private var isAddedToCart: Bool = false
    @State private var userComment: String = ""
    @State private var comments: [String] = []
    @State private var selectedColor: String = ""
    @State private var selectedStorage: String = ""
    @State private var selectedRAM: String = ""
    @State private var showFullscreen3D: Bool = false
    
    private var titleSize: Double { fontSize + 8 }
    private var headlineSize: Double { fontSize + 4 }
    private var subheadlineSize: Double { max(10, fontSize - 2) }
    private var bodySize: Double { fontSize }
    
    // MARK: - URLs de modelos 3D (Reemplaza con tus URLs de modelos .glb)
    private let spline3DModels: [String: [String]] = [
        "iPhone": [
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
        ],
        "iPad": [
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
        ],
        "Mac": [
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
        ],
        "Apple Watch": [
            "https://cdn.jsdelivr.net/npm/three-globe@2.26.8/example/data/earth-blue-marble.glb",
        ]
    ]
    
    private var allProductImages: [String] {
        var images = [product.imageName]
        images.append(contentsOf: product.additionalImages)
        return Array(images.prefix(5))
    }
    
    private var categoryOptions: (colors: [String], storage: [String], ram: [String]) {
        switch product.category {
        case "iPhone":
            return (
                colors: ["Negro Medianoche", "Plata", "Oro", "Rojo (PRODUCT)", "Azul Claro"],
                storage: ["128GB", "256GB", "512GB", "1TB"],
                ram: []
            )
        case "iPad":
            return (
                colors: ["Gris Espacial", "Plata"],
                storage: ["64GB", "256GB", "512GB"],
                ram: []
            )
        case "Mac":
            return (
                colors: ["Plata", "Gris Espacial", "Oro", "Mediodía", "Medianoche"],
                storage: ["256GB", "512GB", "1TB", "2TB"],
                ram: ["8GB", "16GB", "32GB", "64GB"]
            )
        case "Apple Watch":
            return (
                colors: ["Aluminio Plata", "Aluminio Medianoche", "Aluminio Oro", "Acero Inoxidable", "Titanio"],
                storage: [],
                ram: []
            )
        case "AirPods":
            return (
                colors: ["Blanco"],
                storage: [],
                ram: []
            )
        default:
            return (
                colors: ["Estándar"],
                storage: [],
                ram: []
            )
        }
    }
    
    private var finalPrice: Double {
        let basePrice = product.price
        var multiplier: Double = 1.0
        
        if !selectedStorage.isEmpty {
            switch selectedStorage {
            case "256GB": multiplier *= 1.0
            case "512GB": multiplier *= 1.15
            case "1TB": multiplier *= 1.35
            case "2TB": multiplier *= 1.65
            case "64GB": multiplier *= 0.8
            default: multiplier *= 1.0
            }
        }
        
        if !selectedRAM.isEmpty {
            switch selectedRAM {
            case "8GB": multiplier *= 1.0
            case "16GB": multiplier *= 1.1
            case "32GB": multiplier *= 1.25
            case "64GB": multiplier *= 1.5
            default: multiplier *= 1.0
            }
        }
        
        return basePrice * multiplier
    }
    
    private func getModel3DUrl(index: Int) -> String? {
        guard let models = spline3DModels[product.category], index < models.count else {
            return spline3DModels[product.category]?.first
        }
        return models[index]
    }

    var body: some View {
        ZStack {
            Color(UIColor { _ in
                themeManager.isDarkMode ? UIColor(white: 0.08, alpha: 1) : UIColor(white: 0.98, alpha: 1)
            })
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // MARK: - Hero Image Section CON 3D
                    ZStack(alignment: .topTrailing) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(allProductImages.indices, id: \.self) { index in
                                    let model3DURL = (product.category == "iPhone" || product.category == "iPad" || product.category == "Mac" || product.category == "Apple Watch")
                                        ? getModel3DUrl(index: index)
                                        : nil
                                    
                                    ProductImageCard3D(
                                        modelURL: model3DURL,
                                        imageName: allProductImages[index]
                                    )
                                    .environmentObject(themeManager)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .frame(height: 340)
                        
                        // Botón Fullscreen
                        Button(action: { showFullscreen3D = true }) {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .font(.system(size: 12, weight: .semibold))
                                Text("3D")
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.orange, .orange.opacity(0.7)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(16)
                            .padding(12)
                        }
                    }
                    .padding(.vertical, 24)
                    
                    // MARK: - Product Header
                    VStack(alignment: .leading, spacing: 14) {
                        Text(product.name)
                            .font(.system(size: titleSize + 3, weight: .bold))
                            .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                        
                        HStack(spacing: 8) {
                            HStack(spacing: 2) {
                                ForEach(0..<5, id: \.self) { _ in
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.orange)
                                }
                            }
                            Text("4.8 • 2.3K reviews")
                                .font(.system(size: bodySize - 1, weight: .medium))
                                .foregroundStyle(.gray)
                        }
                        
                        HStack(spacing: 12) {
                            Text("$\(String(format: "%.2f", finalPrice))")
                                .font(.system(size: titleSize + 4, weight: .bold))
                                .foregroundStyle(.orange)
                            
                            Text("$\(String(format: "%.2f", product.price))")
                                .font(.system(size: bodySize, weight: .medium))
                                .foregroundStyle(.gray)
                                .strikethrough()
                                .opacity(0.6)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                    .padding(.top, 8)
                    
                    // MARK: - Divider
                    Divider()
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    
                    // MARK: - Description Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(.orange)
                            
                            Text("Descripción")
                                .font(.system(size: headlineSize, weight: .bold))
                                .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                        }
                        
                        Text(product.productDescription)
                            .font(.system(size: bodySize, weight: .regular))
                            .foregroundStyle(themeManager.isDarkMode ? Color(white: 0.8) : .black.opacity(0.8))
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(14)
                            .background(Color(UIColor { _ in
                                themeManager.isDarkMode ? UIColor(white: 0.12, alpha: 1) : UIColor(white: 0.95, alpha: 1)
                            }))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                    
                    // MARK: - Color Selection
                    if !categoryOptions.colors.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 8) {
                                Image(systemName: "paintpalette.fill")
                                    .font(.system(size: 18))
                                    .foregroundStyle(.orange)
                                
                                Text("Color: \(selectedColor.isEmpty ? "Seleccionar" : selectedColor)")
                                    .font(.system(size: headlineSize, weight: .bold))
                                    .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                            }
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(categoryOptions.colors, id: \.self) { color in
                                        VStack(spacing: 8) {
                                            Circle()
                                                .fill(getColorForOption(color))
                                                .frame(width: 56, height: 56)
                                                .overlay(
                                                    Circle()
                                                        .stroke(selectedColor == color ? Color.orange : Color(UIColor { _ in
                                                            themeManager.isDarkMode ? UIColor(white: 0.25, alpha: 1) : UIColor(white: 0.9, alpha: 1)
                                                        }), lineWidth: selectedColor == color ? 3 : 2)
                                                )
                                            
                                            Text(color)
                                                .font(.system(size: subheadlineSize - 1, weight: .medium))
                                                .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                                                .lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                selectedColor = color
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    
                    // MARK: - Storage Selection
                    if !categoryOptions.storage.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 8) {
                                Image(systemName: "internaldrive.fill")
                                    .font(.system(size: 18))
                                    .foregroundStyle(.orange)
                                
                                Text("Capacidad: \(selectedStorage.isEmpty ? "Seleccionar" : selectedStorage)")
                                    .font(.system(size: headlineSize, weight: .bold))
                                    .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                            }
                            
                            HStack(spacing: 10) {
                                ForEach(categoryOptions.storage, id: \.self) { storage in
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedStorage = storage
                                        }
                                    }) {
                                        Text(storage)
                                            .font(.system(size: bodySize - 0.5, weight: .semibold))
                                            .foregroundStyle(selectedStorage == storage ? .white : (themeManager.isDarkMode ? Color(white: 0.9) : .black))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(selectedStorage == storage ?
                                                Color.black : Color(UIColor { _ in
                                                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : UIColor(white: 0.93, alpha: 1)
                                            }))
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    
                    // MARK: - RAM Selection
                    if !categoryOptions.ram.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 8) {
                                Image(systemName: "cpu.fill")
                                    .font(.system(size: 18))
                                    .foregroundStyle(.orange)
                                
                                Text("RAM: \(selectedRAM.isEmpty ? "Seleccionar" : selectedRAM)")
                                    .font(.system(size: headlineSize, weight: .bold))
                                    .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                            }
                            
                            HStack(spacing: 10) {
                                ForEach(categoryOptions.ram, id: \.self) { ram in
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedRAM = ram
                                        }
                                    }) {
                                        Text(ram)
                                            .font(.system(size: bodySize - 0.5, weight: .semibold))
                                            .foregroundStyle(selectedRAM == ram ? .white : (themeManager.isDarkMode ? Color(white: 0.9) : .black))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(selectedRAM == ram ?
                                                Color.black : Color(UIColor { _ in
                                                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : UIColor(white: 0.93, alpha: 1)
                                            }))
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    
                    // MARK: - Add to Cart Button
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            cartManager.add(
                                product: product,
                                selectedColor: selectedColor.isEmpty ? "Estándar" : selectedColor,
                                selectedStorage: selectedStorage.isEmpty ? "Estándar" : selectedStorage,
                                quantity: 1
                            )
                            isAddedToCart = true
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    isAddedToCart = false
                                }
                            }
                        }
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: isAddedToCart ? "checkmark.circle.fill" : "cart.badge.plus")
                                .font(.system(size: 20, weight: .semibold))
                            
                            Text(isAddedToCart ? "✓ Agregado al carrito" : "Agregar al carrito")
                                .font(.system(size: bodySize + 0.5, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(isAddedToCart ? Color.green : Color.black)
                        .cornerRadius(12)
                    }
                    .disabled(isAddedToCart)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                    
                    Divider()
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    
                    // MARK: - Comments Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .center, spacing: 8) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.system(size: 20))
                                .foregroundStyle(.orange)
                            
                            Text("Opiniones (\(comments.count))")
                                .font(.system(size: headlineSize, weight: .bold))
                                .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                        }
                        .padding(.horizontal, 16)
                        
                        HStack(spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "pencil")
                                    .foregroundStyle(.orange)
                                
                                TextField("Comparte tu opinión...", text: $userComment)
                                    .font(.system(size: bodySize - 0.5, weight: .regular))
                                    .foregroundColor(themeManager.isDarkMode ? .white : .black)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color(UIColor { _ in
                                themeManager.isDarkMode ? UIColor(white: 0.15, alpha: 1) : UIColor(white: 0.93, alpha: 1)
                            }))
                            .cornerRadius(10)
                            
                            Button(action: {
                                guard !userComment.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                                withAnimation(.spring(response: 0.3)) {
                                    comments.insert(userComment, at: 0)
                                    userComment = ""
                                }
                            }) {
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.black)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        if comments.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "bubble.left")
                                    .font(.system(size: 48))
                                    .foregroundStyle(.orange.opacity(0.2))
                                
                                Text("Sé el primero en comentar")
                                    .font(.system(size: bodySize + 0.5, weight: .semibold))
                                    .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                                
                                Text("Comparte tu experiencia")
                                    .font(.system(size: subheadlineSize, weight: .regular))
                                    .foregroundStyle(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(comments.indices, id: \.self) { index in
                                    CommentCard(
                                        comment: comments[index],
                                        fontSize: fontSize,
                                        index: index + 1
                                    )
                                    .environmentObject(themeManager)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            
            // MARK: - Fullscreen 3D Modal
            if showFullscreen3D {
                ZStack(alignment: .topTrailing) {
                    Color.black.opacity(0.95)
                        .ignoresSafeArea()
                    
                    if let firstModel = getModel3DUrl(index: 0) {
                        Spline3DViewContainer(modelURL: firstModel)
                            .ignoresSafeArea()
                    }
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showFullscreen3D = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(16)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                            .padding(16)
                    }
                }
                .transition(.opacity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text(product.category)
                        .font(.system(size: subheadlineSize, weight: .medium))
                        .foregroundStyle(.orange)
                    
                    Text(product.name)
                        .font(.system(size: bodySize - 1, weight: .semibold))
                        .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                        .lineLimit(1)
                }
            }
        }
    }
    
    private func getColorForOption(_ color: String) -> Color {
        switch color {
        case "Gris Espacial": return Color(red: 0.5, green: 0.5, blue: 0.5)
        case "Plata": return Color(red: 0.95, green: 0.95, blue: 0.97)
        case "Oro": return Color(red: 0.98, green: 0.87, blue: 0.66)
        case "Negro": return Color(red: 0.1, green: 0.1, blue: 0.1)
        case "Negro Medianoche": return Color(red: 0.05, green: 0.05, blue: 0.1)
        case "Púrpura": return Color(red: 0.7, green: 0.6, blue: 0.9)
        case "Rosa": return Color(red: 0.95, green: 0.75, blue: 0.85)
        case "Blanco": return Color(red: 0.98, green: 0.98, blue: 0.98)
        case "Rojo": return Color(red: 0.9, green: 0.2, blue: 0.2)
        case "Rojo (PRODUCT)": return Color(red: 0.9, green: 0.2, blue: 0.2)
        case "Azul Claro": return Color(red: 0.4, green: 0.7, blue: 0.95)
        case "Aluminio Plata": return Color(red: 0.95, green: 0.95, blue: 0.97)
        case "Aluminio Medianoche": return Color(red: 0.05, green: 0.05, blue: 0.1)
        case "Aluminio Oro": return Color(red: 0.98, green: 0.87, blue: 0.66)
        case "Acero Inoxidable": return Color(red: 0.75, green: 0.75, blue: 0.78)
        case "Titanio": return Color(red: 0.6, green: 0.6, blue: 0.65)
        case "Mediodía": return Color(red: 0.98, green: 0.9, blue: 0.6)
        case "Estándar": return Color.gray
        default: return Color.gray
        }
    }
}

// MARK: - Supporting Views
struct CommentCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let comment: String
    let fontSize: Double
    let index: Int
    
    private var bodySize: Double { fontSize }
    private var subheadlineSize: Double { max(10, fontSize - 2) }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [.orange, .orange.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 42, height: 42)
                .overlay(
                    Text("\(index)")
                        .font(.system(size: bodySize - 1.5, weight: .bold))
                        .foregroundStyle(.white)
                )
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text("Usuario \(index)")
                        .font(.system(size: bodySize - 0.5, weight: .semibold))
                        .foregroundStyle(themeManager.isDarkMode ? .white : .black)
                    
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.orange)
                        }
                    }
                    
                    Spacer()
                }
                
                Text(comment)
                    .font(.system(size: bodySize - 0.5, weight: .regular))
                    .foregroundStyle(themeManager.isDarkMode ? Color(white: 0.75) : .black.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("Hace 2 horas")
                    .font(.system(size: subheadlineSize - 1, weight: .regular))
                    .foregroundStyle(.gray)
            }
        }
        .padding(12)
        .background(Color(UIColor { _ in
            themeManager.isDarkMode ? UIColor(white: 0.12, alpha: 1) : UIColor(white: 0.96, alpha: 1)
        }))
        .cornerRadius(12)
    }
}
