//
//  ClockTimelineSchedule.swift
//  Dodo
//
//  Created by Noah Little on 29/12/2026.
//

import SwiftUI

/// Updates every second, or every minute on the Always-On display. Stops while the lock screen is hidden.
struct ClockTimelineSchedule: TimelineSchedule {
    var isAlwaysOn = false
    var isPaused = false
    
    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnySequence<Date> {
        guard !isPaused else { return AnySequence([startDate]) }
        let interval: TimeInterval = isAlwaysOn || mode == .lowFrequency ? 60 : 1
        let start = (startDate.timeIntervalSinceReferenceDate / interval).rounded(.down) * interval
        return AnySequence(sequence(first: Date(timeIntervalSinceReferenceDate: start)) { $0 + interval })
    }
}

/// Gives its content the date to draw, and whether the Always-On display is active.
struct ClockTimelineView<Content: View>: View {
    @Environment(\.isVisibleLockScreen)
    private var isVisibleLockScreen
    
    @ObservedObject
    private var localState = LocalState.shared
    
    private let content: (_ date: Date, _ isAlwaysOn: Bool) -> Content
    
    init(@ViewBuilder content: @escaping (_ date: Date, _ isAlwaysOn: Bool) -> Content) {
        self.content = content
    }
    
    var body: some View {
        let alwaysOnDate = localState.alwaysOnDate
        let isAlwaysOn = alwaysOnDate != nil
        TimelineView(ClockTimelineSchedule(
            isAlwaysOn: isAlwaysOn,
            isPaused: !isVisibleLockScreen && !isAlwaysOn
        )) { context in
            content(alwaysOnDate ?? context.date, isAlwaysOn)
        }
    }
}
