import SwiftUI
import SDWebImage
import SDWebImageSwiftUI
import PhotosUI

struct ProfileView: View {
    @State var editingNickname: Bool = false
    @State var editingPassword: Bool = false
    @State var editFirst: String = ""
    @State var editLast: String = ""
    @EnvironmentObject var userVM : UserVM

    @State var currentPasswordInput: String = ""
    @State var error: String = ""
    @State var newPassword: String = ""
    @State var confirmNewPassword: String = ""
    @State var isError: Bool = false
    @State private var signOutNavigationLinkActive: Bool = false
    @State private var selectedImage: UIImage?
    @State private var isImagePickerPresented = false


    var body: some View {
        NavigationStack {
            VStack {
                ZStack {
                    if (userVM.currentUser?.profileImage != nil) {
                        WebImage(url: URL(string: userVM.currentUser!.profileImage))
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 150, height: 150)
                            .clipShape(Circle())
                            .padding()
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 150, height: 150)
                            .clipShape(Circle())
                            .padding()
                    }
                    
                    Button(action: {
                        isImagePickerPresented = true
                    }) {
                        Image(systemName: "pencil.circle.fill")
                            .foregroundColor(Color(red: 230/255, green: 70/255, blue: 135/255))
                            .background(.white, in: Circle())
                            .font(.system(size: 30))
                    }
                    .offset(x: 50, y: 50)
                }
                .sheet(isPresented: $isImagePickerPresented) {
                    ImagePicker(image: $selectedImage)
                }

                Text("\(userVM.currentUser?.firstName ?? "") \(userVM.currentUser?.lastName ?? "")")
                    .font(.largeTitle)
                    .bold()
                
                Text("\(userVM.currentUser?.email ?? "")")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
                Spacer()
                
                // Edit Nickname Button
                Button {
                    editingNickname = true
                } label: {
                    Text("Edit Nickname")
                        .font(.callout)
                        .bold()
                        .padding(10)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .background(Color(red: 242/255, green: 242/255, blue: 247/255, opacity: 255/255))
                .cornerRadius(15)
                .sheet(isPresented: $editingNickname) {
                    NavigationView {
                        VStack(spacing: 25) {
                            if let user = userVM.currentUser {
                                WebImage(url: URL(string: user.profileImage))
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 150, height: 150)
                                    .clipShape(Circle())
                                    .padding()
                                
                                TextField("Enter New First Name", text: $editFirst)
                                    .padding()
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .foregroundStyle(.textPrimary)
                                    .background(.backgroundTextfield)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                                TextField("Enter New Last Name", text: $editLast)
                                    .padding()
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .foregroundStyle(.textPrimary)
                                    .background(.backgroundTextfield)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                                Spacer()
                                    .navigationBarTitle("Edit Profile", displayMode: .inline)
                                    .navigationBarItems(trailing: Button("Done") {
                                        Task {
                                            await userVM.editNickName(firstName: editFirst, lastName: editLast)
                                            editingNickname = false
                                            editFirst = ""
                                            editLast = ""
                                        }
                                    })
                            }
                        }
                    }
                }
                
                // Change Password Button
                Button {
                    editingPassword = true
                } label: {
                    Text("Change Password")
                        .font(.callout)
                        .bold()
                        .padding(10)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .background(Color(red: 242/255, green: 242/255, blue: 247/255, opacity: 255/255))
                .cornerRadius(15)
                .sheet(isPresented: $editingPassword) {
                    NavigationView {
                        VStack(spacing: 25) {
                            if let user = userVM.currentUser {
                                WebImage(url: URL(string: user.profileImage))
                                    .resizable()
                                    .frame(width: 150, height: 150)
                                    .clipShape(Circle())
                                
                                TextField("Enter Current Password", text: $currentPasswordInput)
                                    .padding()
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .foregroundStyle(.textPrimary)
                                    .background(.backgroundTextfield)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                                TextField("Enter New Password", text: $newPassword)
                                    .padding()
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .foregroundStyle(.textPrimary)
                                    .background(.backgroundTextfield)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                                Spacer()
                                    .navigationBarTitle("Edit Password", displayMode: .inline)
                                    .navigationBarItems(trailing: Button("Done") {
                                        Task {
                                            //TODO: Finish editPassword() method in UserVM
                                            await userVM.editPassword(currentPassword: currentPasswordInput, newPassword: newPassword)
                                            editingPassword = false
                                            currentPasswordInput = ""
                                            newPassword = ""
                                        }
                                    })
                            }
                        }
                    }
                }
                
                // Sign Out Button
                ZStack {
                    NavigationLink(destination: SignupView(), isActive: $signOutNavigationLinkActive) {
//                        EmptyView()
                    }
                    Button {
                        userVM.signOut()
                        signOutNavigationLinkActive = true
                        userVM.isLoggedIn = false
                    } label: {
                        Text("Sign Out")
                            .font(.callout)
                            .bold()
                            .padding(10)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .background(Color(red: 242/255, green: 242/255, blue: 247/255, opacity: 255/255))
                            .cornerRadius(15)
                    }

                }
                
                // Delete Account Button
                NavigationLink(destination: SignupView()) {
                    Text("Delete Account")
                        .font(.callout)
                        .bold()
                        .padding(10)
                        .foregroundStyle(.red)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .background(Color(red: 242/255, green: 242/255, blue: 247/255, opacity: 255/255))
                        .cornerRadius(15)
                }
                .onTapGesture {
                    userVM.deleteUserAccount()
                }
                .alert(isPresented: $userVM.hasError) {
                    userVM.hasError = false
                    return Alert(title: Text("Error"),
                                 message: Text(userVM.errorMessage),
                                 dismissButton: .default(Text("OK")) {
                                    userVM.errorMessage = ""
                                 })
                }
            }
            .padding()
            .onAppear {
                print(userVM.currentUser?.firstName ?? "NO NAME")
            }
            .onChange(of: selectedImage) { newImage in
                if let image = newImage {
                    userVM.editImage(firstName: userVM.currentUser?.firstName ?? "",
                                     lastName: userVM.currentUser?.lastName ?? "",
                                     email: userVM.currentUser?.email ?? "",
                                     image: image)
                }
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: UIViewControllerRepresentableContext<ImagePicker>) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()

            guard let provider = results.first?.itemProvider else { return }

            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                    }
                }
            }
        }
    }
}


#Preview {
    ProfileView()
        .environmentObject(UserVM())
}
