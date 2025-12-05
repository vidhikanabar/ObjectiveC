//
//  Untitled.swift
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 05/12/25.
//

import Network
import SQLite3
import Foundation
import SystemConfiguration

class NetworkService: NSObject, NetworkServiceProtocol {
    static let shared = NetworkService()
    
    var networkStatusChanged: (() -> Void)?
    
    private override init() {
        super.init()
        startMonitoring()
    }
    
    @objc func isConnected() -> Bool {
        var zeroAddress = sockaddr_in()
        zeroAddress.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        zeroAddress.sin_family = sa_family_t(AF_INET)
        
        guard let defaultRouteReachability = withUnsafePointer(to: &zeroAddress, {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                SCNetworkReachabilityCreateWithAddress(nil, $0)
            }
        }) else { return false }

        var flags: SCNetworkReachabilityFlags = []
        if !SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) {
            return false
        }

        return flags.contains(.reachable) && !flags.contains(.connectionRequired)
    }
    
    func startMonitoring() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(networkStatusChangedNotification(_:)),
            name: NSNotification.Name("NetworkStatusChanged"),
            object: nil
        )
    }
    
    @objc private func networkStatusChangedNotification(_ notification: Notification) {
        if isConnected() {
            networkStatusChanged?()
            NotificationCenter.default.post(name: NSNotification.Name("DeviceCameOnline"), object: nil)
        }
    }
}

protocol NetworkServiceProtocol {
    func isConnected() -> Bool
    func startMonitoring()
    var networkStatusChanged: (() -> Void)? { get set }
}

// MARK: - Database Service Protocol
protocol DatabaseServiceProtocol {
    func insertProduct(_ product: Product)
    func updateProduct(_ product: Product)
    func deleteProduct(id: String)
    func fetchAllProducts() -> [Product]
    func fetchUnsyncedProducts() -> [Product]
}

// MARK: - API Service Protocol
protocol APIServiceProtocol {
    func fetchProducts(page: Int, completion: @escaping (Result<[Product], Error>) -> Void)
    func createProduct(_ product: Product, completion: @escaping (Result<Bool, Error>) -> Void)
    func updateProduct(_ product: Product, completion: @escaping (Result<Bool, Error>) -> Void)
    func deleteProduct(id: String, completion: @escaping (Result<Bool, Error>) -> Void)
}


class APIService: APIServiceProtocol {
    static let shared = APIService()
    
    private let baseURL = "https://dummyjson.com/products"
    
    private init() {}
    
    private func getAuthToken() -> String? {
        return AuthManager.shared().getCurrentToken()
    }
    
    func fetchProducts(page: Int = 1, completion: @escaping (Result<[Product], Error>) -> Void) {
        let limit = 10
        let skip = (page - 1) * limit
        let urlString = "\(baseURL)?limit=\(limit)&skip=\(skip)"
        
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        if let token = getAuthToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        print("📡 Fetching products from API: \(urlString)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0, userInfo: nil)))
                return
            }
            
            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                let productsArray = json?["products"] as? [[String: Any]] ?? []
                
                var products: [Product] = []
                for productDict in productsArray {
                    let id = "\(productDict["id"] ?? 0)"
                    let name = productDict["title"] as? String ?? ""
                    let description = productDict["description"] as? String ?? ""
                    let imageURL = productDict["thumbnail"] as? String
                    
                    var imageBase64: String?
                    if let imageURL = imageURL, let url = URL(string: imageURL),
                       let imageData = try? Data(contentsOf: url) {
                        imageBase64 = imageData.base64EncodedString()
                    }
                    
                    let product = Product(id: id, name: name, description: description,
                                        imageBase64: imageBase64)
                    products.append(product)
                }
                
                completion(.success(products))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    func createProduct(_ product: Product, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/add") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = getAuthToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let body: [String: Any] = [
            "title": product.name,
            "description": product.description
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(true))
        }.resume()
    }
    
    func updateProduct(_ product: Product, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(product.id)") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = getAuthToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let body: [String: Any] = [
            "title": product.name,
            "description": product.description
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(true))
        }.resume()
    }
    
    func deleteProduct(id: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(id)") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        if let token = getAuthToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(true))
        }.resume()
    }
}


// MARK: - Database Service Implementation
class DatabaseService: DatabaseServiceProtocol {
    
