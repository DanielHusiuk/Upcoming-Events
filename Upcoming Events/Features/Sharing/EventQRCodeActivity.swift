//
//  EventQRCodeActivity.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 30.11.2026.
//

import SwiftUI
import UIKit

final class EventQRCodeActivity: UIActivity {
    private let code: String
    private let eventTitle: String

    init(code: String, title: String) {
        self.code = code
        eventTitle = title
        super.init()
    }

    override var activityType: UIActivity.ActivityType? { .init("com.danielhusiuk.Upcoming-Events.showQR") }
    override var activityTitle: String? { "Show QR Code" }
    override var activityImage: UIImage? { UIImage(systemName: "qrcode") }
    override func canPerform(withActivityItems activityItems: [Any]) -> Bool { true }

    override var activityViewController: UIViewController? {
        let image = EventQRCode.image(for: code)
        
        let content = VStack(spacing: 20) {
            if let image {
                let side = CGFloat(image.width + 8)
                GeometryReader { frame in
                    let module = min(frame.size.width, frame.size.height) / side
                    Image(uiImage: UIImage(cgImage: image)).interpolation(.none).resizable().scaledToFit()
                        .padding(4 * module)
                        .background(Color.white)
                        .accessibilityHidden(true)
                }
                .aspectRatio(1, contentMode: .fit)
                
                Text("In Shared Events, choose Scan QR Code and point the camera here.")
            } else {
                Text("Unexpected Error. Try again")
            }
        }
        .multilineTextAlignment(.center)
        .padding(24)
        
        let controller = UIHostingController(rootView: content)
        controller.title = eventTitle
        controller.navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .done, primaryAction: UIAction { [weak self] _ in self?.activityDidFinish(true) }
        )
        return UINavigationController(rootViewController: controller)
    }
}
