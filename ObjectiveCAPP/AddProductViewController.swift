//
//  AddProductViewController.swift
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 05/12/25.
//

import UIKit

class AddProductViewController: UIViewController {

    weak var delegate: AddProductDelegate?

    @IBOutlet weak var btnSaveProduct: UIButton!
    @IBOutlet weak var btnDeleteProduct: UIButton!
    @IBOutlet weak var TxtDescription: UITextView!
    @IBOutlet weak var lblProductName: UITextField!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var cardView: UIView!
    
    // Add property to hold the product being edited
    var productToEdit: Product?
    var isEditMode: Bool {
        return productToEdit != nil
    }


    private let saveButton: UIButton = {
        let button = UIButton()
        button.setTitle("Save Product", for: .normal)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.3, alpha: 1)
        button.layer.cornerRadius = 15
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateDataIfEditing()

        let tapImage = UITapGestureRecognizer(target: self, action: #selector(selectImage))
        imgProduct.addGestureRecognizer(tapImage)
    }

    private func setupUI() {
        title = isEditMode ? "Edit Product" : "Add Product"
        view.backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        lblProductName.placeholder = "Product Name"
        lblProductName.borderStyle = .roundedRect
        cardView.layer.cornerRadius = 16
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowRadius = 8
        
        imgProduct.layer.cornerRadius = 15
        
        // Update button title based on mode
        btnSaveProduct.setTitle(isEditMode ? "Update Product" : "Save Product", for: .normal)
        
        // Show/hide delete button
        btnDeleteProduct.isHidden = !isEditMode
        if isEditMode {
            btnDeleteProduct.backgroundColor = .systemRed
            btnDeleteProduct.layer.cornerRadius = 15
        }
        
        TxtDescription.font = .systemFont(ofSize: 15)
        TxtDescription.layer.cornerRadius = 12
        TxtDescription.layer.borderWidth = 1
        TxtDescription.layer.borderColor = UIColor.lightGray.withAlphaComponent(0.5).cgColor
    }
    
    private func populateDataIfEditing() {
        guard let product = productToEdit else { return }
        
        // Populate fields with existing data
        lblProductName.text = product.name
        TxtDescription.text = product.description
        
        // Load image if available
        if let imageBase64 = product.imageBase64,
           let imageData = Data(base64Encoded: imageBase64),
           let image = UIImage(data: imageData) {
            imgProduct.image = image
        }
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        guard let name = lblProductName.text, !name.isEmpty,
              let description = TxtDescription.text, !description.isEmpty else {
            // Show alert for empty fields
            let alert = UIAlertController(
                title: "Error",
                message: "Please fill all fields",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        if isEditMode {
            // Update existing product
            delegate?.didUpdateProduct(
                id: productToEdit!.id,
                name: name,
                description: description,
                image: imgProduct.image
            )
        } else {
            // Create new product
            delegate?.didAddProduct(
                name: name,
                description: description,
                image: imgProduct.image
            )
        }
        
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDeleteAction(_ sender: Any) {
        guard let product = productToEdit else { return }
        
        let alert = UIAlertController(
            title: "Delete Product",
            message: "Are you sure you want to delete this product?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            self.delegate?.didDeleteProduct(id: product.id)
            self.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }

    @objc private func selectImage() {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        picker.delegate = self
        present(picker, animated: true)
    }
}

extension AddProductViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        if let selected = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
            imgProduct.image = selected
        }
    }
}

