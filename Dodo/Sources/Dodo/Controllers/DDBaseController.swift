//
//  DDBaseController.swift
//  
//
//  Created by Noah Little on 19/11/2022.
//

import SwiftUI
import DodoC

final class DDBaseController: UIViewController {
    private let hostingController = LSPresentableHostingController(rootView: Container())

    override func _canShowWhileLocked() -> Bool {
        return true
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = nil
        hostingController.view.backgroundColor = nil
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupConstrains()
    }
    
    // The lock screen only asks its direct children for Always-On updates, so pass them on to SwiftUI.
    override func _timelines(for dateInterval: DateInterval) -> [Any] {
        hostingController._timelines(for: dateInterval)
    }
    
    // iOS prepares several frames ahead of time, so use the frame's date and not the current one.
    // It sends nil when the screen wakes.
    override func _update(with frameSpecifier: BLSAlwaysOnFrameSpecifier?) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            LocalState.shared.alwaysOnDate = frameSpecifier?.presentationInterval.start
        }
        hostingController._update(with: frameSpecifier) {}
        // Frames are captured as soon as this returns, so draw now.
        hostingController.view.setNeedsLayout()
        hostingController.view.layoutIfNeeded()
    }
    
    func setupConstrains() {
        hostingController.view.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = !LocalState.shared.isLandscape
        hostingController.view.updateConstraints()
    }
}
