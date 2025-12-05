//
//  Product.swift
//  ObjectiveC
//
//  Created by Vidhi Kanbar on 04/12/25.
//

import Network
import SQLite3
import Foundation
import SystemConfiguration
//
//struct Product: Identifiable, Codable {
//    var id: Int
//    var name: String
//    var description: String
//    var imageBase64: String   // for local image
//}
//
//class DatabaseManager {
//    static let shared = DatabaseManager()
//    
//    private let dbName = "products.sqlite"
//    private var db: OpaquePointer?
//    
//    private init() {
//        openDatabase()
//        createTableIfNeeded()
//    }
//    
//    // MARK: - Open DB
//    
//    private func openDatabase() {
//        let fileURL = try! FileManager.default
//            .url(for: .documentDirectory,
//                 in: .userDomainMask,
//                 appropriateFor: nil,
//                 create: true)
//            .appendingPathComponent(dbName)
//        
//        if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
//            print("❌ Error opening database")
//        } else {
//            print("✅ Database opened at: \(fileURL.path)")
//        }
//    }
//    
//    // MARK: - Create Table
//    
//    private func createTableIfNeeded() {
//        let createTableQuery = """
//        CREATE TABLE IF NOT EXISTS products (
//            id INTEGER PRIMARY KEY AUTOINCREMENT,
//            name TEXT NOT NULL,
//            description TEXT,
//            imageURL TEXT
//        );
//        """
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, createTableQuery, -1, &statement, nil) == SQLITE_OK {
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("✅ Products table created")
//            } else {
//                print("❌ Products table not created")
//            }
//        } else {
//            print("❌ CREATE TABLE statement could not be prepared")
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // MARK: - Insert
//    
//    func insert(product: Product) {
//        let insertQuery = "INSERT INTO products (name, description, imageURL) VALUES (?, ?, ?);"
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, insertQuery, -1, &statement, nil) == SQLITE_OK {
//            
//            sqlite3_bind_text(statement, 1, (product.name as NSString).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 2, (product.description as NSString).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 3, (product.imageBase64 as NSString).utf8String, -1, nil)
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("✅ Product inserted successfully")
//            } else {
//                print("❌ ERROR: Insert failed")
//            }
//        } else {
//            print("❌ ERROR: Insert query could not be prepared")
//        }
//        
//        sqlite3_finalize(statement)
//    }
//
//    
//    // MARK: - Update
//    
//    func update(product: Product) {
//        let id = product.id
//        
//        let updateQuery = "UPDATE products SET name = ?, description = ?, imageURL = ? WHERE id = ?;"
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, updateQuery, -1, &statement, nil) == SQLITE_OK {
//            sqlite3_bind_text(statement, 1, (product.name as NSString).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 2, (product.description as NSString).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 3, (product.imageBase64 as NSString).utf8String, -1, nil)
//            sqlite3_bind_int64(statement, 4, sqlite3_int64(id))
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("✅ Product updated")
//            } else {
//                print("❌ Could not update product")
//            }
//        } else {
//            print("❌ UPDATE statement could not be prepared")
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // MARK: - Delete
//    
//    func delete(productID: Int64) {
//        let deleteQuery = "DELETE FROM products WHERE id = ?;"
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, deleteQuery, -1, &statement, nil) == SQLITE_OK {
//            sqlite3_bind_int64(statement, 1, productID)
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("✅ Product deleted")
//            } else {
//                print("❌ Could not delete product")
//            }
//        } else {
//            print("❌ DELETE statement could not be prepared")
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // MARK: - Fetch All
//    
//    func fetchAll() -> [Product] {
//        let selectQuery = "SELECT id, name, description, imageURL FROM products;"
//        
//        var statement: OpaquePointer?
//        var products: [Product] = []
//        
//        if sqlite3_prepare_v2(db, selectQuery, -1, &statement, nil) == SQLITE_OK {
//            while sqlite3_step(statement) == SQLITE_ROW {
//                let id = sqlite3_column_int64(statement, 0)
//                
//                guard
//                    let nameCStr = sqlite3_column_text(statement, 1),
//                    let descCStr = sqlite3_column_text(statement, 2),
//                    let imageCStr = sqlite3_column_text(statement, 3)
//                else { continue }
//                
//                let name = String(cString: nameCStr)
//                let description = String(cString: descCStr)
//                let imageURL = String(cString: imageCStr)
//                
//                let product = Product(id: Int(id), name: name, description: description, imageBase64: imageURL)
//                products.append(product)
//            }
//        } else {
//            print("❌ SELECT statement could not be prepared")
//        }
//        
//        sqlite3_finalize(statement)
//        return products
//    }
//}
//
//
//
//
final class NetworkMonitor {
    static let shared = NetworkMonitor()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    
    private(set) var isConnected: Bool = true
    
    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isConnected = path.status == .satisfied
            print("🌐 Network status: \(path.status == .satisfied ? "Online" : "Offline")")
        }
        monitor.start(queue: queue)
    }
}
//
//
//
//import Foundation
//
//final class APIService {
//    private let baseURL = "https://dummyjson.com/products"
//    
//    // 🔹 Create
//    func createProduct(_ product: Product, completion: @escaping (Bool) -> Void) {
//        guard let url = URL(string: "\(baseURL)/add") else {
//            completion(false); return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        let body: [String: Any] = [
//            "title": product.name,
//            "description": product.description,
//            "thumbnail": product.imageBase64
//        ]
//        
//        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
//        
//        URLSession.shared.dataTask(with: request) { _, response, error in
//            if let error = error {
//                print("❌ Create product API error:", error)
//                completion(false)
//                return
//            }
//            print("✅ Create product API success")
//            completion(true)
//        }.resume()
//    }
//    
//    // 🔹 Update
//    func updateProduct(_ product: Product, completion: @escaping (Bool) -> Void) {
//        let id = product.id
//        guard let url = URL(string: "\(baseURL)/\(id)") else {
//            completion(false); return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "PUT"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        let body: [String: Any] = [
//            "title": product.name,
//            "description": product.description,
//            "thumbnail": product.imageBase64
//        ]
//        
//        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
//        
//        URLSession.shared.dataTask(with: request) { _, response, error in
//            if let error = error {
//                print("❌ Update product API error:", error)
//                completion(false)
//                return
//            }
//            print("✅ Update product API success")
//            completion(true)
//        }.resume()
//    }
//    
//    // 🔹 Delete
//    func deleteProduct(id: Int64, completion: @escaping (Bool) -> Void) {
//        guard let url = URL(string: "\(baseURL)/\(id)") else {
//            completion(false); return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "DELETE"
//        
//        URLSession.shared.dataTask(with: request) { _, response, error in
//            if let error = error {
//                print("❌ Delete product API error:", error)
//                completion(false)
//                return
//            }
//            print("✅ Delete product API success")
//            completion(true)
//        }.resume()
//    }
//}
// 
//
//final class ProductRepository {
//    static let shared = ProductRepository()
//    
//    private let db = DatabaseManager.shared
//    private let api = APIService()
//    
//    private init() {}
//    
//    // Listing ALWAYS from SQLite
//    func getProducts() -> [Product] {
//        return db.fetchAll()
//    }
//    
//    // Insert
//    func add(product: Product, completion: @escaping () -> Void) {
//        if NetworkMonitor.shared.isConnected {
//            api.createProduct(product) { _ in
//                self.db.insert(product: product)
//                DispatchQueue.main.async {
//                    completion()
//                }
//            }
//        } else {
//            db.insert(product: product)
//            DispatchQueue.main.async {
//                completion()
//            }
//        }
//    }
//    
//    // Update
//    func update(product: Product, completion: @escaping () -> Void) {
//        if NetworkMonitor.shared.isConnected {
//            api.updateProduct(product) { _ in
//                self.db.update(product: product)
//                DispatchQueue.main.async {
//                    completion()
//                }
//            }
//        } else {
//            db.update(product: product)
//            DispatchQueue.main.async {
//                completion()
//            }
//        }
//    }
//    
//    // Delete
//    func delete(productID: Int64, completion: @escaping () -> Void) {
//        if NetworkMonitor.shared.isConnected {
//            api.deleteProduct(id: productID) { _ in
//                self.db.delete(productID: productID)
//                DispatchQueue.main.async {
//                    completion()
//                }
//            }
//        } else {
//            db.delete(productID: productID)
//            DispatchQueue.main.async {
//                completion()
//            }
//        }
//    }
//}

