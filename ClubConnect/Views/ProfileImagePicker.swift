//
//  ProfileImagePicker.swift
//  ClubConnect
//
//  Created by Jacob Yoo on 9/24/24.
//

import SwiftUI
import UIKit

struct ProfileImagePicker: UIViewControllerRepresentable {
    
    // Binds to the selected image
    @Binding var selectedImage: UIImage
    
    // Accesses the presentationMode for toggling the sheet
    @Environment(\.presentationMode) private var presentationMode
    
    // Changes mode between .camera and .photoLibrary
    @Binding var sourceType: UIImagePickerController.SourceType
    
    // Creates the UIKit component
    func makeUIViewController(context: UIViewControllerRepresentableContext<ProfileImagePicker>) -> UIImagePickerController {
        
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = true
        imagePicker.sourceType = sourceType
        
        // Delegates the UIImagePickerController's actions to the ProfileImagePickerCoordinator
        imagePicker.delegate = context.coordinator
        
        return imagePicker
        
    }
    
    // This is what context.coordinator calls
    func makeCoordinator() -> ProfileImagePickerCoordinator {
        ProfileImagePickerCoordinator(self)
    }
    
    // Updates the UIKit component when SwiftUI updates, but there is nothing that needs to be updated
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    // The coordinator that communicates the UIKit delegate actions to SwiftUI variables on ProfileImagePicker
    final class ProfileImagePickerCoordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        
        // Takes in ProfileImagePicker for access to SwiftUI variables
        var profileImagePicker: ProfileImagePicker
        init(_ profileImagePicker: ProfileImagePicker) {
            self.profileImagePicker = profileImagePicker
        }
        
        // Specifies action when the UIImagePickerController selects an image
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            
            // Sets the selected image as the binding variable for SwiftUI
            if let image = info[UIImagePickerController.InfoKey.editedImage] as? UIImage {
                profileImagePicker.selectedImage = image
            }

            // Closes the sheets after the user selects an image
            profileImagePicker.presentationMode.wrappedValue.dismiss()
        }
    }
}
