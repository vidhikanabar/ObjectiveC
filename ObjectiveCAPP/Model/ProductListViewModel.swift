//
//  Untitled.swift
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 05/12/25.
//

import Foundation
import SystemConfiguration


// MARK: - Observable Class (for Data Binding)
class Observable<T> {
    typealias Listener = (T) -> Void
    
    var listener: Listener?
    
    var value: T {
        didSet {
            listener?(value)
        }
    }
    
    init(_ value: T) {
        self.value = value
    }
    
    func bind(listener: @escaping Listener) {
        self.listener = listener
        listener(value)
    }
}

class ProductListViewModel {
    
    // MARK: - Dependencies (Services)
    private var networkService: NetworkServiceProtocol
    private let databaseService: DatabaseServiceProtocol
    private let apiService: APIServiceProtocol
    
    // MARK: - Observable Properties (Bind these to your View)
    var products: Observable<[Product]> = Observable([])
    var isLoading: Observable<Bool> = Observable(false)
    var errorMessage: Observable<String?> = Observable(nil)
    var toastMessage: Observable<String?> = Observable(nil)
    var networkStatus: Observable<NetworkStatus> = Observable(.online)
    var unsyncedCount: Observable<Int> = Observable(0)
    
    // MARK: - Computed Properties
    var numberOfProducts: Int {
        return products.value.count
    }
    
    var hasUnsyncedProducts: Bool {
        return unsyncedCount.value > 0
    }
    