//class NetworkManager {
//    static let shared = NetworkManager()
//    
//    private init() {
//        startMonitoring()
//    }
//    
//    // Check if device is online
//    func isConnected() -> Bool {
//        var zeroAddress = sockaddr_in()
//        zeroAddress.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
//        zeroAddress.sin_family = sa_family_t(AF_INET)
//        
//        guard let defaultRouteReachability = withUnsafePointer(to: &zeroAddress, {
//            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
//                SCNetworkReachabilityCreateWithAddress(nil, $0)
//            }
//        }) else {
//            return false
//        }
//        
//        var flags: SCNetworkReachabilityFlags = []
//        if !SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) {
//            return false
//        }
//        
//        let isReachable = flags.contains(.reachable)
//        let needsConnection = flags.contains(.connectionRequired)
//        
//        return (isReachable && !needsConnection)
//    }
//    
//    // Monitor network status changes
//    private func startMonitoring() {
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(networkStatusChanged),
//            name: NSNotification.Name("NetworkStatusChanged"),
//            object: nil
//        )
//    }
//    
//    @objc private func networkStatusChanged() {
//        if isConnected() {
//            print("🌐 Network: ONLINE - Syncing offline changes...")
//            NotificationCenter.default.post(name: NSNotification.Name("DeviceCameOnline"), object: nil)
//        } else {
//            print("📴 Network: OFFLINE - Working in offline mode")
//        }
//    }
//}

