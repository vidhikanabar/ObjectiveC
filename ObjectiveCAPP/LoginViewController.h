//
//  LoginViewController.h
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 04/12/25.
//

#import <UIKit/UIKit.h>
#import "LoginViewController.h"
#import "AuthManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface LoginViewController : UIViewController

@property (weak, nonatomic) IBOutlet UIView *cardView;

@property (weak, nonatomic) IBOutlet UITextField *usernameTextField;
@property (weak, nonatomic) IBOutlet UITextField *passwordTextField;

@property (weak, nonatomic) IBOutlet UIButton *loginButton;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;

- (IBAction)loginButtonTapped:(id)sender;


@end

NS_ASSUME_NONNULL_END
