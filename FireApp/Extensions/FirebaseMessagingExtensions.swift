//
//  FirebaseMessagingExtensions.swift
//  FireApp
//
//  Created by Devlomi on 2/9/20.
//  Copyright © 2020 Devlomi. All rights reserved.
//

import Foundation
import FirebaseMessaging
import RxSwift

extension Messaging {
    func subscribeToTopicRx(topic: String) -> Single<Void> {
        return Single<Void>.create { (observer) -> Disposable in
            self.subscribe(toTopic: topic) { (error) in
                if let error = error {
                    observer(.failure(error))
                } else {
                    
                    observer(.success(Void()))
                }
            }
            return Disposables.create()
        }

    }
    
    func getToken() -> Single<String> {
        return Single<String>.create { (observer) -> Disposable in
            self.token { (token, error) in
              if let error = error {
                  observer(.failure(error))
              } else if let token = token {
                observer(.success(token))
              }
            }
            
            return Disposables.create()
        }
    }
    func unsubscribeFromTopicRx(topic: String) -> Single<Void> {
        return Single<Void>.create { (observer) -> Disposable in
            self.unsubscribe(fromTopic: topic) { (error) in
                if let error = error {
                    observer(.failure(error))
                } else {
                    observer(.success(Void()))
                }
            }
            return Disposables.create()
        }

    }
}