import Foundation
import SystemConfiguration

//@objc class NetworkManager: NSObject {
//    @objc static let shared = NetworkManager()
//    
//    private override init() {
//        super.init()
//        startMonitoring()
//    }
//    
//    @objc func isConnected() -> Bool {
//        var zeroAddress = sockaddr_in()
//        zeroAddress.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
//        zeroAddress.sin_family = sa_family_t(AF_INET)
//        
//        guard let defaultRouteReachability = withUnsafePointer(to: &zeroAddress, {
//            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
//                SCNetworkReachabilityCreateWithAddress(nil, $0)
//            }
//        }) else { return false }
//
//        var flags: SCNetworkReachabilityFlags = []
//        if !SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) {
//            return false
//        }
//
//        return flags.contains(.reachable) && !flags.contains(.connectionRequired)
//    }
//    
//    private func startMonitoring() {
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(networkStatusChanged),
//            name: NSNotification.Name("NetworkStatusChanged"),
//            object: nil
//        )
//    }
//    
//    @objc private func networkStatusChanged() {
//        if isConnected() {
//            NotificationCenter.default.post(name: NSNotification.Name("DeviceCameOnline"), object: nil)
//        }
//    }
//}


// MARK: - Product Model
struct Product: Codable {
    var id: String
    var name: String
    var description: String
    var imageBase64: String?
    var isSynced: Bool = true
    var isDeleted: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, name, description
        case imageBase64 = "image"
    }
}
enum NetworkStatus {
    case online
    case offline
}

// MARK: - Sync Status Model
enum SyncStatus {
    case synced
    case pending
    case syncing
    case failed(Error)
}

