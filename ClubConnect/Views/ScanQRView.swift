//
//  AttendanceView.swift
//  SBE-Internal
//
//  Created by Akshat Shenoi on 11/9/24.
//

import AVFoundation
import CoreImage.CIFilterBuiltins
import SwiftUI

struct ScanQRView: View {
    @EnvironmentObject var userVM: UserVM
    @State private var isShowingScanner = false
    @State private var scannedCode: String?
    @State private var isShowingAlert = false
    @State private var event: Event?

    var body: some View {
        VStack {
            Button("Scan QR Code") {
                isShowingScanner.toggle()
            }
            .sheet(isPresented: $isShowingScanner) {
                QRCodeScannerView(scannedCode: $scannedCode)
                    .onDisappear {
                        if var currentUser = userVM.currentUser {
                            currentUser.attendedEvents.append(scannedCode ?? "")
                            currentUser.points += 10
                            userVM.updateUserDatabase(updatedUser: currentUser)
                        }
                    }
            }
            .alert(isPresented: $isShowingAlert) {
                Alert(
                    title: Text("Attendance Complete"),
                    message: Text("Attendance for \(event?.name ?? "event") has been successfully recorded."),
                    dismissButton: .default(Text("Close"))
                )
            }
        }
        .onChange(of: scannedCode) {
            Task {
                event = try await EventViewModel.fetchEvent(scannedCode ?? "")
            }
            isShowingAlert.toggle()


        }

    }
}

struct QRCodeScannerView: UIViewControllerRepresentable {
    @Binding var scannedCode: String?

    func makeUIViewController(context: Context) -> ScannerViewController {
        let viewController = ScannerViewController()
        viewController.delegate = context.coordinator
        return viewController
    }

    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, ScannerViewControllerDelegate {
        var parent: QRCodeScannerView

        init(_ parent: QRCodeScannerView) {
            self.parent = parent
        }

        func didFindCode(_ code: String) {
            parent.scannedCode = code
        }
    }
}

class ScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    weak var delegate: ScannerViewControllerDelegate?
    var captureSession: AVCaptureSession?

    override func viewDidLoad() {
        super.viewDidLoad()
        let captureSession = AVCaptureSession()
        self.captureSession = captureSession

        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            print("No camera available.")
            return
        }

        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            if captureSession.canAddInput(videoInput) {
                captureSession.addInput(videoInput)
            } else {
                print("Unable to add video input.")
                return
            }
        } catch {
            print("Error setting up video input: \(error)")
            return
        }

        let metadataOutput = AVCaptureMetadataOutput()
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            print("Unable to add metadata output.")
            return
        }

        let previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)

        captureSession.startRunning()
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
           let stringValue = metadataObject.stringValue {
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.didFindCode(stringValue)
            captureSession?.stopRunning()
            dismiss(animated: true)
        }
    }
}

protocol ScannerViewControllerDelegate: AnyObject {
    func didFindCode(_ code: String)
}
