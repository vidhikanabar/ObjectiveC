//
//  LoginViewController.m
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 04/12/25.
//

#import "LoginViewController.h"
#import "AuthManager.h"
#import "ObjectiveCAPP-Swift.h"

@interface LoginViewController ()
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@end

@implementation LoginViewController



- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setupGradient];
    [self setupUI];
//    [self updateNetworkStatus];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.gradientLayer.frame = self.view.bounds; // refresh size on rotation & safe area
}

#pragma mark - Gradient Background
- (void)setupGradient {
    self.gradientLayer = [CAGradientLayer layer];
    self.gradientLayer.colors = @[
        (__bridge id)[UIColor colorWithRed:0.20 green:0.40 blue:0.90 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:0.28 green:0.53 blue:0.96 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:0.45 green:0.65 blue:1.00 alpha:1.0].CGColor
    ];
    
    self.gradientLayer.startPoint = CGPointMake(0.5, 0.0); // top center
    self.gradientLayer.endPoint   = CGPointMake(0.5, 1.0); // bottom center
    
    [self.view.layer insertSublayer:self.gradientLayer atIndex:0];
}



#pragma mark - UI Setup
- (void)setupUI {
    self.loginButton.layer.cornerRadius = 12;
    
    self.loadingIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    self.loadingIndicator.color = UIColor.whiteColor;
    self.loadingIndicator.translatesAutoresizingMaskIntoConstraints = NO;
    [self.loginButton addSubview:self.loadingIndicator];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.loadingIndicator.centerXAnchor constraintEqualToAnchor:self.loginButton.centerXAnchor],
        [self.loadingIndicator.centerYAnchor constraintEqualToAnchor:self.loginButton.centerYAnchor]
    ]];
    
    _cardView.layer.cornerRadius = 24;
    _cardView.layer.shadowColor = [UIColor blackColor].CGColor;
    _cardView.layer.shadowOffset = CGSizeMake(0, 10);
    _cardView.layer.shadowRadius = 20;
    _cardView.layer.shadowOpacity = 0.2;
    
    _usernameTextField.text = @"emilys";
    _usernameTextField.font = [UIFont systemFontOfSize:16];
    _usernameTextField.textColor = [UIColor colorWithRed:0.2 green:0.2 blue:0.3 alpha:1.0];
    _usernameTextField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _usernameTextField.autocorrectionType = UITextAutocorrectionTypeNo;
    _usernameTextField.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];
    _usernameTextField.layer.cornerRadius = 12;
    _usernameTextField.layer.masksToBounds = YES;
    _usernameTextField.borderStyle = UITextBorderStyleNone;
    UIView *paddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 0)];
    _usernameTextField.leftView = paddingView;
    _usernameTextField.leftViewMode = UITextFieldViewModeAlways;

    _passwordTextField.font = [UIFont systemFontOfSize:16];
    _passwordTextField.text = @"emilyspass";
    _passwordTextField.textColor = [UIColor colorWithRed:0.2 green:0.2 blue:0.3 alpha:1.0];
    _passwordTextField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _passwordTextField.autocorrectionType = UITextAutocorrectionTypeNo;
    _passwordTextField.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];
    _passwordTextField.layer.cornerRadius = 12;
    _passwordTextField.layer.masksToBounds = YES;
    _passwordTextField.borderStyle = UITextBorderStyleNone;
    _passwordTextField.leftViewMode = UITextFieldViewModeAlways;
    UIView *_passwordpaddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 0)];
    _passwordTextField.leftView = _passwordpaddingView;
    _passwordTextField.leftViewMode = UITextFieldViewModeAlways;
    
    UIButton *eyeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [eyeButton setImage:[UIImage imageNamed:@"eye_closed"] forState:UIControlStateNormal];
    [eyeButton setImage:[UIImage imageNamed:@"eye_open"] forState:UIControlStateSelected];
    eyeButton.frame = CGRectMake(0, 0, 30, 30);
    [eyeButton addTarget:self action:@selector(togglePasswordVisibility) forControlEvents:UIControlEventTouchUpInside];

    // container view for padding
    UIView *rightPaddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 30)]; // increase width for more space
    [rightPaddingView addSubview:eyeButton];

    // center the button inside the padding view
    eyeButton.center = CGPointMake(rightPaddingView.bounds.size.width - 18, rightPaddingView.bounds.size.height / 2.0);

    _passwordTextField.rightView = rightPaddingView;
    _passwordTextField.rightViewMode = UITextFieldViewModeAlways;
}

- (void)togglePasswordVisibility {
    UIButton *button = (UIButton *)_passwordTextField.rightView;
    button.selected = !button.selected;
    _passwordTextField.secureTextEntry = !button.selected;
}

#pragma mark - Login Action
- (IBAction)loginButtonTapped:(UIButton *)sender {
    NSString *username = self.usernameTextField.text;
    NSString *password = self.passwordTextField.text;
    
    if (username.length == 0 || password.length == 0) {
        [self showAlert:@"Please enter username and password"];
        return;
    }
    
    [self.loadingIndicator startAnimating];
    [self.loginButton setEnabled:NO]; // Disable button during loading
    [self.loginButton setTitle:@"" forState:UIControlStateNormal];
    
    AuthManager *auth = [AuthManager sharedManager];
    [auth loginWithUsername:username password:password completion:^(BOOL success, NSString *token, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.loadingIndicator stopAnimating];
            [self.loginButton setEnabled:YES];
            [self.loginButton setTitle:@"Sign In" forState:UIControlStateNormal];
            
            if (success) {
                           // ✅ Save login state - Timer will start in ViewController
                           [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"isLoggedIn"];
                           [[NSUserDefaults standardUserDefaults] synchronize];
                           
                           // Navigate to home
                           [self navigateToHome];
                       } else {
                NSString *message = error.localizedDescription ?: @"Login failed";
                if ([error.domain isEqualToString:NSURLErrorDomain] && error.code == NSURLErrorNotConnectedToInternet) {
                    message = @"No internet connection";
                }
                [self showAlert:message];
            }
        });
    }];
}

#pragma mark - Offline mode
- (IBAction)offlineTapped:(UIButton *)sender {
    [self navigateToHome];
}

- (void)navigateToHome {
    ViewController *vc = [[ViewController alloc] initWithNibName:@"ViewController" bundle:nil];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];

    UIWindowScene *scene = (UIWindowScene *)UIApplication.sharedApplication.connectedScenes.allObjects.firstObject;
    SceneDelegate *sceneDelegate = (SceneDelegate *)scene.delegate;
    UIWindow *window = sceneDelegate.window;

    window.rootViewController = nav;
    [window makeKeyAndVisible];
}


#pragma mark - Alerts
- (void)showAlert:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Alert"
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}


@end

