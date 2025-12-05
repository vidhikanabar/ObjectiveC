//
//  ViewController.swift
//  ObjectiveC
//
//  Created by Vidhi Kanbar on 04/12/25.
//

import UIKit


// class ViewController: UIViewController {
//    
//    private let tableView = UITableView()
//    private var products: [Product] = []
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "Products"
//        view.backgroundColor = .systemBackground
//        
//        setupTableView()
//        setupNavigationBar()
//        
//        reloadData()
//    }
//    
//    private func setupTableView() {
//        tableView.frame = view.bounds
//        tableView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        view.addSubview(tableView)
//    }
//    
//    private func setupNavigationBar() {
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .add,
//            target: self,
//            action: #selector(addTapped)
//        )
//    }
//    
//    private func reloadData() {
//        products = ProductRepository.shared.getProducts()
//        tableView.reloadData()
//    }
//    
//    @objc private func addTapped() {
//        let vc = ProductFormViewController()
//        vc.mode = .create
//        vc.onSave = { [weak self] in
//            self?.reloadData()
//        }
//        navigationController?.pushViewController(vc, animated: true)
//    }
//}
//
//// MARK: - UITableViewDataSource
//
//extension ViewController: UITableViewDataSource {
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return products.count
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        
//        let product = products[indexPath.row]
//        
//        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//        var config = cell.defaultContentConfiguration()
//        config.text = product.name
//        config.secondaryText = product.description
//        if let data = Data(base64Encoded: product.imageBase64),
//           let image = UIImage(data: data) {
//            config.image = image
//        }
//        cell.contentConfiguration = config
//        return cell
//    }
//}
//
//// MARK: - UITableViewDelegate
//
//extension ViewController: UITableViewDelegate {
//    // Edit (tap)
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let product = products[indexPath.row]
//        
//        let vc = ProductFormViewController()
//        vc.mode = .edit(product)
//        vc.onSave = { [weak self] in
//            self?.reloadData()
//        }
//        navigationController?.pushViewController(vc, animated: true)
//    }
//    
//    // Swipe to delete
//    func tableView(_ tableView: UITableView,
//                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
//        -> UISwipeActionsConfiguration? {
//
//        let deleteAction = UIContextualAction(style: .destructive,
//                                              title: "Delete") { [weak self] _, _, done in
//            guard let self = self else { return }
//            
//            let product = self.products[indexPath.row]
//            let id = product.id   // id is not optional
//            
//            ProductRepository.shared.delete(productID: Int64(id)) {
//                self.reloadData()
//            }
//            done(true)
//        }
//        
//        return UISwipeActionsConfiguration(actions: [deleteAction])
//    }
//
//}
//
//
//
//
//
//final class ProductFormViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
//    
//    enum Mode {
//        case create
//        case edit(Product)
//    }
//    
//    var mode: Mode = .create
//    var onSave: (() -> Void)?
//    
//    private let nameTextField = UITextField()
//    private let descriptionTextField = UITextField()
//    private let productImageView = UIImageView()
//    private let selectImageButton = UIButton(type: .system)
//    private let saveButton = UIButton(type: .system)
//    
//    private var selectedBase64Image: String = ""
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .systemBackground
//        setupUI()
//        applyMode()
//    }
//    
//    private func setupUI() {
//        title = "Product"
//        
//        nameTextField.borderStyle = .roundedRect
//        nameTextField.placeholder = "Product Name"
//        
//        descriptionTextField.borderStyle = .roundedRect
//        descriptionTextField.placeholder = "Description"
//        
//        productImageView.contentMode = .scaleAspectFill
//        productImageView.clipsToBounds = true
//        productImageView.backgroundColor = .secondarySystemFill
//        productImageView.layer.cornerRadius = 8
//        productImageView.heightAnchor.constraint(equalToConstant: 180).isActive = true
//        
//        selectImageButton.setTitle("Select Image", for: .normal)
//        selectImageButton.addTarget(self, action: #selector(selectImageTapped), for: .touchUpInside)
//        
//        saveButton.setTitle("Save", for: .normal)
//        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
//        
//        let stack = UIStackView(arrangedSubviews: [
//            nameTextField,
//            descriptionTextField,
//            productImageView,
//            selectImageButton,
//            saveButton
//        ])
//        
//        stack.axis = .vertical
//        stack.spacing = 16
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(stack)
//        
//        NSLayoutConstraint.activate([
//            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
//            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
//            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
//            nameTextField.heightAnchor.constraint(equalToConstant: 44),
//            descriptionTextField.heightAnchor.constraint(equalToConstant: 44),
//            saveButton.heightAnchor.constraint(equalToConstant: 44)
//        ])
//    }
//    
//    private func applyMode() {
//        switch mode {
//        case .create:
//            return
//        case .edit(let product):
//            nameTextField.text = product.name
//            descriptionTextField.text = product.description
//            
//            // Convert Base64 -> UIImage for edit
//            if let data = Data(base64Encoded: product.imageBase64),
//               let image = UIImage(data: data) {
//                productImageView.image = image
//                selectedBase64Image = product.imageBase64
//            }
//        }
//    }
//    
//    @objc private func selectImageTapped() {
//        let picker = UIImagePickerController()
//        picker.delegate = self
//        picker.allowsEditing = true
//        picker.sourceType = .photoLibrary
//        present(picker, animated: true)
//    }
//    
//    // Image Picker Result
//    func imagePickerController(_ picker: UIImagePickerController,
//                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
//        
//        let image = (info[.editedImage] ?? info[.originalImage]) as! UIImage
//        productImageView.image = image
//        dismiss(animated: true)
//        
//        // Convert to base64
//        if let data = image.jpegData(compressionQuality: 0.7) {
//            selectedBase64Image = data.base64EncodedString()
//        }
//    }
//    
//    @objc private func saveTapped() {
//        guard let name = nameTextField.text, !name.isEmpty else { return }
//        guard !selectedBase64Image.isEmpty else { return }
//        
//        let description = descriptionTextField.text ?? ""
//        
//        switch mode {
//        case .create:
//            let newProduct = Product(id: 0,
//                                     name: name,
//                                     description: description,
//                                     imageBase64: selectedBase64Image)
//
//            ProductRepository.shared.add(product: newProduct) { [weak self] in
//                self?.onSave?()
//                self?.navigationController?.popViewController(animated: true)
//            }
//            
//        case .edit(let oldProduct):
//            let updated = Product(id: oldProduct.id,
//                                  name: name,
//                                  description: description,
//                                  imageBase64: selectedBase64Image)
//            ProductRepository.shared.update(product: updated) { [weak self] in
//                self?.onSave?()
//                self?.navigationController?.popViewController(animated: true)
//            }
//        }
//    }
//}

