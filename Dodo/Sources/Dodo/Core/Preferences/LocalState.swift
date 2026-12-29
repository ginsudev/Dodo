//
//  GlobalState.swift
//
//
//  Created by Noah Little on 21/12/2022.
//

import Foundation
import GSCore

final class LocalState: ObservableObject {
    static let shared = LocalState()
    
    var isLandscape: Bool { GlobalState.shared.isLandscapeExcludingiPad }
    
    @Published
    var isScreenOff = false {
        didSet {
            NotificationCenter.default.post(name: .refreshOnceContent, object: nil)
        }
    }
    
    /// The date to draw while the Always-On display is active, or nil when the screen is on.
    @Published
    var alwaysOnDate: Date?
    
    var dodoFrame: CGRect = .zero
}
