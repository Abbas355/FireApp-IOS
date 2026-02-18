//
//  MessageMapper.swift
//  FireApp
//
//  Created by Devlomi on 08/10/2023.
//  Copyright © 2023 Devlomi. All rights reserved.
//

import Foundation
import RealmSwift

class MessageMapper{
    
    static func mapDictToSentMessage(dict:[AnyHashable:Any]) -> Message{
        
        let messageId = dict[DBConstants.MESSAGE_ID] as? String ?? ""
        let isGroup = dict.keys.contains("isGroup")
        //getting data from fcm message and convert it to a message
        let phone = dict[DBConstants.PHONE] as? String ?? ""
        let content = dict[DBConstants.CONTENT] as? String ?? ""
        let timestampStr = dict[DBConstants.TIMESTAMP]as? String ?? Date().currentTimeMillisStr()
        let timestamp = Int(timestampStr) ?? Date().currentTimeMillisLong()
        let typeStr = dict[DBConstants.TYPE] as? String ?? "0"
        let typeInt = Int(typeStr) ?? 0
        
        let type = MessageType(rawValue: typeInt)
        //get sender uid
        let fromId = dict[DBConstants.FROM_ID]as? String ?? ""
        let toId = dict[DBConstants.TOID] as? String ?? ""
        let metadata = dict[DBConstants.METADATA] as? String ?? ""
        
        let mediaDuration = dict[DBConstants.MEDIADURATION] as? String ?? ""
        let fileSize = dict[DBConstants.FILESIZE] as? String ?? ""
        let mediaDurationMillis = dict["mediaDurationMillis"] as? String ?? "0"
        
        
        let thumb = dict["thumb"] as? String ?? ""
        
        let isForwarded = Bool(dict["isForwarded"] as? String ?? "false") ?? false
        let isChannel = Bool(dict["isChannel"] as? String ?? "false") ?? false
        let groupId = dict["groupId"] as? String ?? ""
        
        let recipientId = isGroup && groupId.isNotEmpty ? groupId : toId
        
        
        

        let message = Message()
        
        
        if let quotedMessageId = dict["quotedMessageId"] as? String, let quotedMessage = RealmHelper.getInstance(appRealm).getMessage(messageId: quotedMessageId) {
            message.quotedMessage = QuotedMessage.messageToQuotedMessage(quotedMessage)
        }
        
        //status reply
        if let statusId = dict["statusId"] as? String, let status = RealmHelper.getInstance(appRealm).getStatus(statusId: statusId){
            message.status = status
            let quotedMessage = StatusHelper.statusToMessage(status: status, userId: fromId)
            quotedMessage.fromId = FireManager.getUid()
            quotedMessage.chatId = fromId
            message.quotedMessage = QuotedMessage.messageToQuotedMessage(quotedMessage)
        }



        if let contactJsonString = dict["contact"] as? String {
            message.downloadUploadState = .DEFAULT
            let realmContact = RealmContact(name: content, numbers: List<PhoneNumber>())
            realmContact.jsonString = contactJsonString
            message.contact = realmContact
        }

        if dict["location"] != nil {
            
            message.downloadUploadState = .DEFAULT
            if let lat = dict["lat"] as? String, let lng = dict["lng"] as? String{
                let name = dict["name"] as? String ?? ""
                let address = dict["address"] as? String ?? ""
                let location = RealmLocation( lat: lat, lng: lng,address: address, name: name)
                message.location = location
            }
        }

        
        
        //status reply
        if let statusId = dict["statusId"] as? String, let status = RealmHelper.getInstance(appRealm).getStatus(statusId: statusId){
            message.status = status
            let quotedMessage = StatusHelper.statusToMessage(status: status, userId: fromId)
            quotedMessage.fromId = FireManager.getUid()
            quotedMessage.chatId = fromId
            message.quotedMessage = QuotedMessage.messageToQuotedMessage(quotedMessage)
        }
        
        let priority = Int(dict["priority"]  as? String ?? "-1") ?? -1
        let voiceMessageTitle = dict["voiceMessageTitle"] as? String ?? ""
        let replyDate = Int(dict["replyDate"] as? String ?? "-1") ?? -1
        let autoDeleteMessage = Bool(dict["autoDeleteMessage"] as? String ?? "false") ?? false
        let expiredAfter = Int(dict["expiredAfter"] as? String ?? "-1") ?? -1
        let forwardDisabled = Bool(dict["forwardDisabled"] as? String ?? "false") ?? false
        let encryptionType = dict[DBConstants.ENCRYPTION_TYPE] as? String ?? EncryptionType.NONE

        message.encryptionType = encryptionType
        
        
        message.isForwarded = isForwarded
        message.src = "dkp"
        message.messageState = .SENT
        message.content = content
        message.timestamp = timestamp
        message.fromId = fromId
        message.typeEnum = type ?? MessageType.DEFAULT
        message.messageId = messageId
        message.toId = recipientId
        message.chatId = recipientId
        message.isGroup = isGroup
        message.thumb = thumb
        message.metatdata = metadata
        message.mediaDuration = mediaDuration
        message.fileSize = fileSize
        message.fromPhone = phone

            //set it to loading to start downloading automatically when the app starts
            let downloadUploadState:DownloadUploadState = AutoDownloadPossibility.canAutoDownload(type: message.typeEnum) ? .LOADING : .FAILED

            message.downloadUploadState = downloadUploadState
            
        return message

    }
}
