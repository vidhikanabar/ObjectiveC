//
//  AuthManager.h
//  ObjectiveCAPP
//
//  Created by Vidhi Kanbar on 04/12/25.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AuthManager : NSObject

+ (instancetype)sharedManager;
- (void)loginWithUsername:(NSString *)username
                 password:(NSString *)password
               completion:(void(^)(BOOL success, NSString *token, NSError *error))completion;
- (void)fetchProfileWithCompletion:(void(^)(NSDictionary * _Nullable profile, NSError * _Nullable error))completion;
- (void)startTokenRefreshTimer;
- (void)stopTokenRefreshTimer;
- (NSString * _Nullable)getCurrentToken;


@end

NS_ASSUME_NONNULL_END
