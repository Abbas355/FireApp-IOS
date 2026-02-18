//
//  SentMessageHandler.swift
//  FireApp
//
//  Created by Devlomi on 08/10/2023.
//  Copyright © 2023 Devlomi. All rights reserved.
//

import Foundation
import RealmSwift
import RxSwift
import MapKit


struct SentMessagesHandler {
    
    let messageDecryptor:MessageDecryptor
    let downloadManager:DownloadManager
    
    fileprivate func saveNewMessage(message: Message, toId: String, phone: String, disposeBag: DisposeBag,complete: (@escaping () -> Void)) {
        
        let realmHelper = RealmHelper.getInstance(appRealm)
        
        let needsToFetchUserData =  realmHelper.getUser(uid: message.chatId)  == nil
        //if unknown number contacted us ,we want to download his data and save it in local db
        if !message.isGroup && needsToFetchUserData{
            FireManager.fetchUserDataAndSaveIt(phone:phone, disposeBag: disposeBag, appRealm: appRealm)
        }
        
        if realmHelper.getMessage(messageId: message.messageId, chatId: message.chatId) == nil && realmHelper.getTempMessage(messageId: message.messageId) == nil {
            
            
            let tempMessage = TempMessage.mapMessageToTempMessage(message: message)
            realmHelper.saveObjectToRealm(object: tempMessage,update: false)
            
            Single.zip(fetchThumbIfNeeded(message: message),fetchContentIfNeeded(message: message)).flatMap{fetchThumbResult,fetchContentResult -> Single<Message> in
                if let thumb = fetchThumbResult{
                    message.thumb = thumb
                }
                
                if let content = fetchContentResult{
                    message.content = content
                }
                
                return messageDecryptor.decryptMessage(message: message.detached())
            }.observeOn(MainScheduler.instance).subscribeOn(MainScheduler.instance).flatMap{decryptedMessage ->Single<Message> in
                if decryptedMessage.typeEnum == MessageType.RECEIVED_LOCATION, let location = decryptedMessage.location {
                    return GetMapViewThumb.getMapView(location: location).map{uiImage in
                        if let image = uiImage{
                            let thumb = image.wxCompress().toBase64String()
                            decryptedMessage.thumb = thumb
                        }
                        return decryptedMessage
                    }
                }else{
                    return Single.just(decryptedMessage)
                }
            }.observeOn(MainScheduler.instance).subscribe { (decryptedMessage) in
                
                let status = decryptedMessage.quotedMessage?.status
                if status != nil{
                    decryptedMessage.quotedMessage?.status = nil
                }
                

                if message.typeEnum != .GROUP_EVENT{
                    let user =  getUser(chatId: message.chatId, isGroup: message.isGroup, phone: phone,disposeBag:disposeBag)
                    MessageCreator.saveNewMessage(decryptedMessage, user: user, appRealm: appRealm)
                }
           
                
                let messageType = decryptedMessage.typeEnum
                
                //check if user enabled auto download, then check if the app was terminated, if it's terminated start the download process from Notification Serivce, then check if it's an image or voice, because these types has a small size and Notification Service time is limited
                //if the app was NOT terminated we will leave it for the app service to Download it.
                if AutoDownloadPossibility.canAutoDownload(type: messageType) && UserDefaultsManager.isAppInBackground() && (messageType == .RECEIVED_VOICE_MESSAGE || messageType == .RECEIVED_IMAGE || messageType == .RECEIVED_STICKER) {
                    
                    downloadManager.download(message: decryptedMessage, callback: nil, appRealm: appRealm)
                    
                }
                
                
                
                realmHelper.deleteTempMessage(messageId: message.messageId)
               
                complete()
            } onError: { (error) in
            }.disposed(by: disposeBag)
            
            
            
            
            
        }
    }
    private func fetchThumbIfNeeded(message:Message) -> Single<String?>{
        guard message.typeEnum == .RECEIVED_IMAGE || message.typeEnum == .RECEIVED_VIDEO && message.thumb.isNotEmpty else {
            return Single.just(nil)
        }
        
        return FireConstants.userMessages.child(FireManager.getUid()).child(message.messageId)
            .child(DBConstants.THUMB).rx.observeSingleEvent(.value).map{snapshot in
                return snapshot.value as? String
            }
    }
    