//class ViewController: UIViewController {
//    
//    @IBOutlet weak var addbtn: UIButton!
//    
//    @IBOutlet weak var collectionView: UICollectionView!
//    var viewModel =  ProductListViewModel()
//    
//    private let loadingIndicator: UIActivityIndicatorView = {
//        let indicator = UIActivityIndicatorView(style: .large)
//        indicator.color = UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0)
//        indicator.translatesAutoresizingMaskIntoConstraints = false
//        indicator.hidesWhenStopped = true
//        return indicator
//    }()
//    
//    private var products: [Product] = []
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        setupUI()
//        
//        // 🔔 Listen for network status changes
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(deviceCameOnline),
//            name: NSNotification.Name("DeviceCameOnline"),
//            object: nil
//        )
//        
//        viewModel.fetchProducts()
//    }
//    
//    @IBAction func btnAddAction(_ sender: Any) {
//        let addVC = AddProductViewController()
//           addVC.delegate = self
//           navigationController?.pushViewController(addVC, animated: true)
//    }
//    
//    // 🌐 AUTO-SYNC when device comes online
//    @objc private func deviceCameOnline() {
//        print("✅ Device came online! Auto-syncing...")
//        
//        DispatchQueue.main.async {
//            self.showToast(message: "🌐 Back Online! Syncing...")
//            
//            // Auto-sync all offline changes
//            self.syncAllChanges()
//            
//            // Refresh products from API
//            self.fetchProductsFromAPI()
//        }
//    }
//    
//    private func setupUI() {
//        view.backgroundColor = .white
//        
//    
//        view.addSubview(loadingIndicator)
//        
//        // Setup CollectionView
//        collectionView.delegate = self
//        collectionView.dataSource = self
//        collectionView.register(UINib(nibName: "ProductCell", bundle: nil),
//                                forCellWithReuseIdentifier: "ProductCell")
//
//                
//        // Layout constraints
//        NSLayoutConstraint.activate([
//            // Loading Indicator
//            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
//        ])
//    }
//    
//
//    
//    
//    
//    func displayProducts() {
//        // Show products from SQLite (works offline)
//        products = DatabaseManager.shared.fetchAllProducts()
//        
//        // Check how many are unsynced
//        let unsyncedCount = products.filter { !$0.isSynced }.count
//        
//        if unsyncedCount > 0 {
//            print("⚠️ Displaying \(products.count) products (\(unsyncedCount) unsynced)")
//        } else {
//            print("📦 Displaying \(products.count) products (all synced)")
//        }
//        
//        DispatchQueue.main.async {
//            self.collectionView.reloadData()
//            
//            // Show offline indicator if there are unsynced items
//            if unsyncedCount > 0 && !NetworkManager.shared.isConnected() {
//                self.showToast(message: "📴 \(unsyncedCount) items pending sync")
//            }
//        }
//    }
//    
//  
//
//    
//    @objc func addProductTapped() {
//        let addVC = AddProductViewController()
//           addVC.delegate = self
//           navigationController?.pushViewController(addVC, animated: true)
//    }
//    
//
//    
//    func showToast(message: String) {
//        let toastLabel = UILabel()
//        toastLabel.text = message
//        toastLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
//        toastLabel.textColor = .white
//        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
//        toastLabel.textAlignment = .center
//        toastLabel.layer.cornerRadius = 20
//        toastLabel.clipsToBounds = true
//        toastLabel.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(toastLabel)
//        
//        NSLayoutConstraint.activate([
//            toastLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            toastLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
//            toastLabel.widthAnchor.constraint(equalToConstant: 200),
//            toastLabel.heightAnchor.constraint(equalToConstant: 40)
//        ])
//        
//        UIView.animate(withDuration: 0.3, delay: 2.0, options: .curveEaseOut) {
//            toastLabel.alpha = 0
//        } completion: { _ in
//            toastLabel.removeFromSuperview()
//        }
//    }
//    
//    deinit {
//        AuthManager.shared().stopTokenRefreshTimer()
//    }
//}
//
//// MARK: - API Calling
//extension ViewController {
//    //Create Product
//    func createNewProduct(name: String, description: String) {
//        let newProduct = Product(
//            id: UUID().uuidString,
//            name: name,
//            description: description,
//            imageBase64: nil,
//            isSynced: false
//        )
//        
//        // Always save locally first
//        DatabaseManager.shared.insertProduct(newProduct)
//        displayProducts()
//        
//        // Check if online to sync
//        if NetworkManager.shared.isConnected() {
//            print("🌐 ONLINE: Creating product on server...")
//            ProductAPIManager.shared.createProduct(newProduct) { success, error in
//                if success {
//                    DispatchQueue.main.async {
//                        self.showToast(message: "✅ Product created!")
//                        self.displayProducts()
//                    }
//                }
//            }
//        } else {
//            print("📴 OFFLINE: Product saved locally (will sync when online)")
//            showToast(message: "📴 Saved offline (will sync later)")
//        }
//    }
//    
//    func fetchProductsFromAPI() {
//        // 🌐 Check network status first
//        if !NetworkManager.shared.isConnected() {
//            print("📴 OFFLINE MODE: Loading from SQLite")
//            loadingIndicator.stopAnimating()
//            displayProducts()
//            showToast(message: "📴 Offline Mode")
//            return
//        }
//        
//        // ✅ ONLINE: Fetch from API
//        print("🌐 ONLINE MODE: Fetching from API")
//        
//        // Swift ProductAPIManager automatically uses Objective-C AuthManager token
//        ProductAPIManager.shared.fetchProducts(page: 1) { products, error in
//            self.loadingIndicator.stopAnimating()
//            
//            if let products = products {
//                print("✅ Fetched \(products.count) products from API")
//            } else {
//                print("❌ Error fetching products: \(error?.localizedDescription ?? "")")
//            }
//            
//            self.displayProducts()
//        }
//    }
//    
//    func syncAllChanges() {
//        
//        ProductAPIManager.shared.syncUnsyncedProducts { success in
//            DispatchQueue.main.async {
//                
//                if success {
//                    self.showToast(message: "✅ Synced successfully!")
//                    self.displayProducts()
//                }
//            }
//        }
//    }
//}
//
//// MARK: - CollectionView Delegate & DataSource
//extension ViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
//    
//    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        return products.count
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductCell", for: indexPath) as! ProductCell
//        
//        cell.configure(with: products[indexPath.item])
//        return cell
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        let width = (collectionView.bounds.width - 20) / 2
//        return CGSize(width: width, height: 260)
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        let product = products[indexPath.item]
//        
//        // Navigate to AddProductViewController with product data
//        let addVC = AddProductViewController()
//        addVC.delegate = self
//        addVC.productToEdit = product  // Pass the product for editing
//        navigationController?.pushViewController(addVC, animated: true)
//    }
//    
//
//}
//
//
//protocol AddProductDelegate: AnyObject {
//    func didAddProduct(name: String, description: String, image: UIImage?)
//    func didUpdateProduct(id: String, name: String, description: String, image: UIImage?)
//    func didDeleteProduct(id: String)
//}
//
//
//extension ViewController: AddProductDelegate {
//    func didAddProduct(name: String, description: String, image: UIImage?) {
//        let imageBase64 = image?.jpegData(compressionQuality: 0.6)?.base64EncodedString()
//
//        let newProduct = Product(
//            id: UUID().uuidString,
//            name: name,
//            description: description,
//            imageBase64: imageBase64,
//            isSynced: false
//        )
//
//        DatabaseManager.shared.insertProduct(newProduct)
//        displayProducts()
//
//        if NetworkManager.shared.isConnected() {
//            ProductAPIManager.shared.createProduct(newProduct) { success, error in
//                if success {
//                    DispatchQueue.main.async {
//                        self.showToast(message: "✅ Product created!")
//                        self.displayProducts()
//                    }
//                }
//            }
//        } else {
//            showToast(message: "📴 Saved offline (will sync later)")
//        }
//    }
//    
//    func didUpdateProduct(id: String, name: String, description: String, image: UIImage?) {
//        let imageBase64 = image?.jpegData(compressionQuality: 0.6)?.base64EncodedString()
//        
//        guard let existingProduct = products.first(where: { $0.id == id }) else { return }
//        
//        var updatedProduct = existingProduct
//        updatedProduct.name = name
//        updatedProduct.description = description
//        updatedProduct.imageBase64 = imageBase64
//        updatedProduct.isSynced = false
//        
//        DatabaseManager.shared.updateProduct(updatedProduct)
//        displayProducts()
//        
//        if NetworkManager.shared.isConnected() {
//            ProductAPIManager.shared.updateProduct(updatedProduct) { success, _ in
//                if success {
//                    DispatchQueue.main.async {
//                        self.showToast(message: "✅ Product updated!")
//                        self.displayProducts()
//                    }
//                }
//            }
//        } else {
//            showToast(message: "📴 Updated offline (will sync later)")
//        }
//    }
//    
//    func didDeleteProduct(id: String) {
//        DatabaseManager.shared.deleteProduct(id: id)
//        displayProducts()
//        
//        if NetworkManager.shared.isConnected() {
//            ProductAPIManager.shared.deleteProduct(id: id) { success, _ in
//                if success {
//                    DispatchQueue.main.async {
//                        self.showToast(message: "🗑️ Product deleted!")
//                    }
//                }
//            }
//        } else {
//            showToast(message: "📴 Deleted offline (will sync later)")
//        }
//    }
//}