// MARK: - Database Manager
//class DatabaseManager {
//    static let shared = DatabaseManager()
//    private var db: OpaquePointer?
//    
//    private init() {
//        openDatabase()
//        createTable()
//    }
//    
//    private func openDatabase() {
//        let fileURL = try! FileManager.default
//            .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
//            .appendingPathComponent("ProductsDB.sqlite")
//        
//        if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
//            print("Error opening database")
//        } else {
//            print("Database opened at: \(fileURL.path)")
//        }
//    }
//    
//    private func createTable() {
//        let createTableSQL = """
//        CREATE TABLE IF NOT EXISTS Products (
//            id TEXT PRIMARY KEY,
//            name TEXT NOT NULL,
//            description TEXT,
//            imageBase64 TEXT,
//            isSynced INTEGER DEFAULT 1,
//            isDeleted INTEGER DEFAULT 0
//        );
//        """
//        
//        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
//            print("Error creating table")
//        } else {
//            print("Products table created successfully")
//        }
//    }
//    
//    // Insert Product
//    func insertProduct(_ product: Product) {
//        let insertSQL = """
//        INSERT OR REPLACE INTO Products (id, name, description, imageBase64, isSynced, isDeleted)
//        VALUES (?, ?, ?, ?, ?, ?);
//        """
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
//            sqlite3_bind_text(statement, 1, NSString(string: product.id).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 2, NSString(string: product.name).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 3, NSString(string: product.description).utf8String, -1, nil)
//            
//            if let imageBase64 = product.imageBase64 {
//                sqlite3_bind_text(statement, 4, NSString(string: imageBase64).utf8String, -1, nil)
//            } else {
//                sqlite3_bind_null(statement, 4)
//            }
//            
//            sqlite3_bind_int(statement, 5, product.isSynced ? 1 : 0)
//            sqlite3_bind_int(statement, 6, product.isDeleted ? 1 : 0)
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("Product inserted: \(product.name)")
//            } else {
//                print("Error inserting product")
//            }
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // Update Product
//    func updateProduct(_ product: Product) {
//        let updateSQL = """
//        UPDATE Products SET name = ?, description = ?, imageBase64 = ?, isSynced = ?
//        WHERE id = ?;
//        """
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, updateSQL, -1, &statement, nil) == SQLITE_OK {
//            sqlite3_bind_text(statement, 1, NSString(string: product.name).utf8String, -1, nil)
//            sqlite3_bind_text(statement, 2, NSString(string: product.description).utf8String, -1, nil)
//            
//            if let imageBase64 = product.imageBase64 {
//                sqlite3_bind_text(statement, 3, NSString(string: imageBase64).utf8String, -1, nil)
//            } else {
//                sqlite3_bind_null(statement, 3)
//            }
//            
//            sqlite3_bind_int(statement, 4, product.isSynced ? 1 : 0)
//            sqlite3_bind_text(statement, 5, NSString(string: product.id).utf8String, -1, nil)
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("Product updated: \(product.name)")
//            }
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // Delete Product (soft delete)
//    func deleteProduct(id: String) {
//        let deleteSQL = "UPDATE Products SET isDeleted = 1, isSynced = 0 WHERE id = ?;"
//        
//        var statement: OpaquePointer?
//        
//        if sqlite3_prepare_v2(db, deleteSQL, -1, &statement, nil) == SQLITE_OK {
//            sqlite3_bind_text(statement, 1, NSString(string: id).utf8String, -1, nil)
//            
//            if sqlite3_step(statement) == SQLITE_DONE {
//                print("Product deleted: \(id)")
//            }
//        }
//        
//        sqlite3_finalize(statement)
//    }
//    
//    // Fetch All Products (excluding deleted)
//    func fetchAllProducts() -> [Product] {
//        let querySQL = "SELECT * FROM Products WHERE isDeleted = 0;"
//        var statement: OpaquePointer?
//        var products: [Product] = []
//        
//        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
//            while sqlite3_step(statement) == SQLITE_ROW {
//                let id = String(cString: sqlite3_column_text(statement, 0))
//                let name = String(cString: sqlite3_column_text(statement, 1))
//                let description = String(cString: sqlite3_column_text(statement, 2))
//                let imageBase64 = sqlite3_column_text(statement, 3) != nil ?
//                    String(cString: sqlite3_column_text(statement, 3)) : nil
//                let isSynced = sqlite3_column_int(statement, 4) == 1
//                
//                let product = Product(id: id, name: name, description: description,
//                                    imageBase64: imageBase64, isSynced: isSynced)
//                products.append(product)
//            }
//        }
//        
//        sqlite3_finalize(statement)
//        return products
//    }
//    
//    // Fetch unsynced products
//    func fetchUnsyncedProducts() -> [Product] {
//        let querySQL = "SELECT * FROM Products WHERE isSynced = 0;"
//        var statement: OpaquePointer?
//        var products: [Product] = []
//        
//        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
//            while sqlite3_step(statement) == SQLITE_ROW {
//                let id = String(cString: sqlite3_column_text(statement, 0))
//                let name = String(cString: sqlite3_column_text(statement, 1))
//                let description = String(cString: sqlite3_column_text(statement, 2))
//                let imageBase64 = sqlite3_column_text(statement, 3) != nil ?
//                    String(cString: sqlite3_column_text(statement, 3)) : nil
//                let isDeleted = sqlite3_column_int(statement, 5) == 1
//                
//                let product = Product(id: id, name: name, description: description,
//                                    imageBase64: imageBase64, isSynced: false, isDeleted: isDeleted)
//                products.append(product)
//            }
//        }
//        
//        sqlite3_finalize(statement)
//        return products
//    }
//}
//
//// MARK: - Product API Manager
//class ProductAPIManager {
//    static let shared = ProductAPIManager()
//    
//    // 🔹 CHANGE THIS TO YOUR API ENDPOINT
//    private let baseURL = "https://dummyjson.com/products"
//    
//    private func getAuthToken() -> String? {
//        return AuthManager.shared().getCurrentToken()
//    }
//    
//    func fetchProducts(page: Int = 1, completion: @escaping ([Product]?, Error?) -> Void) {
//        
//        if !NetworkManager.shared.isConnected() {
//            print("📴 OFFLINE: Loading products from SQLite database")
//            let offlineProducts = DatabaseManager.shared.fetchAllProducts()
//            DispatchQueue.main.async {
//                completion(offlineProducts, nil)
//            }
//            return
//        }
//        
//        let limit = 10
//        let skip = (page - 1) * limit
//        
//        let urlString = "\(baseURL)?limit=\(limit)&skip=\(skip)"
//        
//        guard let url = URL(string: urlString) else {
//            completion(nil, NSError(domain: "Invalid URL", code: 0, userInfo: nil))
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "GET"
//        
//        if let token = getAuthToken() {
//            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        }
//        
//        print("📡 Fetching products from API: \(urlString)")
//        
//        URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                completion(nil, error)
//                return
//            }
//            
//            guard let data = data else {
//                completion(nil, NSError(domain: "No data", code: 0, userInfo: nil))
//                return
//            }
//            
//            do {
//                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
//                let productsArray = json?["products"] as? [[String: Any]] ?? []
//                
//                var products: [Product] = []
//                for productDict in productsArray {
//                    let id = "\(productDict["id"] ?? 0)"
//                    let name = productDict["title"] as? String ?? ""
//                    let description = productDict["description"] as? String ?? ""
//                    let imageURL = productDict["thumbnail"] as? String
//                    
//                    // Download and encode image
//                    var imageBase64: String?
//                    if let imageURL = imageURL, let url = URL(string: imageURL),
//                       let imageData = try? Data(contentsOf: url) {
//                        imageBase64 = imageData.base64EncodedString()
//                    }
//                    
//                    let product = Product(id: id, name: name, description: description,
//                                        imageBase64: imageBase64)
//                    products.append(product)
//                }
//                
//                // Save to SQLite
//                for product in products {
//                    DatabaseManager.shared.insertProduct(product)
//                }
//                
//                DispatchQueue.main.async {
//                    completion(products, nil)
//                }
//            } catch {
//                completion(nil, error)
//            }
//        }.resume()
//    }
//    
//    // Create Product API
//    func createProduct(_ product: Product, completion: @escaping (Bool, Error?) -> Void) {
//        
//        // 📴 OFFLINE: Save locally only
//        if !NetworkManager.shared.isConnected() {
//            print("📴 OFFLINE: Saving product locally (will sync later)")
//            var offlineProduct = product
//            offlineProduct.isSynced = false
//            DatabaseManager.shared.insertProduct(offlineProduct)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//            return
//        }
//        
//        // 🌐 ONLINE: Save to API
//        print("🌐 ONLINE: Creating product on server")
//        
//        guard let url = URL(string: "\(baseURL)/add") else {
//            completion(false, NSError(domain: "Invalid URL", code: 0, userInfo: nil))
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        // Use Objective-C AuthManager
//        if let token = getAuthToken() {
//            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        }
//        
//        let body: [String: Any] = [
//            "title": product.name,
//            "description": product.description
//        ]
//        
//        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
//        
//        URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                completion(false, error)
//                return
//            }
//            
//            // Update SQLite
//            var updatedProduct = product
//            updatedProduct.isSynced = true
//            DatabaseManager.shared.updateProduct(updatedProduct)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//        }.resume()
//    }
//    
//    // Update Product API
//    func updateProduct(_ product: Product, completion: @escaping (Bool, Error?) -> Void) {
//        
//        // 📴 OFFLINE: Update locally only
//        if !NetworkManager.shared.isConnected() {
//            print("📴 OFFLINE: Updating product locally (will sync later)")
//            var offlineProduct = product
//            offlineProduct.isSynced = false
//            DatabaseManager.shared.updateProduct(offlineProduct)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//            return
//        }
//        
//        // 🌐 ONLINE: Update on server
//        print("🌐 ONLINE: Updating product on server")
//        
//        guard let url = URL(string: "\(baseURL)/\(product.id)") else {
//            completion(false, NSError(domain: "Invalid URL", code: 0, userInfo: nil))
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "PUT"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        // Use Objective-C AuthManager
//        if let token = getAuthToken() {
//            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        }
//        
//        let body: [String: Any] = [
//            "title": product.name,
//            "description": product.description
//        ]
//        
//        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
//        
//        URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                completion(false, error)
//                return
//            }
//            
//            var updatedProduct = product
//            updatedProduct.isSynced = true
//            DatabaseManager.shared.updateProduct(updatedProduct)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//        }.resume()
//    }
//    
//    // Delete Product API
//    func deleteProduct(id: String, completion: @escaping (Bool, Error?) -> Void) {
//        
//        // 📴 OFFLINE: Delete locally only (soft delete)
//        if !NetworkManager.shared.isConnected() {
//            print("📴 OFFLINE: Deleting product locally (will sync later)")
//            DatabaseManager.shared.deleteProduct(id: id)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//            return
//        }
//        
//        // 🌐 ONLINE: Delete from server
//        print("🌐 ONLINE: Deleting product from server")
//        
//        guard let url = URL(string: "\(baseURL)/\(id)") else {
//            completion(false, NSError(domain: "Invalid URL", code: 0, userInfo: nil))
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "DELETE"
//        
//        // Use Objective-C AuthManager
//        if let token = getAuthToken() {
//            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        }
//        
//        URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                completion(false, error)
//                return
//            }
//            
//            DatabaseManager.shared.deleteProduct(id: id)
//            
//            DispatchQueue.main.async {
//                completion(true, nil)
//            }
//        }.resume()
//    }
//    
//    // Sync unsynced products
//    func syncUnsyncedProducts(completion: @escaping (Bool) -> Void) {
//        let unsyncedProducts = DatabaseManager.shared.fetchUnsyncedProducts()
//        
//        guard !unsyncedProducts.isEmpty else {
//            completion(true)
//            return
//        }
//        
//        let group = DispatchGroup()
//        
//        for product in unsyncedProducts {
//            group.enter()
//            
//            if product.isDeleted {
//                deleteProduct(id: product.id) { success, error in
//                    group.leave()
//                }
//            } else {
//                updateProduct(product) { success, error in
//                    group.leave()
//                }
//            }
//        }
//        
//        group.notify(queue: .main) {
//            print("All unsynced products synced")
//            completion(true)
//        }
//    }
//}


