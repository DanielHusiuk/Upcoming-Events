//
//  SharingMainViewController.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 30.11.2026.
//

import AVFoundation
import CodeScanner
import SwiftUI
import UIKit

extension MainViewController {
    
    func presentShareSheet(for row: EventRow, from source: UIView) {
        do {
            let code = try EventShareCode.encode(row.event)
            let message = row.shareText + "\n\n" + code
            let qrActivity = EventQRCodeActivity(code: code, title: row.event.title)
            let sheet = UIActivityViewController(activityItems: [message], applicationActivities: [qrActivity])
            
            if #available(iOS 26.0, *) {
                sheet.preferredTransition = .zoom { [weak source] _ in source }
            }
            sheet.popoverPresentationController?.sourceView = source
            sheet.popoverPresentationController?.sourceRect = source.bounds
            present(sheet, animated: true)
        } catch {
            showMessage("Couldn’t share event", error.localizedDescription)
        }
    }

    func makeImportMenu() -> UIMenu {
        UIMenu(children: [
            UIAction(title: "Scan QR Code", image: UIImage(systemName: "qrcode.viewfinder")) { [weak self] _ in
                self?.showScanner()
            },
            UIAction(title: "Paste Event Code", image: UIImage(systemName: "doc.on.clipboard")) { [weak self] _ in
                self?.showCodeInput()
            }
        ])
    }

    private func showCodeInput() {
        let alert = UIAlertController(title: "Paste Event Code", message: nil, preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "Event code or shared message"
            field.autocapitalizationType = .none
            field.autocorrectionType = .no
            field.spellCheckingType = .no
            field.smartInsertDeleteType = .no
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Continue", style: .default) { [weak self, weak alert] _ in
            self?.previewImport(alert?.textFields?.first?.text ?? "")
        })
        present(alert, animated: true)
    }

    private func showScanner() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        guard status != .restricted, status != .denied else {
            showCameraAccessMessage()
            return
        }
        
        let scanner = CodeScannerView(codeTypes: [.qr], requiresPhotoOutput: false) { [weak self] result in
            guard let self else { return }
            dismiss(animated: true) { [weak self] in
                switch result {
                case .success(let scan):
                    self?.previewImport(scan.string)
                case .failure(.permissionDenied):
                    self?.showCameraAccessMessage()
                case .failure:
                    self?.showMessage("Camera unavailable", "You can also import this event using Paste Event Code.")
                }
            }
        }
        
        let controller = UIHostingController(rootView: scanner)
        controller.title = "Scan QR Code"
        controller.navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(closeScanner)
        )
        present(UINavigationController(rootViewController: controller), animated: true)
    }

    private func showCameraAccessMessage() {
        showMessage("Camera unavailable", "Check camera access in Settings or paste the event code.")
    }

    @objc private func closeScanner() {
        dismiss(animated: true)
    }

    private func previewImport(_ text: String) {
        do {
            let event = try EventShareCode.decode(text)
            guard event.endDate > Date() else { throw EventImportError.ended }
            
            let formatter = DateIntervalFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            
            let dates = formatter.string(from: event.startDate, to: event.endDate)
            let message = [event.title, dates, event.notes].filter { !$0.isEmpty }.joined(separator: "\n\n")
            let alert = UIAlertController(title: "Save to Shared Events?", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
                do {
                    try self?.saveImportedEvent(event)
                } catch {
                    self?.showMessage("Couldn’t save event", error.localizedDescription)
                }
            })
            present(alert, animated: true)
        } catch {
            showMessage("Couldn’t import event", error.localizedDescription)
        }
    }

    private func showMessage(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
