//
//  AttendanceView.swift
//  SBE-Internal
//
//  Created by Akshat Shenoi on 11/9/24.
//

import AVFoundation
import CoreImage.CIFilterBuiltins
import SwiftUI

struct AttendanceView: View {
    let event: Event
    let context = CIContext()
    let filter = CIFilter.qrCodeGenerator()
    @State private var isShowingScanner = false
    @State private var scannedCode: String?
    @State private var events: [Event] = []

    var body: some View {
        VStack {
            Image(uiImage: generateQRCode(from: "\(event.uid)"))
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 250, height: 250)
                .cornerRadius(15)
        }
    }


    func generateQRCode(from string: String) -> UIImage {
        guard let data = string.data(using: .utf8) else {
            return UIImage(systemName: "xmark.circle") ?? UIImage()
        }

        filter.message = data

        if let outputImage = filter.outputImage,
           let cgImage = context.createCGImage(outputImage, from: outputImage.extent) {
            return UIImage(cgImage: cgImage)
        }

        return UIImage(systemName: "xmark.circle") ?? UIImage()
    }
}
