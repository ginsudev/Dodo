//
//  WeatherView.ViewModel.swift
//  
//
//  Created by Noah Little on 22/11/2022.
//

import Foundation
import GSWeather
import Combine

// MARK: - Internal

extension WeatherView {
    final class ViewModel: ObservableObject {
        @Published
        private var weather: GSWWeather?
        
        @Published
        private var unit: UnitTemperature
        
        private var bag: Set<AnyCancellable> = []
        private let center = GSWWeatherCenter.shared
        private let settings = PreferenceManager.shared.settings.weather
        
        var weatherString: String? {
            guard let weather else { return nil }
            let current = [weather.locationName, string(from: weather.temperature)]
                .compactMap { $0 }
                .joined(separator: " | ")
            guard settings.isVisibleHighLow else { return current }
            let highLow = Copy.Weather.highLow(string(from: weather.high), string(from: weather.low))
            return "\(current) \(highLow)"
        }
        
        var sunriseString: String? {
            sunString(from: weather?.sunrise)
        }
        
        var sunsetString: String? {
            sunString(from: weather?.sunset)
        }
        
        init() {
            weather = center.currentWeather
            unit = center.preferredUnit
            
            if settings.tapAction == .celsiusToFahrenheit,
               let isDisplayingCelsius = PreferenceManager.shared.defaults.object(forKey: Keys.isDisplayingCelsius) as? Bool {
                unit = isDisplayingCelsius ? .celsius : .fahrenheit
            }
            
            subscribe()
            updateAutomatically()
        }
        
        func onTapWeather() {
            switch settings.tapAction {
            case .celsiusToFahrenheit:
                unit = unit == .celsius ? .fahrenheit : .celsius
                PreferenceManager.shared.defaults.set(unit == .celsius, forKey: Keys.isDisplayingCelsius)
                HapticManager.playHaptic(withIntensity: .success)
            case .refresh:
                center.updateWeather()
                HapticManager.playHaptic(withIntensity: .success)
            case .none:
                break
            }
        }
        
        func openWeatherApp() {
            AppsManager.shared.open(app: .defined(.weather))
            HapticManager.playHaptic(withIntensity: .custom(.medium))
        }
    }
}

// MARK: - Private

private extension WeatherView.ViewModel {
    func subscribe() {
        NotificationCenter.default.publisher(for: .GSWWeatherDidChange)
            .sink { [weak self] _ in self?.showLatest() }
            .store(in: &bag)
        
        // The screen turned on or off
        NotificationCenter.default.publisher(for: .refreshOnceContent)
            .filter { _ in !LocalState.shared.isScreenOff }
            .sink { [weak self] _ in
                self?.showLatest()
                self?.updateAutomatically()
            }
            .store(in: &bag)
    }
    
    func showLatest() {
        weather = center.currentWeather
        
        // The unit may have been changed in the Weather app. Keep it if it's chosen by tapping.
        if settings.tapAction != .celsiusToFahrenheit {
            unit = center.preferredUnit
        }
    }
    
    func updateAutomatically() {
        guard settings.isActiveWeatherAutomaticRefresh else { return }
        center.updateWeather()
    }
    
    func string(from temperature: Measurement<UnitTemperature>) -> String {
        "\(Int(temperature.converted(to: unit).value.rounded()))\(unit.symbol)"
    }
    
    func sunString(from date: Date?) -> String? {
        guard settings.isVisibleSunriseSunset, let date else { return nil }
        return Formatters.time.string(from: date)
    }
}
