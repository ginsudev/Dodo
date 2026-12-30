//
//  NotificationsLayoutHooks.swift
//  Dodo
//
//  Created by Noah Little on 12/8/2026.
//

import DodoC
import UIKit
import Shook
import CydiaSubstrate

@HookGroup
final class NotificationsLayoutHooks {
    
    // Disables layout from bottom for iOS 16+ notification list
    @ClassHook("NCNotificationMasterList", type: NSObject.self)
    final class NCNotificationMasterList_Hook {
        
        @Hook("isCollapsibleNotificationListSupported")
        func isCollapsibleNotificationListSupported() -> Bool {
            false
        }
    }
    
    // Disables layout from bottom for iOS 16+ notification list (In case master list gets (re)set).
    @ClassHook("NCNotificationListView", type: NCNotificationListView.self)
    final class NCNotificationListView_Hook {
        
        @Hook("layoutFromBottom")
        func layoutFromBottom() -> Bool {
            false
        }
        
        // iOS 18+ ignores layoutFromBottom. It starts the notifications at the bottom of the screen and scrolls them up
        // until they reach the spacer below the status bar. That scroll distance is the screen height minus the spacer's
        // height, so report a spacer that leaves almost none. The list then rests at the top and scrolls straight away.
        @Hook("sizeThatFits:")
        func sizeThatFits(_ size: CGSize) -> CGSize {
            var fittingSize = orig.sizeThatFits(size)
            
            guard #available(iOS 18.0, *),
                  let section = target.dataSource as? NCNotificationListSupplementaryViewsSection,
                  let rootList = section.delegate as? NCNotificationRootModernList,
                  rootList.notificationListSections?.first as AnyObject? === section,
                  let rootListView = rootList.rootListView,
                  // Only the scroll distance is measured at full width. The visible layout uses the inset width.
                  size.width == rootListView.bounds.width else {
                return fittingSize
            }
            
            fittingSize.height += NotificationsLayoutHooks.extraSpacerHeight(fittingSize.height, in: rootListView)
            return fittingSize
        }
        
        // iOS 18+ leaves a gap below the system media player, which closes as the list scrolls up from the bottom.
        // The list already rests at the top, so the gap would never close.
        @Hook("additionalBottomSpace")
        func additionalBottomSpace() -> CGFloat {
            guard PreferenceManager.shared.settings.mediaPlayer.timeMediaPlayerStyle != .time else { return 0.0 }
            return orig.additionalBottomSpace()
        }
    }
    
    @ClassHook("NCNotificationRootModernList", type: NSObject.self)
    final class NCNotificationRootModernList_Hook {
        
        // The content height includes the spacer height reported above, so take the extra height back off.
        // Otherwise the last notification scrolls off the top of the screen.
        @Hook("targetContentHeightForNotificationList:")
        func targetContentHeight(for listView: NCNotificationListView) -> CGFloat {
            let contentHeight = orig.targetContentHeight(for: listView)
            
            guard #available(iOS 18.0, *),
                  let rootList = target as? NCNotificationRootModernList,
                  let section = rootList.notificationListSections?.first as? NCNotificationListSupplementaryViewsSection,
                  let spacerHeight = section.listView?.contentSize.height else {
                return contentHeight
            }
            
            // An empty list doesn't include the reported height, so never go below the spacer itself.
            let extraHeight = NotificationsLayoutHooks.extraSpacerHeight(spacerHeight, in: listView)
            return max(spacerHeight, contentHeight - extraHeight)
        }
    }
    
    // Remove time offset from the listMinY, otherwise big empty gap appears.
    @ClassHook("CSCoverSheetViewController", type: CSCoverSheetViewController.self)
    final class CSCoverSheetViewController_Hook: NSObject {

        @Hook("listMinY")
        func listMinY() -> CGFloat {
            let topBuffer: CGFloat = 20.00
            return (target.view?.safeAreaInsets.top ?? 0.0) + topBuffer
        }
    }
    
    @ClassHook("NCNotificationStructuredListViewController", type: NCNotificationStructuredListViewController.self)
    final class NCNotificationStructuredListViewController_Hook {
        @Property private var cropFrame: CAGradientLayer = .init()
        
        @Hook("viewDidLoad")
        func viewDidLoad() {
            orig.viewDidLoad()
            
            NotificationCenter.default.addObserver(
                target,
                selector: #selector(dodoSetupMask),
                name: .didUpdateHeight,
                object: nil
            )
            
            cropFrame = CAGradientLayer()
            cropFrame.frame = target.view.bounds
            cropFrame.colors = [UIColor.white.cgColor, UIColor.clear.cgColor]
        }
        
        @Hook("viewDidAppear:")
        func viewDidAppear(_ animated: Bool) {
            orig.viewDidAppear(animated)
            guard !LocalState.shared.isLandscape else {
                target.view.layer.mask = nil
                return
            }
            
            dodoSetupMask()
        }
        
        @New("dodoSetupMask")
        @objc private func dodoSetupMask() {
            // The view has no size in viewDidLoad on iOS 18+, and an empty mask hides every notification.
            cropFrame.frame = target.view.bounds
            target.view.layer.mask = cropFrame
            
            let screenHeight = target.view.bounds.maxY
            let androBarHeight = PreferenceManager.shared.settings.dimensions.androBarHeight
            let startY: CGFloat = (LocalState.shared.dodoFrame.minY - androBarHeight - 50) / screenHeight
            let endY: CGFloat = (LocalState.shared.dodoFrame.minY - androBarHeight) / screenHeight
            
            cropFrame.startPoint = CGPoint(
                x: 0.5,
                y: startY
            )
            
            cropFrame.endPoint = CGPoint(
                x: 0.5,
                y: endY
            )
        }
    }
    
    private static func extraSpacerHeight(_ spacerHeight: CGFloat, in rootListView: UIView) -> CGFloat {
        // iOS rests the list one gap before the scroll distance, so a distance of one gap rests it at the top.
        max(0.0, rootListView.bounds.height - restingGap - spacerHeight)
    }
    
    private static var restingGap: CGFloat {
        // iOS 18 has a fixed gap of 10 here, which differs from its viewSpacing.
        guard #available(iOS 26.0, *) else { return 10.0 }
        return NCUNUIKitPrototypeDomain.rootSettings()?.listAnimationSettings?.viewSpacing ?? 0.0
    }
}
