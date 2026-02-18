//
//  SettingsVC.swift
//  FireApp
//
//  Created by Devlomi on 11/16/19.
//  Copyright © 2019 Devlomi. All rights reserved.
//

import UIKit
import AVFoundation
import FirebaseFunctions

class SettingsVC: BaseTableVC {
    
    lazy var readerVC: QRCodeReaderViewController = {
        let builder = QRCodeReaderViewControllerBuilder {
            $0.reader = QRCodeReader(metadataObjectTypes: [.qr], captureDevicePosition: .back)
            
            // Configure the view controller (optional)
            $0.showTorchButton        = false
            $0.showSwitchCameraButton = false
            $0.showCancelButton       = false
            $0.showOverlayView        = true
            $0.rectOfInterest         = CGRect(x: 0.2, y: 0.2, width: 0.6, height: 0.6)
        }
        
        return QRCodeReaderViewController(builder: builder)
    }()
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()


    }

 
    
    

    //fix for a tint color bug on IOS 12 
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        let image = cell.imageView?.image?.withRenderingMode(.alwaysTemplate)
        if let image = image {
            cell.imageView?.image = image
            cell.imageView?.tintColor = .systemBlue
        }

        return cell
    }
    
    private func openQRCodeScanner(){
        readerVC.delegate = self
        
        
        // Presents the readerVC as modal form sheet
        readerVC.modalPresentationStyle = .formSheet
        
        present(readerVC, animated: true, completion: nil)
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        switch indexPath.row {
        case 0:
            performSegue(withIdentifier: "toProfile", sender: nil)
        case 1:
            openQRCodeScanner()
        case 2:
            performSegue(withIdentifier: "toNotifications", sender: nil)
        case 3:
            performSegue(withIdentifier: "toChatSettings", sender: nil)
            
        case 5:
            if let url = URL(string: Config.privacyPolicyLink) {
                UIApplication.shared.open(url)
            }
            
        case 6:
            performSegue(withIdentifier: "toAboutSettings", sender: nil)
            
        case 7:
            let alert = UIAlertController(title: Strings.delete_account, message: Strings.delete_account_confirmation, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: Strings.cancel, style: .cancel))
            alert.addAction(UIAlertAction(title: Strings.delete, style: .destructive, handler: { _ in
                self.showLoadingViewAlert()
                FireConstants.mainRef.child("deleteUsersRequests").child(FireManager.getUid()).setValue(true) { error, ref in
                    self.hideLoadingViewAlert {
                        if let _ = error{
                            self.showAlert(type: .error, message: Strings.unknown_error)
                            return
                        }
                        
                        FireManager.logoutAndDelete()
                        
                        AppDelegate.shared.goToInitialVC()
                    }
                    
                }
            }))
            present(alert,animated: true)
            
            
        default:
            break
        }
    }
    
}

extension SettingsVC:QRCodeReaderViewControllerDelegate{
    private func decodeResult(result:String) -> String?{
        
        if let data = Data(base64Encoded: result), let decodedString = String(data: data, encoding: .utf8) {
            return decodedString
        }
        return nil
    }
    
    // MARK: - QRCodeReaderViewController Delegate Methods
    
    func reader(_ reader: QRCodeReaderViewController, didScanResult result: QRCodeReaderResult) {
        let prefix = "fapreqid_"
        reader.stopScanning()
        dismiss(animated: true ){
            self.showLoadingViewAlert()
            guard let decoded = self.decodeResult(result: result.value) else{
                self.hideLoadingViewAlert(){
                    self.showAlert(type: .error, message: "Invalid")
                }
                return
            }
            if !decoded.starts(with: prefix){
                self.hideLoadingViewAlert(){
                    self.showAlert(type: .error, message: "Invalid")
                }
                return
            }
            let data = ["requestId":result.value]
            Functions.functions().httpsCallable("approveDesktopLogin").rx.call(data).subscribe { _ in
                
            } onError: { error in
                self.hideLoadingViewAlert(){
                    self.showAlert(type: .error, message: Strings.error)
                }
            } onCompleted: {
                self.hideLoadingViewAlert(){
                    let alert = UIAlertController(title: "Logged In", message: "Please continue on your desktop app.", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: Strings.ok, style: .default))
                    self.present(alert, animated: true)
                }
            }.disposed(by: self.disposeBag)

        }
    }
    
    
    func readerDidCancel(_ reader: QRCodeReaderViewController) {
        reader.stopScanning()
        dismiss(animated: true, completion: nil)
    }
}

extension SettingsVC:TabBarChild{
    func didSelectTab() {
        tabBarController?.navigationItem.title = Strings.settings
        tabBarController?.navigationItem.rightBarButtonItem = nil
    }
}
