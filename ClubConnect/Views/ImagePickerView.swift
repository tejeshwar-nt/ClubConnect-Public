//
//  ImagePickerView.swift
//  ClubConnect
//
//  Created by Sameer Arora on 9/25/24.
//

import SwiftUI

struct ImagePickerView: View {
    @EnvironmentObject var userVM : UserVM
    let first_name : String
    let last_name: String
    let email: String
    var navigate = false
    
    @State var openCameraRoll = false
    @State var imageSelected = UIImage()
    @State var currentType: UIImagePickerController.SourceType = .camera
    @State var selected : Bool = false
    
    var body: some View {
        NavigationStack {
            HStack(alignment: .center) {
                Spacer()
                VStack(spacing: 20) {
                    
                    Text("Add a profile picture:")
                        .multilineTextAlignment(.center)
                        .lineLimit(5)
                        .font(.callout)
                    
                    if imageSelected == UIImage() {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 100, height: 100)
                            .foregroundColor(.gray)
                            .padding(0)
                    } else {
                        Image(uiImage: imageSelected)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    }
                    
                    
                    HStack {
                        if !selected {
                            Button(action: {
                                currentType = .photoLibrary
                                openCameraRoll = true
                                //TODO: Go To Next View
                            }, label: {
                                Text("Upload")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(.white)
                                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    .cornerRadius(50)
                            })
                        } else {
                            Button(action: {
                                currentType = .photoLibrary
                                openCameraRoll = true
                                //TODO: Go To Next View
                            }, label: {
                                Text("Edit")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(.black)
                                    .background(Color.secondary)
                                    .cornerRadius(50)
                            })
                        }
                        
                        Button(action: {
                            //TODO: Go To Next View
                            currentType = .camera
                            openCameraRoll = true
                        }, label: {
                            Image(systemName: "camera")})
                        .frame(width: 50, height: 50)
                        .overlay(
                            Circle()
                                .stroke(Color(red: 230/255, green: 70/255, blue: 135/255), lineWidth: 4)
                        )
                        
                    }
                    
                    if selected {
                        ZStack {
                            Button(action: {
                                userVM.uploadImage(firstName: first_name, lastName: last_name, email: email, image: imageSelected)
                            }) {
                                Text("Continue")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(.white)
                                    .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    .cornerRadius(50)
                            }
                            
                            NavigationLink {
                                ContentView()
                            } label: {
                                EmptyView()
                            }
                        }
                        
                    }
                    ZStack {
                        Button(action: {
                            // TODO: Edit this to save the selected image into firestore
                            userVM.uploadImage(firstName: first_name, lastName: last_name, email: email, image: imageSelected)
                        }) {
                            Text("Skip this step")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                        }
                        
                        NavigationLink {
                            ContentView()
                        } label: {
                            EmptyView()
                        }
                    }

                }
                .frame(maxHeight: .infinity)
                Spacer()
            }
            .frame(maxHeight: .infinity)
            
            .navigationBarBackButtonHidden(true)
        }
        .padding()
        .sheet(isPresented: $openCameraRoll) {
            ProfileImagePicker(selectedImage: $imageSelected, sourceType: $currentType)
        }
        .onChange(of: imageSelected) { image in
            if imageSelected != UIImage() {
                selected = true
            }
        }
    }
    
}

//private struct finalSetUpView: View {
//    @EnvironmentObject var userVM : UserVM
//    let first_name : String
//    let last_name: String
//    let email: String
//    var body: some View {
//        NavigationStack {
//            VStack {
//                Text("Your acccount has been created! Welcome to ClubConnect!")
//                    .font(.headline)
//                    .padding()
//                
//                NavigationLink {
//                    CalendarView()
//                } label: {
//                    Text("Let's Get Started!")
//                        .font(.callout)
//                        .bold()
//                }
//            }
//            .onAppear {
//                userVM.createDocument(firstName: first_name, lastName: last_name, image: "", email: email)
//            }
//            .navigationBarBackButtonHidden(true)
//        }
//    }
//}


//#Preview {
//    ImagePickerView()
//        .environmentObject(UserVM())
//}
