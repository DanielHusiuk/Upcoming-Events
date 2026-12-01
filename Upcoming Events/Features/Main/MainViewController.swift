//
//  MainViewController.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit
import EventKit

final class MainViewController: UIViewController {
    
    private let viewModel: MainViewModel
    private let onSelectList: (EventList) -> Void
    private let mainView: MainView
    private var refreshTimer: Timer?
    private var loadTask: Task<Void, Never>?
    
    init(viewModel: MainViewModel, onSelectList: @escaping (EventList) -> Void) {
        self.viewModel = viewModel
        self.onSelectList = onSelectList
        mainView = MainView(customDate: viewModel.customDate)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = mainView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        bindView()
        observeCalendarChanges()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadEvents()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        loadTask?.cancel()
        stopTimer()
    }
    
    // MARK: - Setup
    
    private func setupNavigationBar() {
        navigationItem.titleView = CustomLabel(text: viewModel.list.rawValue, fontSize: 20, fontWeight: .semibold)
        if viewModel.list == .mine {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .add, target: self, action: #selector(addTapped)
            )
        } else {
            let importButton = UIBarButtonItem(
                image: UIImage(systemName: "square.and.arrow.down"), menu: makeImportMenu()
            )
            importButton.accessibilityLabel = "Import event"
            navigationItem.rightBarButtonItem = importButton
        }
        
        let menuButton = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal"), menu: makeScreenMenu()
        )
        menuButton.accessibilityLabel = "Event lists"
        navigationItem.leftBarButtonItem = menuButton
    }
    
    // MARK: - Actions
    
    private func makeScreenMenu() -> UIMenu {
        let actions = EventList.allCases.map { list in
            UIAction(title: list.rawValue, state: viewModel.list == list ? .on : .off) { [weak self] _ in
                guard let self, list != viewModel.list else { return }
                onSelectList(list)
            }
        }
        return UIMenu(children: actions)
    }
    
    private func bindView() {
        mainView.segmentedControl.onSelectionChanged = { [weak self] index in
            self?.select(EventRange.allCases[index])
        }
        
        mainView.calendarCard.onDateChanged = { [weak self] date in
            self?.viewModel.selectCustomDate(date)
            self?.loadEvents()
        }
        
        mainView.eventList.onShare = { [weak self] row in
            guard let self, let source = mainView.eventList.visibleCell(for: row.event.id) else { return }
            presentShareSheet(for: row, from: source)
        }
    }
    
    private func select(_ range: EventRange) {
        viewModel.select(range)
        mainView.updateSelectedRange(range)
        
        loadEvents()
    }
    
    private func observeCalendarChanges() {
        let center = NotificationCenter.default
        var notifications: [Notification.Name] = [
            .NSCalendarDayChanged,
            UIApplication.didBecomeActiveNotification, UIApplication.significantTimeChangeNotification
        ]
        if viewModel.list == .mine { notifications.append(.EKEventStoreChanged) }
        for name in notifications {
            center.addObserver(self, selector: #selector(reloadIfVisible), name: name, object: nil)
        }
        center.addObserver(
            self, selector: #selector(stopTimer), name: UIApplication.didEnterBackgroundNotification, object: nil
        )
    }
    
    @objc private func reloadIfVisible() {
        guard viewIfLoaded?.window != nil else { return }
        loadEvents()
    }
    
    @objc private func stopTimer() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
    
    private func loadEvents() {
        loadTask?.cancel()
        stopTimer()
        loadTask = Task { [weak self] in
            guard let self, !Task.isCancelled else { return }
            await viewModel.loadEvents()
            guard !Task.isCancelled else { return }
            refreshList()
        }
    }

    private func refreshList() {
        stopTimer()
        let now = Date()
        mainView.eventList.display(viewModel.sections(at: now), emptyMessage: viewModel.loadErrorMessage)
        
        let timer = Timer(fire: viewModel.nextUpdate(after: now), interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.refreshList()
            }
        }
        refreshTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }
    
    @objc private func addTapped() {
        let date = viewModel.defaultEventDate()
        
        guard date > Date() else {
            let alert = UIAlertController(
                title: "Choose a future time", message: "Select the new event’s date and time in Custom.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let controller = NewEventViewController(viewModel: NewEventViewModel(startDate: date)) { [weak self] event in
            try self?.viewModel.add(event)
            self?.refreshList()
        }
        let navigation = UINavigationController(rootViewController: controller)
        navigation.modalPresentationStyle = .pageSheet
        present(navigation, animated: true)
    }
    
    func saveImportedEvent(_ event: UpcomingEvent) throws {
        try viewModel.importEvent(event)
        refreshList()
    }
}