// MARK: - Product List View Controller
class ViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var addbtn: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    
    // MARK: - UI Components
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - ViewModel
    private let viewModel = ProductListViewModel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        bindViewModel()
        viewModel.fetchProducts()
        checkLoginAndFetchProfile()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(loadingIndicator)
        
        // Setup CollectionView
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(UINib(nibName: "ProductCell", bundle: nil),
                                forCellWithReuseIdentifier: "ProductCell")
        
        // Layout constraints
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func checkLoginAndFetchProfile() {
          let isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
          
          if isLoggedIn {
              // Fetch profile immediately when already logged in
              AuthManager.shared().fetchProfile { profile, error in
                  if let profile = profile {
                      print("✅ Profile fetched on load: \(profile["firstName"] ?? "")")
                  } else {
                      print("❌ Profile fetch failed: \(error?.localizedDescription ?? "")")
                  }
              }
              
              // Start token refresh timer (refreshes token + profile every 5 minutes in background)
              AuthManager.shared().startTokenRefreshTimer()
              print("✅ Token refresh timer started - Running in background")
          }
      }
    
    // MARK: - Bind ViewModel
    private func bindViewModel() {
        // Bind products
        viewModel.products.bind { [weak self] _ in
            DispatchQueue.main.async {
                self?.collectionView.reloadData()
            }
        }
        
        // Bind loading state
        viewModel.isLoading.bind { [weak self] isLoading in
            DispatchQueue.main.async {
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
                }
            }
        }
        
        // Bind toast messages
        viewModel.toastMessage.bind { [weak self] message in
            guard let message = message else { return }
            DispatchQueue.main.async {
                self?.showToast(message: message)
            }
        }
        
        // Bind error messages
        viewModel.errorMessage.bind { [weak self] error in
            guard let error = error else { return }
            DispatchQueue.main.async {
                self?.showErrorAlert(message: error)
            }
        }
        
        // Bind network status
        viewModel.networkStatus.bind { [weak self] status in
            DispatchQueue.main.async {
                self?.updateUIForNetworkStatus(status)
            }
        }
    }
    
    // MARK: - Actions
    @IBAction func btnAddAction(_ sender: Any) {
        navigateToAddProduct()
    }
    
    private func navigateToAddProduct(with product: Product? = nil) {
        let addVC = AddProductViewController()
        addVC.delegate = self
        addVC.productToEdit = product
        navigationController?.pushViewController(addVC, animated: true)
    }
    
    // MARK: - UI Updates
    private func updateUIForNetworkStatus(_ status: NetworkStatus) {
        switch status {
        case .online:
            // Update UI for online state (e.g., change status bar color)
            break
        case .offline:
            // Update UI for offline state
            break
        }
    }
    
    private func showToast(message: String) {
        let toastLabel = UILabel()
        toastLabel.text = message
        toastLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        toastLabel.textColor = .white
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        toastLabel.textAlignment = .center
        toastLabel.layer.cornerRadius = 20
        toastLabel.clipsToBounds = true
        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(toastLabel)
        
        NSLayoutConstraint.activate([
            toastLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toastLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            toastLabel.widthAnchor.constraint(equalToConstant: 250),
            toastLabel.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        UIView.animate(withDuration: 0.3, delay: 2.0, options: .curveEaseOut) {
            toastLabel.alpha = 0
        } completion: { _ in
            toastLabel.removeFromSuperview()
        }
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    deinit {
        AuthManager.shared().stopTokenRefreshTimer()
    }
}

// MARK: - CollectionView Delegate & DataSource
extension ViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.numberOfProducts
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductCell", for: indexPath) as! ProductCell
        
        if let product = viewModel.product(at: indexPath.item) {
            cell.configure(with: product)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 20) / 2
        return CGSize(width: width, height: 260)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let product = viewModel.product(at: indexPath.item) {
            navigateToAddProduct(with: product)
        }
    }
}

// MARK: - AddProductDelegate
extension ViewController: AddProductDelegate {
    
    func didAddProduct(name: String, description: String, image: UIImage?) {
        viewModel.createProduct(name: name, description: description, image: image)
    }
    
    func didUpdateProduct(id: String, name: String, description: String, image: UIImage?) {
        viewModel.updateProduct(id: id, name: name, description: description, image: image)
    }
    
    func didDeleteProduct(id: String) {
        viewModel.deleteProduct(id: id)
    }
}

// MARK: - AddProductDelegate Protocol
protocol AddProductDelegate: AnyObject {
    func didAddProduct(name: String, description: String, image: UIImage?)
    func didUpdateProduct(id: String, name: String, description: String, image: UIImage?)
    func didDeleteProduct(id: String)
}