    // MARK: - Singleton
    static let shared = DatabaseService()
    
    // MARK: - Properties
    private var db: OpaquePointer?
    
    // MARK: - Initialization
    private init() {
        openDatabase()
        createTable()
    }
    
    // MARK: - Database Setup
    private func openDatabase() {
        let fileURL = try! FileManager.default
            .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            .appendingPathComponent("ProductsDB.sqlite")
        
        if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
            print("❌ Error opening database")
        } else {
            print("✅ Database opened at: \(fileURL.path)")
        }
    }
    
    private func createTable() {
        let createTableSQL = """
        CREATE TABLE IF NOT EXISTS Products (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            imageBase64 TEXT,
            isSynced INTEGER DEFAULT 1,
            isDeleted INTEGER DEFAULT 0
        );
        """
        
        if sqlite3_exec(db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            print("❌ Error creating table")
        } else {
            print("✅ Products table created successfully")
        }
    }
    
    // MARK: - Insert Product
    func insertProduct(_ product: Product) {
        let insertSQL = """
        INSERT OR REPLACE INTO Products (id, name, description, imageBase64, isSynced, isDeleted)
        VALUES (?, ?, ?, ?, ?, ?);
        """
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK {
            // Bind values to SQL statement
            sqlite3_bind_text(statement, 1, NSString(string: product.id).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, NSString(string: product.name).utf8String, -1, nil)
            sqlite3_bind_text(statement, 3, NSString(string: product.description).utf8String, -1, nil)
            
            // Handle optional image
            if let imageBase64 = product.imageBase64 {
                sqlite3_bind_text(statement, 4, NSString(string: imageBase64).utf8String, -1, nil)
            } else {
                sqlite3_bind_null(statement, 4)
            }
            
            // Bind boolean values as integers
            sqlite3_bind_int(statement, 5, product.isSynced ? 1 : 0)
            sqlite3_bind_int(statement, 6, product.isDeleted ? 1 : 0)
            
            // Execute the statement
            if sqlite3_step(statement) == SQLITE_DONE {
                print("✅ Product inserted: \(product.name)")
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
                print("❌ Error inserting product: \(errorMessage)")
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error preparing insert statement: \(errorMessage)")
        }
        
        // Clean up
        sqlite3_finalize(statement)
    }
    
    // MARK: - Update Product
    func updateProduct(_ product: Product) {
        let updateSQL = """
        UPDATE Products SET name = ?, description = ?, imageBase64 = ?, isSynced = ?
        WHERE id = ?;
        """
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, updateSQL, -1, &statement, nil) == SQLITE_OK {
            // Bind values
            sqlite3_bind_text(statement, 1, NSString(string: product.name).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, NSString(string: product.description).utf8String, -1, nil)
            
            // Handle optional image
            if let imageBase64 = product.imageBase64 {
                sqlite3_bind_text(statement, 3, NSString(string: imageBase64).utf8String, -1, nil)
            } else {
                sqlite3_bind_null(statement, 3)
            }
            
            sqlite3_bind_int(statement, 4, product.isSynced ? 1 : 0)
            sqlite3_bind_text(statement, 5, NSString(string: product.id).utf8String, -1, nil)
            
            // Execute the statement
            if sqlite3_step(statement) == SQLITE_DONE {
                print("✅ Product updated: \(product.name)")
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
                print("❌ Error updating product: \(errorMessage)")
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error preparing update statement: \(errorMessage)")
        }
        
        // Clean up
        sqlite3_finalize(statement)
    }
    
    // MARK: - Delete Product (Soft Delete)
    func deleteProduct(id: String) {
        let deleteSQL = "UPDATE Products SET isDeleted = 1, isSynced = 0 WHERE id = ?;"
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, deleteSQL, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, NSString(string: id).utf8String, -1, nil)
            
            if sqlite3_step(statement) == SQLITE_DONE {
                print("✅ Product deleted (soft): \(id)")
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
                print("❌ Error deleting product: \(errorMessage)")
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error preparing delete statement: \(errorMessage)")
        }
        
        // Clean up
        sqlite3_finalize(statement)
    }
    
    // MARK: - Fetch All Products (Excluding Deleted)
    func fetchAllProducts() -> [Product] {
        let querySQL = "SELECT * FROM Products WHERE isDeleted = 0;"
        var statement: OpaquePointer?
        var products: [Product] = []
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            // Loop through all rows
            while sqlite3_step(statement) == SQLITE_ROW {
                // Extract data from each column
                let id = String(cString: sqlite3_column_text(statement, 0))
                let name = String(cString: sqlite3_column_text(statement, 1))
                let description = String(cString: sqlite3_column_text(statement, 2))
                
                // Handle optional image
                let imageBase64 = sqlite3_column_text(statement, 3) != nil ?
                    String(cString: sqlite3_column_text(statement, 3)) : nil
                
                // Convert integers to booleans
                let isSynced = sqlite3_column_int(statement, 4) == 1
                
                // Create Product object
                let product = Product(
                    id: id,
                    name: name,
                    description: description,
                    imageBase64: imageBase64,
                    isSynced: isSynced,
                    isDeleted: false
                )
                
                products.append(product)
            }
            
            print("📦 Fetched \(products.count) products from database")
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error fetching products: \(errorMessage)")
        }
        
        // Clean up
        sqlite3_finalize(statement)
        return products
    }
    
    // MARK: - Fetch Unsynced Products
    func fetchUnsyncedProducts() -> [Product] {
        let querySQL = "SELECT * FROM Products WHERE isSynced = 0;"
        var statement: OpaquePointer?
        var products: [Product] = []
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            // Loop through all rows
            while sqlite3_step(statement) == SQLITE_ROW {
                // Extract data from each column
                let id = String(cString: sqlite3_column_text(statement, 0))
                let name = String(cString: sqlite3_column_text(statement, 1))
                let description = String(cString: sqlite3_column_text(statement, 2))
                
                // Handle optional image
                let imageBase64 = sqlite3_column_text(statement, 3) != nil ?
                    String(cString: sqlite3_column_text(statement, 3)) : nil
                
                // Check if deleted
                let isDeleted = sqlite3_column_int(statement, 5) == 1
                
                // Create Product object
                let product = Product(
                    id: id,
                    name: name,
                    description: description,
                    imageBase64: imageBase64,
                    isSynced: false,
                    isDeleted: isDeleted
                )
                
                products.append(product)
            }
            
            print("🔄 Fetched \(products.count) unsynced products")
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error fetching unsynced products: \(errorMessage)")
        }
        
        // Clean up
        sqlite3_finalize(statement)
        return products
    }
    
    // MARK: - Helper: Hard Delete (Permanently Remove from Database)
    func hardDeleteProduct(id: String) {
        let deleteSQL = "DELETE FROM Products WHERE id = ?;"
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, deleteSQL, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, NSString(string: id).utf8String, -1, nil)
            
            if sqlite3_step(statement) == SQLITE_DONE {
                print("🗑️ Product permanently deleted: \(id)")
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
                print("❌ Error hard deleting product: \(errorMessage)")
            }
        }
        
        sqlite3_finalize(statement)
    }
    
    // MARK: - Helper: Clear All Products
    func clearAllProducts() {
        let deleteSQL = "DELETE FROM Products;"
        
        if sqlite3_exec(db, deleteSQL, nil, nil, nil) == SQLITE_OK {
            print("🧹 All products cleared from database")
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
            print("❌ Error clearing products: \(errorMessage)")
        }
    }
    
    // MARK: - Helper: Get Product Count
    func getProductCount() -> Int {
        let querySQL = "SELECT COUNT(*) FROM Products WHERE isDeleted = 0;"
        var statement: OpaquePointer?
        var count = 0
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_ROW {
                count = Int(sqlite3_column_int(statement, 0))
            }
        }
        
        sqlite3_finalize(statement)
        return count
    }
    
    // MARK: - Helper: Get Unsynced Count
    func getUnsyncedCount() -> Int {
        let querySQL = "SELECT COUNT(*) FROM Products WHERE isSynced = 0;"
        var statement: OpaquePointer?
        var count = 0
        
        if sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_ROW {
                count = Int(sqlite3_column_int(statement, 0))
            }
        }
        
        sqlite3_finalize(statement)
        return count
    }
    
    // MARK: - Cleanup
    deinit {
        if db != nil {
            sqlite3_close(db)
            print("🔒 Database connection closed")
        }
    }
}
