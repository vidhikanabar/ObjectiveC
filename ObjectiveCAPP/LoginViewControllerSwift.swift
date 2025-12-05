//
//  LoginViewController.swift
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 04/12/25.
//

import UIKit

class LoginViewControllerSwift: UIViewController {
    
    // Background gradient layer
    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0).cgColor,
            UIColor(red: 0.4, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0)
        layer.endPoint = CGPoint(x: 1, y: 1)
        return layer
    }()
    
    // Logo container
    private let logoContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        view.layer.cornerRadius = 50
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoLabel: UILabel = {
        let label = UILabel()
        label.text = "🛍️"
        label.font = UIFont.systemFont(ofSize: 60)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome Back"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign in to continue"
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(white: 1.0, alpha: 0.8)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 10)
        view.layer.shadowRadius = 20
        view.layer.shadowOpacity = 0.2
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Username"
        textField.text = "emilys" // Pre-filled for demo
        textField.borderStyle = .none
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1.0)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let usernameIcon: UILabel = {
        let label = UILabel()
        label.text = "👤"
        label.font = UIFont.systemFont(ofSize: 20)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Password"
        textField.text = "emilyspass" // Pre-filled for demo
        textField.borderStyle = .none
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1.0)
        textField.isSecureTextEntry = true
        textField.backgroundColor = UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1.0)
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let passwordIcon: UILabel = {
        let label = UILabel()
        label.text = "🔒"
        label.font = UIFont.systemFont(ofSize: 20)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sign In", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0)
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let offlineButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("📴 Continue Offline", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(UIColor(red: 0.5, green: 0.5, blue: 0.6, alpha: 1.0), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let networkStatusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupGradient()
        setupUI()
//        updateNetworkStatus()
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }
    
    private func setupGradient() {
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupUI() {
        // Add subviews
        view.addSubview(logoContainer)
        logoContainer.addSubview(logoLabel)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(cardView)
        cardView.addSubview(usernameIcon)
        cardView.addSubview(usernameTextField)
        cardView.addSubview(passwordIcon)
        cardView.addSubview(passwordTextField)
        cardView.addSubview(loginButton)
        loginButton.addSubview(loadingIndicator)
        cardView.addSubview(offlineButton)
        view.addSubview(networkStatusLabel)
        
        // Button actions
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        offlineButton.addTarget(self, action: #selector(offlineTapped), for: .touchUpInside)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            // Logo Container
            logoContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            logoContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoContainer.widthAnchor.constraint(equalToConstant: 100),
            logoContainer.heightAnchor.constraint(equalToConstant: 100),
            
            // Logo
            logoLabel.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoLabel.centerYAnchor.constraint(equalTo: logoContainer.centerYAnchor),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // Card View
            cardView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            // Username Icon
            usernameIcon.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 32),
            usernameIcon.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            
            // Username Field
            usernameTextField.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 32),
            usernameTextField.leadingAnchor.constraint(equalTo: usernameIcon.trailingAnchor, constant: 12),
            usernameTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            usernameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Password Icon
            passwordIcon.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16),
            passwordIcon.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            
            // Password Field
            passwordTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16),
            passwordTextField.leadingAnchor.constraint(equalTo: passwordIcon.trailingAnchor, constant: 12),
            passwordTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Login Button
            loginButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 24),
            loginButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            loginButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            loginButton.heightAnchor.constraint(equalToConstant: 54),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: loginButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: loginButton.centerYAnchor),
            
            // Offline Button
            offlineButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 16),
            offlineButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            offlineButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24),
            
            // Network Status
            networkStatusLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            networkStatusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
//    private func updateNetworkStatus() {
//        if NetworkManager.shared.isConnected() {
//            networkStatusLabel.text = "🌐 Online"
//            networkStatusLabel.textColor = UIColor(red: 0.3, green: 0.8, blue: 0.5, alpha: 1.0)
//        } else {
//            networkStatusLabel.text = "📴 Offline"
//            networkStatusLabel.textColor = UIColor(red: 0.95, green: 0.6, blue: 0.3, alpha: 1.0)
//        }
//    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func loginTapped() {
        guard let username = usernameTextField.text, !username.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            showAlert(title: "Error", message: "Please enter username and password")
            return
        }
        
//        // Check network
//        if !NetworkManager.shared.isConnected() {
//            showAlert(title: "No Internet", message: "Please check your connection or continue offline")
//            return
//        }
        
        // Start loading
        loginButton.setTitle("", for: .normal)
        loadingIndicator.startAnimating()
        loginButton.isEnabled = false
        
        // Call Objective-C AuthManager
        let authManager = AuthManager.shared()
        authManager.login(withUsername: username, password: password) { success, token, error in
            DispatchQueue.main.async {
                self.loginButton.setTitle("Sign In", for: .normal)
                self.loadingIndicator.stopAnimating()
                self.loginButton.isEnabled = true
                
                if success {
                    print("✅ Login successful!")
                    
                    // Start token refresh
                    authManager.startTokenRefreshTimer()
                    
                    // Navigate to products screen
                    self.navigateToProducts()
                } else {
                    self.showAlert(title: "Login Failed", message: error.localizedDescription ?? "Invalid credentials")
                }
            }
        }
    }
    
    @objc private func offlineTapped() {
        // Navigate to products in offline mode
        print("📴 Continuing in offline mode...")
        navigateToProducts()
    }
    
    private func navigateToProducts() {
        let vc = ViewController()
        let nav = UINavigationController(rootViewController: vc)

        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else {
            return
        }

        window.rootViewController = nav
        window.makeKeyAndVisible()

        // Optional smooth transition
        let transition = CATransition()
        transition.type = .fade
        transition.duration = 0.3
        window.layer.add(transition, forKey: kCATransition)
    }

    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