    // MARK: - Initialization
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         databaseService: DatabaseServiceProtocol = DatabaseService.shared,
         apiService: APIServiceProtocol = APIService.shared) {
        
        self.networkService = networkService
        self.databaseService = databaseService
        self.apiService = apiService
        
        setupNetworkMonitoring()
    }
    
    // MARK: - Network Monitoring
    private func setupNetworkMonitoring() {
        networkService.networkStatusChanged = { [weak self] in
            self?.handleNetworkStatusChange()
        }
    }
    
    private func handleNetworkStatusChange() {
        if networkService.isConnected() {
            networkStatus.value = .online
            toastMessage.value = "🌐 Back Online! Syncing..."
            syncAllChanges()
            fetchProducts()
        } else {
            networkStatus.value = .offline
            toastMessage.value = "📴 Offline Mode"
        }
    }
    
    // MARK: - Fetch Products
    func fetchProducts(page: Int = 1) {
        // Check network status first
        if !networkService.isConnected() {
            print("📴 OFFLINE MODE: Loading from SQLite")
            loadProductsFromDatabase()
            toastMessage.value = "📴 Offline Mode"
            return
        }
        
        // Online: Fetch from API
        print("🌐 ONLINE MODE: Fetching from API")
        isLoading.value = true
        
        apiService.fetchProducts(page: page) { [weak self] result in
            guard let self = self else { return }
            
            self.isLoading.value = false
            
            switch result {
            case .success(let fetchedProducts):
                print("✅ Fetched \(fetchedProducts.count) products from API")
                
                // Save to database
                for product in fetchedProducts {
                    self.databaseService.insertProduct(product)
                }
                
                self.loadProductsFromDatabase()
                
            case .failure(let error):
                print("❌ Error fetching products: \(error.localizedDescription)")
                self.errorMessage.value = error.localizedDescription
                self.loadProductsFromDatabase()
            }
        }
    }
    
    // MARK: - Load from Database
    func loadProductsFromDatabase() {
        let allProducts = databaseService.fetchAllProducts()
        products.value = allProducts
        
        // Calculate unsynced count
        let unsynced = allProducts.filter { !$0.isSynced }.count
        unsyncedCount.value = unsynced
        
        if unsynced > 0 {
            print("⚠️ Displaying \(allProducts.count) products (\(unsynced) unsynced)")
            if !networkService.isConnected() {
                toastMessage.value = "📴 \(unsynced) items pending sync"
            }
        } else {
            print("📦 Displaying \(allProducts.count) products (all synced)")
        }
    }
    
    // MARK: - Create Product
    func createProduct(name: String, description: String, image: UIImage?) {
        let imageBase64 = image?.jpegData(compressionQuality: 0.6)?.base64EncodedString()
        
        let newProduct = Product(
            id: UUID().uuidString,
            name: name,
            description: description,
            imageBase64: imageBase64,
            isSynced: false
        )
        
        // Always save locally first
        databaseService.insertProduct(newProduct)
        loadProductsFromDatabase()
        
        // Check if online to sync
        if networkService.isConnected() {
            print("🌐 ONLINE: Creating product on server...")
            
            apiService.createProduct(newProduct) { [weak self] result in
                guard let self = self else { return }
                
                switch result {
                case .success:
                    var syncedProduct = newProduct
                    syncedProduct.isSynced = true
                    self.databaseService.updateProduct(syncedProduct)
                    
                    DispatchQueue.main.async {
                        self.toastMessage.value = "✅ Product created!"
                        self.loadProductsFromDatabase()
                    }
                    
                case .failure(let error):
                    print("❌ Error creating product: \(error.localizedDescription)")
                    self.errorMessage.value = error.localizedDescription
                }
            }
        } else {
            print("📴 OFFLINE: Product saved locally (will sync when online)")
            toastMessage.value = "📴 Saved offline (will sync later)"
        }
    }
    
    // MARK: - Update Product
    func updateProduct(id: String, name: String, description: String, image: UIImage?) {
        guard let existingProduct = products.value.first(where: { $0.id == id }) else {
            return
        }
        
        let imageBase64 = image?.jpegData(compressionQuality: 0.6)?.base64EncodedString()
        
        var updatedProduct = existingProduct
        updatedProduct.name = name
        updatedProduct.description = description
        updatedProduct.imageBase64 = imageBase64
        updatedProduct.isSynced = false
        
        databaseService.updateProduct(updatedProduct)
        loadProductsFromDatabase()
        
        if networkService.isConnected() {
            apiService.updateProduct(updatedProduct) { [weak self] result in
                guard let self = self else { return }
                
                switch result {
                case .success:
                    var syncedProduct = updatedProduct
                    syncedProduct.isSynced = true
                    self.databaseService.updateProduct(syncedProduct)
                    
                    DispatchQueue.main.async {
                        self.toastMessage.value = "✅ Product updated!"
                        self.loadProductsFromDatabase()
                    }
                    
                case .failure(let error):
                    print("❌ Error updating product: \(error.localizedDescription)")
                    self.errorMessage.value = error.localizedDescription
                }
            }
        } else {
            toastMessage.value = "📴 Updated offline (will sync later)"
        }
    }
    
    // MARK: - Delete Product
    func deleteProduct(id: String) {
        databaseService.deleteProduct(id: id)
        loadProductsFromDatabase()
        
        if networkService.isConnected() {
            apiService.deleteProduct(id: id) { [weak self] result in
                guard let self = self else { return }
                
                switch result {
                case .success:
                    DispatchQueue.main.async {
                        self.toastMessage.value = "🗑️ Product deleted!"
                    }
                    
                case .failure(let error):
                    print("❌ Error deleting product: \(error.localizedDescription)")
                    self.errorMessage.value = error.localizedDescription
                }
            }
        } else {
            toastMessage.value = "📴 Deleted offline (will sync later)"
        }
    }
    
    // MARK: - Sync All Changes
    func syncAllChanges() {
        let unsyncedProducts = databaseService.fetchUnsyncedProducts()
        
        guard !unsyncedProducts.isEmpty else {
            toastMessage.value = "✅ All synced!"
            return
        }
        
        let group = DispatchGroup()
        var syncSuccess = true
        
        for product in unsyncedProducts {
            group.enter()
            
            if product.isDeleted {
                apiService.deleteProduct(id: product.id) { result in
                    if case .failure = result {
                        syncSuccess = false
                    }
                    group.leave()
                }
            } else {
                apiService.updateProduct(product) { [weak self] result in
                    if case .success = result {
                        var syncedProduct = product
                        syncedProduct.isSynced = true
                        self?.databaseService.updateProduct(syncedProduct)
                    } else {
                        syncSuccess = false
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            print("All unsynced products synced")
            
            if syncSuccess {
                self?.toastMessage.value = "✅ Synced successfully!"
            } else {
                self?.toastMessage.value = "⚠️ Some items failed to sync"
            }
            
            self?.loadProductsFromDatabase()
        }
    }
    
    // MARK: - Get Product at Index
    func product(at index: Int) -> Product? {
        guard index >= 0 && index < products.value.count else {
            return nil
        }
        return products.value[index]
    }
}
