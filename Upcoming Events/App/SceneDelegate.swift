//
//  SceneDelegate.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var screens: [EventList: MainViewController] = [:]

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions
    ) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let store = LocalEventStore()
        let calendarService = CalendarService()
        let navigationController = UINavigationController()
        
        for list in EventList.allCases {
            let viewModel = MainViewModel(list: list, calendarService: calendarService, store: store)
            screens[list] = MainViewController(viewModel: viewModel) { [weak self] selection in
                self?.show(selection)
            }
        }
        if let main = screens[.mine] {
            navigationController.setViewControllers([main], animated: false)
        }
        
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.tintColor = .customPurple
        self.window = window
        window.makeKeyAndVisible()
    }

    private func show(_ list: EventList) {
        guard let screen = screens[list], let navigation = window?.rootViewController as? UINavigationController
        else { return }
        navigation.setViewControllers([screen], animated: false)
    }
}
