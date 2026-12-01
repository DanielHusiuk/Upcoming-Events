//
//  EventQRCode.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 30.11.2026.
//

import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation

enum EventQRCode {
    static func image(for code: String) -> CGImage? {
        guard code.utf8.count <= 2_331 else { return nil }
        
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(code.utf8)
        filter.correctionLevel = "M"
        
        guard let output = filter.outputImage else { return nil }
        return output.cgImage ?? CIContext().createCGImage(output, from: output.extent)
    }
}
