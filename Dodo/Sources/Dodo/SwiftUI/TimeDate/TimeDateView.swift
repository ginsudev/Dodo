//
//  TimeDateView.swift
//  
//
//  Created by Noah Little on 19/11/2022.
//

import SwiftUI

struct TimeDateView: View {
    @StateObject
    private var viewModel = ViewModel()
    
    var body: some View {
        ClockTimelineView { date, isAlwaysOn in
            VStack(
                alignment: .leading,
                spacing: 0.0
            ) {
                Text(viewModel.timeString(at: date, showsSeconds: !isAlwaysOn))
                    .foregroundColor(Color(viewModel.settings.colors.timeColor))
                    .dodoFont(size: viewModel.settings.appearance.timeFontSize)
                dateView(date: date)
                    .animation(.easeInOut)
            }
        }
        .disabled(viewModel.isDisplayingLocationName)
        .lineLimit(1)
        .onTapGesture {
            viewModel.onDidTapTime()
        }
    }
}

private extension TimeDateView {
    func dateView(date: Date) -> some View {
        HStack {
            if let imageName = viewModel.locationImageName {
                Image(systemName: imageName)
                    .opacity(0.4)
            }
            
            if viewModel.isDisplayingLocationName, let locationName = viewModel.locationName {
                Text(locationName)
                    .transition(.opacity.combined(with: .slide))
            } else {
                Text(viewModel.dateString(at: date))
                    .transition(.opacity.combined(with: .slide))
            }
        }
        .foregroundColor(Color(viewModel.settings.colors.dateColor))
        .dodoFont(size: viewModel.settings.appearance.dateFontSize)
    }
}
