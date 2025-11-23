import Foundation
import FirebaseFirestore

class FirebaseProductManager {
    static let shared = FirebaseProductManager()
    private let db = Firestore.firestore()
    
    // MARK: - Cargar productos a Firebase
    func uploadProductsToFirebase(completion: @escaping (Bool) -> Void) {
        let products = ProductData.products
        
        print("📤 Iniciando carga de \(products.count) productos a Firebase...")
        
        var uploadedCount = 0
        let group = DispatchGroup()
        
        for product in products {
            group.enter()
            
            let productData: [String: Any] = [
                "id": product.id.uuidString,
                "name": product.name,
                "price": product.price,
                "category": product.category,
                "imageName": product.imageName,
                "additionalImages": product.additionalImages,
                "productDescription": product.productDescription,
                "colorOptions": product.colorOptions.map { color in
                    [
                        "name": color.name,
                        "hexColor": color.hexColor
                    ]
                },
                "storageOptions": product.storageOptions.map { storage in
                    [
                        "capacity": storage.capacity,
                        "priceMultiplier": storage.priceMultiplier
                    ]
                },
                "createdAt": Timestamp(date: Date())
            ]
            
            self.db.collection("products").document(product.id.uuidString).setData(productData) { error in
                if let error = error {
                    print("❌ Error guardando \(product.name): \(error.localizedDescription)")
                } else {
                    print("✅ Guardado: \(product.name)")
                    uploadedCount += 1
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            print("📊 Carga completada: \(uploadedCount)/\(products.count) productos guardados")
            completion(uploadedCount == products.count)
        }
    }
    
    // MARK: - Cargar productos desde Firebase
    func fetchProductsFromFirebase(completion: @escaping ([SeedProduct]?) -> Void) {
        db.collection("products").getDocuments { snapshot, error in
            if let error = error {
                print("❌ Error obteniendo productos: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let documents = snapshot?.documents else {
                print("❌ No hay documentos")
                completion(nil)
                return
            }
            
            var products: [SeedProduct] = []
            
            for document in documents {
                let data = document.data()
                
                guard let name = data["name"] as? String,
                      let price = data["price"] as? Double,
                      let category = data["category"] as? String,
                      let imageName = data["imageName"] as? String,
                      let additionalImages = data["additionalImages"] as? [String],
                      let productDescription = data["productDescription"] as? String else {
                    continue
                }
                
                // Parsear colores
                var colorOptions: [ColorOption] = ColorOption.allColors
                if let colorsData = data["colorOptions"] as? [[String: Any]] {
                    colorOptions = colorsData.compactMap { colorDict in
                        guard let name = colorDict["name"] as? String,
                              let hexColor = colorDict["hexColor"] as? String else {
                            return nil
                        }
                        return ColorOption(name: name, hexColor: hexColor)
                    }
                }
                
                // Parsear capacidades
                var storageOptions: [StorageOption] = StorageOption.allStorages
                if let storagesData = data["storageOptions"] as? [[String: Any]] {
                    storageOptions = storagesData.compactMap { storageDict in
                        guard let capacity = storageDict["capacity"] as? String,
                              let priceMultiplier = storageDict["priceMultiplier"] as? Double else {
                            return nil
                        }
                        return StorageOption(capacity: capacity, priceMultiplier: priceMultiplier)
                    }
                }
                
                let product = SeedProduct(
                    name: name,
                    price: price,
                    category: category,
                    imageName: imageName,
                    additionalImages: additionalImages,
                    productDescription: productDescription,
                    colorOptions: colorOptions,
                    storageOptions: storageOptions
                )
                
                products.append(product)
            }
            
            print("✅ Obtenidos \(products.count) productos desde Firebase")
            completion(products)
        }
    }
    
    // MARK: - Verificar si hay productos en Firebase
    func checkIfProductsExist(completion: @escaping (Bool) -> Void) {
        db.collection("products").limit(to: 1).getDocuments { snapshot, error in
            if let error = error {
                print("❌ Error verificando productos: \(error.localizedDescription)")
                completion(false)
                return
            }
            
            let exists = !(snapshot?.documents.isEmpty ?? true)
            print("🔍 Productos en Firebase: \(exists ? "SÍ" : "NO")")
            completion(exists)
        }
    }
    
    // MARK: - Limpiar todos los productos
    func deleteAllProducts(completion: @escaping (Bool) -> Void) {
        db.collection("products").getDocuments { snapshot, error in
            if let error = error {
                print("❌ Error eliminando productos: \(error.localizedDescription)")
                completion(false)
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion(true)
                return
            }
            
            let batch = self.db.batch()
            
            for document in documents {
                batch.deleteDocument(document.reference)
            }
            
            batch.commit { error in
                if let error = error {
                    print("❌ Error en batch delete: \(error.localizedDescription)")
                    completion(false)
                } else {
                    print("✅ Todos los productos eliminados")
                    completion(true)
                }
            }
        }
    }
}
