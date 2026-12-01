//
//  NewEventViewController.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class NewEventViewController: UIViewController {

    private let form = NewEventView()
    private let viewModel: NewEventViewModel
    private let onAdd: (UpcomingEvent) throws -> Void

    init(viewModel: NewEventViewModel, onAdd: @escaping (UpcomingEvent) throws -> Void) {
        self.viewModel = viewModel
        self.onAdd = onAdd
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = form
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        bindForm()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        form.titleInput.becomeFirstResponder()
    }

    private func setupNavigationBar() {
        navigationItem.title = "New Event"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Add", style: .done, target: self, action: #selector(addTapped)
        )
        navigationItem.rightBarButtonItem?.isEnabled = viewModel.canAdd
    }

    private func bindForm() {
        form.titleInput.onTextChanged = { [weak self] title in
            guard let self else { return }
            viewModel.title = title
            navigationItem.rightBarButtonItem?.isEnabled = viewModel.canAdd
        }
        form.notesInput.onTextChanged = { [weak self] notes in
            self?.viewModel.notes = notes
        }
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func addTapped() {
        guard let event = viewModel.makeEvent() else { return }
        do {
            try onAdd(event)
            dismiss(animated: true)
        } catch {
            let alert = UIAlertController(title: "Couldn’t save event", message: error.localizedDescription,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}
