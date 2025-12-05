//
//  AuthManager.m
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 04/12/25.
//

#import "AuthManager.h"

@interface AuthManager()
@property (nonatomic, strong) NSString *authToken;
@property (nonatomic, strong) NSTimer *refreshTimer;
@property (nonatomic, strong) NSString *lastUsername;
@property (nonatomic, strong) NSString *lastPassword;
@end

@implementation AuthManager

+ (instancetype)sharedManager {
    static AuthManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[self alloc] init];
    });
    return manager;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        // Load saved token
        self.authToken = [[NSUserDefaults standardUserDefaults] objectForKey:@"authToken"];
        
        // ✅ Load saved credentials for token refresh
        self.lastUsername = [[NSUserDefaults standardUserDefaults] objectForKey:@"lastUsername"];
        self.lastPassword = [[NSUserDefaults standardUserDefaults] objectForKey:@"lastPassword"];
        
        NSLog(@"AuthManager initialized - Token: %@, Username: %@",
              self.authToken ? @"Present" : @"Absent",
              self.lastUsername ?: @"None");
    }
    return self;
}

- (void)loginWithUsername:(NSString *)username
                 password:(NSString *)password
               completion:(void(^)(BOOL success, NSString *token, NSError *error))completion {
    
    // ✅ Save credentials both in memory and UserDefaults
    self.lastUsername = username;
    self.lastPassword = password;
    
    [[NSUserDefaults standardUserDefaults] setObject:username forKey:@"lastUsername"];
    [[NSUserDefaults standardUserDefaults] setObject:password forKey:@"lastPassword"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    NSDictionary *requestBody = @{ @"username": username, @"password": password };
    NSURL *url = [NSURL URLWithString:@"https://dummyjson.com/auth/login"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    
    [request setHTTPMethod:@"POST"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:requestBody options:0 error:nil];
    
    NSURLSessionDataTask *task = [[NSURLSession sharedSession]
        dataTaskWithRequest:request
          completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, nil, error);
            });
            return;
        }
        
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSLog(@"📨 Login Response: %@", json);
        
        NSString *token = json[@"accessToken"];
        if (token) {
            self.authToken = token;
            [[NSUserDefaults standardUserDefaults] setObject:token forKey:@"authToken"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(YES, token, nil);
            });
        } else {
            NSError *customError = [NSError errorWithDomain:@"AuthError"
                                                       code:401
                                                   userInfo:@{NSLocalizedDescriptionKey: @"Invalid credentials"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, nil, customError);
            });
        }
    }];
    [task resume];
}

- (void)fetchProfileWithCompletion:(void(^)(NSDictionary *profile, NSError *error))completion {
    
    if (!self.authToken) {
        NSError *error = [NSError errorWithDomain:@"AuthError"
                                            code:401
                                        userInfo:@{NSLocalizedDescriptionKey: @"No auth token"}];
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(nil, error);
        });
        return;
    }
    
    NSURL *url = [NSURL URLWithString:@"https://dummyjson.com/auth/me"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:[NSString stringWithFormat:@"Bearer %@", self.authToken]
   forHTTPHeaderField:@"Authorization"];
    
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request
        completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
            return;
        }
        
        NSError *parseError;
        NSDictionary *profile = [NSJSONSerialization JSONObjectWithData:data
                                                               options:0
                                                                 error:&parseError];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if (parseError) {
                completion(nil, parseError);
            } else {
                NSLog(@"Profile fetched: %@", profile[@"firstName"]);
                completion(profile, nil);
            }
        });
    }];
    
    [task resume];
}

- (void)startTokenRefreshTimer {
    [self stopTokenRefreshTimer];
    
    // Refresh token every 5 minutes
    self.refreshTimer = [NSTimer scheduledTimerWithTimeInterval:10.0
                                                         target:self
                                                       selector:@selector(refreshToken)
                                                       userInfo:nil
                                                        repeats:YES];
    
    NSLog(@"✅ Token refresh timer started (every 10 seconds for testing)");
}

- (void)stopTokenRefreshTimer {
    if (self.refreshTimer) {
        [self.refreshTimer invalidate];
        self.refreshTimer = nil;
        NSLog(@"⏹️ Token refresh timer stopped");
    }
}

- (void)refreshToken {
    NSLog(@"🔁 Refreshing token...");

    // Ensure we have credentials
    if (!self.lastUsername || !self.lastPassword) {
        NSLog(@"⚠️ Cannot refresh token: missing credentials");
        return;
    }
    
    __weak typeof(self) weakSelf = self;
    [self loginWithUsername:self.lastUsername
                   password:self.lastPassword
                 completion:^(BOOL success, NSString *token, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) { return; }
        
        if (success) {
            NSLog(@"✅ Token refreshed successfully");
            
            // Fetch profile with fresh token
            [strongSelf fetchProfileWithCompletion:^(NSDictionary *profile, NSError *error) {
                if (profile) {
                    NSLog(@"✅ Profile after refresh: %@ %@",
                          profile[@"firstName"], profile[@"lastName"]);
                } else {
                    NSLog(@"❌ Failed to fetch profile after refresh: %@",
                          error.localizedDescription);
                }
            }];
            
        } else {
            NSLog(@"❌ Token refresh failed: %@", error.localizedDescription);
        }
    }];
}


- (NSString *)getCurrentToken {
    return self.authToken;
}

- (void)dealloc {
    [self stopTokenRefreshTimer];
}

@end
