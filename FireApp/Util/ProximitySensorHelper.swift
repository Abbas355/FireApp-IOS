//
//  ProximitySensorHelper.swift
//  FireApp
//
//  Created by Devlomi on 12/26/19.
//  Copyright © 2019 Devlomi. All rights reserved.
//

import UIKit

protocol ProximitySensorDelegate:AnyObject {
    func didChange(near:Bool)
}
class ProximitySensorHelper {
    private weak var delegate:ProximitySensorDelegate?
    private let device = UIDevice.current
    private var observer: NSKeyValueObservation?

    
    init(delegate:ProximitySensorDelegate) {
        self.delegate = delegate
        self.observer = UIDevice.current.observe(\.proximityState) { [weak self] (device:UIDevice, _) in
            let near = device.proximityState
            self?.delegate?.didChange(near: near)
        }
    }
    
    func setProximitySensorEnabled(_ enabled: Bool) {
        device.isProximityMonitoringEnabled = enabled
    }
    
    
    func cleanup()  {
        observer?.invalidate()
    }

 
}
