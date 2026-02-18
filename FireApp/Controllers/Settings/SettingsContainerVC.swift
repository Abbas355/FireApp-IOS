//
//  SettingsContainerVC.swift
//  FireApp
//
//  Created by Devlomi on 22/09/2024.
//  Copyright © 2024 Devlomi. All rights reserved.
//

import UIKit

class SettingsContainerVC: BaseVC {
    
}

extension SettingsContainerVC:TabBarChild{
    func didSelectTab() {
        tabBarController?.navigationItem.title = Strings.settings
        tabBarController?.navigationItem.rightBarButtonItem = nil
    }
}
