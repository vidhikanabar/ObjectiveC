//
//  ProductCollectionViewCell.swift
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 05/12/25.
//

import UIKit

class ProductCell: UICollectionViewCell {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 18
        containerView.layer.masksToBounds = false

        containerView.layer.shadowColor = UIColor(red: 0.1, green: 0.2, blue: 0.4, alpha: 0.25).cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 10)
        containerView.layer.shadowRadius = 25
        containerView.layer.shadowOpacity = 0.4
        containerView.layer.borderWidth = 0.4
        containerView.layer.borderColor = UIColor(white: 0.90, alpha: 1).cgColor


        productImageView.layer.cornerRadius = 12
        lblName.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1.0)
        lblDescription.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.6, alpha: 1.0)
    }

    func configure(with product: Product) {
        lblName.text = product.name
        lblDescription.text = product.description

        if let imageBase64 = product.imageBase64,
           let imageData = Data(base64Encoded: imageBase64),
           let image = UIImage(data: imageData) {
            productImageView.image = image
        } else {
            let gradientLayer = CAGradientLayer()
            gradientLayer.colors = [
                UIColor(red: 0.6, green: 0.7, blue: 0.9, alpha: 1.0).cgColor,
                UIColor(red: 0.8, green: 0.85, blue: 0.95, alpha: 1.0).cgColor
            ]
            gradientLayer.frame = productImageView.bounds
            productImageView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            productImageView.layer.addSublayer(gradientLayer)
        }
    }
}


