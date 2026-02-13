//
//  ProfileImagePickerDemo.swift
//  ClubConnect
//
//  Created by Jacob Yoo on 9/26/24.
//

import SwiftUI

struct CameraView: View {
    
    @State var changeProfileImage = false
    @State var openCameraRoll = false
    @State var imageSelected = UIImage()
    
    @State var currentType = UIImagePickerController.SourceType.camera
    @State var bruh = "camera"
    
    var body: some View {
        VStack {
            ZStack(alignment: .bottomTrailing) {
                
                Button(action: {
                    if currentType == UIImagePickerController.SourceType.camera {
                        currentType = UIImagePickerController.SourceType.photoLibrary
                        bruh = "PhotosLibrary"
                    } else {
                        currentType = UIImagePickerController.SourceType.camera
                        bruh = "camera"
                    }
                    changeProfileImage = true
                    openCameraRoll = true
                    
                }, label: {
                    if changeProfileImage {
                        Image(uiImage: imageSelected)
                            .resizable()
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.crop.circle")
                            .resizable()
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    }
                })
                
                Image(systemName: "plus")
                    .frame(width: 30, height: 30)
                    .foregroundColor(.white)
                    .background(Color.gray)
                    .clipShape(/*@START_MENU_TOKEN@*/Circle()/*@END_MENU_TOKEN@*/)
                
            }
        }.sheet(isPresented: $openCameraRoll) {
            ProfileImagePicker(selectedImage: $imageSelected, sourceType: $currentType)
        }
    }
}

#Preview {
    CameraView()
}
