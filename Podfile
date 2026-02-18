# Uncomment the next line to define a global platform for your project

 platform :ios, '12.0'
use_frameworks!
target 'FireApp' do
  # Comment the next line if you're not using Swift and don't want to use dynamic frameworks

  # Pods for FireApp
  pod 'Protobuf', '3.29.4'

  pod 'GoogleUtilities'
  pod 'RealmSwift'
  pod 'Google-Mobile-Ads-SDK'
  pod 'FirebaseCore' , '10.29.0'
  pod 'FirebaseMessaging', '10.29.0'
  pod 'FirebaseDatabase' , '10.29.0'
  pod 'FirebaseAuth', '10.29.0'
  pod 'FirebaseStorage', '10.29.0'
  pod 'FirebaseFunctions', '10.29.0'
  pod 'FirebaseUI/Phone', '9.0.0'
  pod 'UITextView+Placeholder'
  pod "SwiftyCam"
  pod 'BubbleTransition'
  pod 'LBTATools'
  pod 'UIColor_Hex_Swift'
  pod 'ImageScrollView'
  pod 'Hero'
  pod 'iRecordView'
  pod 'JFContactsPicker' , :git => 'https://github.com/3llomi/JFContactsPicker'
  pod "TTCardView"
  pod 'LocationPicker', :git => 'https://github.com/3llomi/LocationPicker'
  pod 'GrowingTextView'
  pod 'IQKeyboardManagerSwift'
  pod 'ContextMenu'
  pod 'CircleProgressButton'
  pod 'SwiftEventBus'
  pod 'libPhoneNumber-iOS'
  pod 'RxSwift', '6.9.0'
  pod 'RxCocoa', '6.9.0'
  pod 'RxOptional' , '5.0.6'
  pod 'CircleProgressView'
  pod 'Kingfisher', '7.12.0'
  pod 'iOSPhotoEditor'
  pod 'AgoraRtcEngine_iOS' , '3.6.2'
  pod 'ALCameraViewController'
  pod 'WXImageCompress'
  pod 'DateTimePicker'
  pod 'KBStickerView'
  
  pod 'Permission/Photos'
  pod 'Permission/Notifications'
  pod 'Permission/Microphone'
  pod 'Permission/MediaLibrary'
  pod 'Permission/Contacts'
  pod 'Permission/Camera'

  pod 'BadgeSwift'
  pod "AlertBar"
  pod 'NotificationBannerSwift', :git => 'https://github.com/Daltron/NotificationBanner.git'
  pod 'NotificationView'
  pod 'BottomPopup'

  pod 'ZIPFoundation'
  pod 'RNCryptor'
  pod 'VirgilE3Kit', '4.0.1'










end

target 'ShareExtension' do
  pod 'RealmSwift'
    pod 'RxSwift', '6.9.0'
    pod 'RxCocoa', '6.9.0'
    pod 'VirgilE3Kit', '4.0.1'

   
end

target 'NotificationService' do
  pod 'Protobuf', '3.29.4'
  pod 'GoogleUtilities'
  
  pod 'RealmSwift'
  

  pod 'FirebaseMessaging', '10.29.0'
  pod 'FirebaseDatabase' , '10.29.0'
  pod 'FirebaseAuth', '10.29.0'
  pod 'FirebaseStorage', '10.29.0'
  pod 'FirebaseFunctions', '10.29.0'

  pod 'RxSwift', '6.9.0'
  pod 'RxCocoa', '6.9.0'
  pod 'RxOptional' , '5.0.6'
  pod 'WXImageCompress'
  pod 'SwiftEventBus'
  pod 'libPhoneNumber-iOS'
  pod 'Kingfisher', '7.12.0'
  pod 'VirgilE3Kit', '4.0.1'

end


post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings["DEVELOPMENT_TEAM"] = ""
            config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "12.0"
         end
        if target.name.start_with?("GoogleDataTransport")
                  target.build_configurations.each do |config|
                    config.build_settings['CLANG_WARN_STRICT_PROTOTYPES'] = 'NO'
                  end
           end
    end
  end
end