    private func fetchContentIfNeeded(message:Message) -> Single<String?>{
        guard message.typeEnum == .RECEIVED_TEXT  && message.content.isNotEmpty else {
            return Single.just(nil)
        }
        
        return FireConstants.userMessages.child(FireManager.getUid()).child(message.messageId)
            .child(DBConstants.CONTENT).rx.observeSingleEvent(.value).map{snapshot in
                return snapshot.value as? String
            }
    }
    
    fileprivate func doHandleNewMessage(userInfo: [AnyHashable: Any], disposeBag: DisposeBag, complete: (@escaping () -> Void)) {
    
              
        
        let message = MessageMapper.mapDictToSentMessage(dict: userInfo)
        let fromId = message.fromId
        let phone = message.fromPhone

        
        
        //if message is deleted do not save it
        if RealmHelper.getInstance(appRealm).getDeletedMessage(messageId: message.messageId) != nil {
            return
        }
        
        
        
        
        saveNewMessage(message: message, toId: fromId, phone: phone, disposeBag: disposeBag,complete: {
            complete()
        })
        
    }
    
    func handleNewMessage(userInfo: [AnyHashable: Any], disposeBag: DisposeBag,complete: (@escaping () -> Void)) {
        
        guard FireManager.isLoggedIn else {
            return
        }
        
        doHandleNewMessage(userInfo: userInfo, disposeBag: disposeBag,complete: complete)
        
    }
    
    private func getMapView(location: RealmLocation, complete: (@escaping (UIImage?) -> Void)) {
        
        let mapSnapshotOptions = MKMapSnapshotter.Options()
        
        let location = CLLocation(latitude: location.lat, longitude: location.lng)
        
        
        let region = MKCoordinateRegion(center: location.coordinate, latitudinalMeters: 1000, longitudinalMeters: 1000)
        mapSnapshotOptions.region = region
        
        // Set the scale of the image. We'll just use the scale of the current device, which is 2x scale on Retina screens.
        mapSnapshotOptions.scale = UIScreen.main.scale
        
        // Set the size of the image output.
        mapSnapshotOptions.size = CGSize(width: 300, height: 300)
        
        // Show buildings and Points of Interest on the snapshot
        mapSnapshotOptions.showsBuildings = true
        mapSnapshotOptions.showsPointsOfInterest = true
        
        
        
        let snapShotter = MKMapSnapshotter(options: mapSnapshotOptions)
        
        snapShotter.start { (snapshot, error) in
            guard let snapshot = snapshot, error == nil else {
                
                return
            }
            
            UIGraphicsBeginImageContextWithOptions(mapSnapshotOptions.size, true, 0)
            snapshot.image.draw(at: .zero)
            
            let pinView = MKPinAnnotationView(annotation: nil, reuseIdentifier: nil)
            let pinImage = pinView.image
            
            var point = snapshot.point(for: location.coordinate)
            
            //            if rect.contains(point) {
            let pinCenterOffset = pinView.centerOffset
            point.x -= pinView.bounds.size.width / 2
            point.y -= pinView.bounds.size.height / 2
            point.x += pinCenterOffset.x
            point.y += pinCenterOffset.y
            pinImage?.draw(at: point)
            //            }
            
            let image = UIGraphicsGetImageFromCurrentImageContext()
            
            UIGraphicsEndImageContext()
            complete(image)
        }
    }
    func getUser(chatId:String,isGroup:Bool,phone: String, disposeBag:DisposeBag) -> User {
        if let user = RealmHelper.getInstance(appRealm).getUser(uid: chatId) {
            return user
        }
        
        //save temp user data while fetching all data later
        let user = User()
        user.phone = phone
        user.isGroupBool = isGroup
        user.uid = chatId
        

        
        user.isStoredInContacts = false
        
        RealmHelper.getInstance(appRealm).saveObjectToRealm(object: user)
        
        
        return user
    }
    
}

