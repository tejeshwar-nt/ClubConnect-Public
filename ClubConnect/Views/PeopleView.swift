//
//  PeopleView.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 10/24/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct PeopleView: View {
    @State private var selection: Bool = false
    @State private var enterGroup: Bool = false
    @State private var editing: Bool = false
    @State private var addMember: Bool = false
    @State private var removeMember: Bool = false
    @State private var showPoints: Bool = false
    @StateObject private var viewModel = PeopleVM()
    @State private var users: [User] = []
    @State private var selectedUsers: [String] = []
    @State private var groups: [Groups] = []
    @EnvironmentObject var userVM : UserVM
    @State private var isShowing = false
    @State private var groupName = ""
    @State private var memberToRemoveID = ""
    @State private var editingGroup: Groups = Groups(id: "", clubName: "", name: "", members: [], isAdminGroup: false)
    var body: some View {
        NavigationStack {
            if enterGroup {
                VStack {
                    HStack {
                        Button {
                            enterGroup.toggle()
                            editingGroup = Groups(id: "", clubName: "", name: "", members: [], isAdminGroup: false)
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                        Spacer()
                        Text(editingGroup.name)
                            .bold()
                        Spacer()
                        if(userVM.currentUser?.adminRole == true) {
                            Button {
                                showPoints.toggle();
                            } label: {
                                Image(systemName: "medal")
                            }
                            Button {
                                addMember = true;
                            } label: {
                                Image(systemName: "person.badge.plus")
                            }
                        }


                    }
                    .padding(.horizontal, 20)
                    .fullScreenCover(isPresented: $addMember) {
                        AddMembersView(addMember: $addMember, selectedUsers: selectedUsers, editingGroup: editingGroup, viewModel: viewModel, users: $users, groups: $groups)
                    }
                    .sheet(isPresented: $removeMember) {
                        VStack() {
                            Spacer()
                            HStack {
                                Text("Remove Group Member")
                                    .bold()

                                Spacer()
                                Button {
                                    viewModel.removeMember(groupName: groupName, memberID: memberToRemoveID)
                                    Task {
                                        await fetchGroups()
                                        await fetchUsers()
                                    }
                                    memberToRemoveID = ""
                                    removeMember.toggle()
                                } label: {
                                    Text("Remove")
                                        .bold()
                                        .tint(Color.red)
                                }
                            }
                            .padding(.top, 20)
                            .padding(.horizontal, 25)
                        }
                        .padding()
                        .presentationDetents([.height(50)])
                    }
                    HStack {
                        List {
                            Section(header: Text("Members")) {
                                ForEach(getUsersInGroup(name: editingGroup.name)) { user in
                                    Button {

                                    } label: {
                                        UserRowView(user: user, title: "", showPoints: showPoints)
                                    }
                                    .contentShape(Rectangle())
                                    .simultaneousGesture(
                                        LongPressGesture()
                                            .onEnded {_ in
                                                if userVM.currentUser?.adminRole == true {
                                                    memberToRemoveID = user.id
                                                    removeMember.toggle()
                                                }
                                            }
                                    )
                                    .tint(.black)
                                }
                            }
                        }
                    }
                }
            } else {
                VStack {
                    HStack {
                        ZStack {
                            // Background capsule for the slider
                            Capsule()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 150, height: 42)

                            // Moving capsule to indicate selection
                            HStack {
                                if selection {
                                    Spacer()
                                }
                                Capsule()
                                    .fill(Color(red: 230/255, green: 70/255, blue: 135/255))
                                    .frame(width: selection ? 95 : 60, height: 42)
                                if !selection {
                                    Spacer()
                                }
                            }
                            .animation(.easeInOut(duration: 0.3), value: selection)

                            // Text labels for each option
                            HStack {
                                if selection {
                                    Text("All")
                                        .foregroundColor(.black)
                                    Spacer()
                                    Text("Groups")
                                        .foregroundColor(.white)
                                } else {
                                    Text("All")
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("Groups")
                                        .foregroundColor(.black)
                                }
                            }
                            .animation(.easeInOut(duration: 0.3), value: selection)
                            .padding(.horizontal, 20)
                        }
                        .onTapGesture {
                            selection.toggle()
                        }
                        .frame(width: 150)
                        Spacer()
                        if selection {
                            if(userVM.currentUser?.adminRole == true) {
                                Button {
                                    isShowing = true
                                } label: {
                                    Image(systemName: "plus.viewfinder")
                                }
                            }
                        } else {
                            if(userVM.currentUser?.adminRole == true) {
                                Button {
                                    showPoints.toggle()
                                } label: {
                                    Image(systemName: "medal")
                                }
                            }
                            Button {
                                //implement search functionality
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }

                            Button {
                                //implement filter functionality
                            } label: {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                            }
                        }

                    }
                    .padding(.horizontal, 20)
                    if selection {
                        HStack {
                            List {
                                Section(header: Text("Groups")) {
                                    ForEach(groups) { group in
                                        Button {
                                            editingGroup = group
                                            groupName = group.name
                                            enterGroup.toggle()
                                        } label: {
                                        GroupRowView(title: group.name, members: getUsersInGroup(name: group.name))
                                        }
                                        .contentShape(Rectangle())
                                        .simultaneousGesture(
                                            LongPressGesture()
                                                .onEnded {_ in
                                                    if(userVM.currentUser?.adminRole == true) {
                                                        editingGroup = group
                                                        groupName = group.name
                                                        editing.toggle()
                                                    }
                                                }
                                        )
                                        .tint(.black)
                                    }
                                }
                            }
                        }
                    } else {
                        List {
                            Section(header: Text("Officers")) {
                                ForEach(users) { user in
                                    if (user.adminRole) {
                                        UserRowView(user: user, title: "", showPoints: showPoints)
                                    }
                                }
                            }

                            Section(header: Text("Members")) {
                                ForEach(users) { user in
                                    if (!user.adminRole) {
                                        UserRowView(user: user, title: "", showPoints: showPoints)
                                    }
                                }
                            }
                        }
                    }
                }
                .onAppear {
                    Task {
                        await fetchUsers()
                        await fetchGroups()
                    }
                }
                .sheet(isPresented: $isShowing) {
                    // Pop-up content
                    VStack() {
                        Spacer()
                        HStack {
                            Text("Add Group")
                                .bold()
                                .padding(.top, 20)
                                .padding(.leading, 25)
                            Spacer()
                        }

                        TextField("Group Name", text: $groupName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal, 20)


                        Button("Save") {
                            viewModel.addGroup(groupName: groupName)
                            Task {
                                await fetchGroups()
                            }
                            isShowing = false
                        }
                        .disabled(groupName == "")
                        .frame(height: 10)
                        .padding()
                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                        .foregroundColor(.white)
                        .cornerRadius(25)
                    }
                    .padding()
                    .presentationDetents([.height(150)])
                }
                .sheet(isPresented: $editing) {
                    VStack() {
                        Spacer()
                        HStack {
                            Text("Edit Group")
                                .bold()

                            Spacer()
                            if(!editingGroup.isAdminGroup) {
                                Button {
                                    viewModel.deleteGroup(group: editingGroup, members: getUsersInGroup(name: editingGroup.name))
                                    Task {
                                        await fetchGroups()
                                        await fetchUsers()
                                    }
                                    editing = false
                                    groupName = ""
                                } label: {
                                    Text("Delete")
                                        .bold()
                                        .tint(Color.red)
                                }
                            }
                        }
                        .padding(.top, 20)
                        .padding(.horizontal, 25)

                        TextField("Group Name", text: $groupName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal, 20)


                        Button("Save") {
                            viewModel.editGroup(group: editingGroup, newName: groupName, members: getUsersInGroup(name: editingGroup.name))
                            Task {
                                await fetchGroups()
                                await fetchUsers()
                            }
                            groupName = ""
                            editing = false
                        }
                        .disabled(groupName == "")
                        .frame(height: 10)
                        .padding()
                        .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                        .foregroundColor(.white)
                        .cornerRadius(25)
                    }
                    .padding()
                    .presentationDetents([.height(150)])
                }
                .onDisappear {
                    editing = false
                    groupName = ""
                }

            }
        }
    }

    private func fetchUsers() async {
        do {
            let fetchedUsers = try await viewModel.getUsers()
            users = fetchedUsers
        } catch {
            print("Failed to fetch users: \(error)")
            users = []  // Handle errors or provide a fallback
        }
    }
    private func fetchGroups() async {
        do {
            let fetchedGroups = try await viewModel.getGroups()
            groups = fetchedGroups
        } catch {
            print("Failed to fetch groups: \(error)")
            groups = []  // Handle errors or provide a fallback
        }
    }
    private func getUsersInGroup(name: String) -> [User] {
        return users.filter { user in
            user.groups.contains(name)
        }
    }
    private func getUsersNotInGroup(name: String) -> [User] {
        return users.filter { user in
            !user.groups.contains(name)
        }
    }
}

struct AddMembersView: View {
    @Binding var addMember: Bool
    @State var selectedUsers: [String]
    var editingGroup: Groups
    var viewModel: PeopleVM  // Assuming there's a ViewModel type handling business logic
    @Binding var users: [User]
    @Binding var groups: [Groups]
    
    @Environment(\.dismiss) private var dismiss
    
    var body : some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Add Members")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(.top, 20)
                    .padding(.horizontal, 25)
                Spacer()
                Button {
                    dismiss()

                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                        .padding(.top, 20)
                        .padding(.horizontal, 25)
                }
            }
            ScrollView {
                VStack(spacing: 5) {
                    ForEach(getUsersNotInGroup(name: editingGroup.name),  id: \.id) {user in
                        HStack {
                            if user.profileImage != "" {
                                WebImage(url: URL(string: user.profileImage))
                                    .resizable()
                                    .background(Color.gray)
                                    .clipShape(Circle())
                                    .frame(width: 50, height: 50)
                                    .padding(10)
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .foregroundStyle(.gray)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .frame(width: 50, height: 50)
                                    .padding(10)
                            }
                            
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.callout)
                                .bold()
                                .padding(.trailing)
                                .padding(.trailing)
                                .padding(.vertical)
                            Spacer()
//                                            if selectedUsers.contains(user.id) {
//                                                Image(systemName: "checkmark")
//                                                    .foregroundColor(.blue)
//                                            }
                        }
                        .background(selectedUsers.contains(user.id) ? Color(red: 230/255, green: 70/255, blue: 135/255) : Color(red: 0.9607843137254902, green: 0.9607843137254902, blue: 0.9607843137254902))
                        .animation(.easeInOut, value: selectedUsers)
                        .cornerRadius(20)
                        .shadow(radius: 4)
                        .contentShape(Rectangle())
                        .padding(.bottom)
                        .onTapGesture {
                            if let index = selectedUsers.firstIndex(of: user.id) {
                                // Remove the user if they're already in the selected list
                                selectedUsers.remove(at: index)
                            } else {
                                // Otherwise, add the user
                                selectedUsers.append(user.id)
                            }
                            print(selectedUsers)
                        }
                    }
                    .onAppear {
                        print(getUsersInGroup(name: editingGroup.name))
                    }
                }
                .padding(.horizontal, 25)

            }
//                            .frame(maxHeight: UIScreen.main.bounds.height * 0.5)
//                            .border(Color.red, width: 1)
            Spacer()
            HStack {
                Spacer()
                
                Button(action: {
                    viewModel.addUsersToGroup(groupName: editingGroup.name, users: selectedUsers, isAdminGroup: editingGroup.isAdminGroup)
                    selectedUsers = []
                    Task {
                        await fetchUsers()
                        await fetchGroups()
                    }
                    addMember = false
                }) {
                    Text("Save")
                        .padding()
                        .font(.body)
                        .bold()
                }
                .padding(.horizontal, 25)
                .frame(maxWidth: .infinity)
                .background(Color(red: 230/255, green: 70/255, blue: 135/255))
                .foregroundColor(.white)
                .cornerRadius(20)
                Spacer()
            }
            .padding(.bottom, 30)

        }
        .background {
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(red: 200/255, green: 240/255, blue: 255/255), location: 0.25), // First color at 25%
                    .init(color: .white, location: 0.90) // Second color starting from 25%
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)
        }
    }
    
    private func fetchUsers() async {
        do {
            let fetchedUsers = try await viewModel.getUsers()
            users = fetchedUsers
        } catch {
            print("Failed to fetch users: \(error)")
            users = []  // Handle errors or provide a fallback
        }
    }
    private func fetchGroups() async {
        do {
            let fetchedGroups = try await viewModel.getGroups()
            groups = fetchedGroups
        } catch {
            print("Failed to fetch groups: \(error)")
            groups = []  // Handle errors or provide a fallback
        }
    }
    private func getUsersInGroup(name: String) -> [User] {
        return users.filter { user in
            user.groups.contains(name)
        }
    }
    private func getUsersNotInGroup(name: String) -> [User] {
        return users.filter { user in
            !user.groups.contains(name)
        }
    }
    
}

struct UserRowView: View {
    let user: User
    let title: String
    var showPoints: Bool
    var body: some View {
        HStack {
            if user.profileImage != "" {
                WebImage(url: URL(string: user.profileImage))
                    .resizable()
                    .background(Color.gray)
                    .clipShape(Circle())
                    .frame(width: 40, height: 40)
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundStyle(.gray)
                    .background(Color.white)
                    .clipShape(Circle())
                    .frame(width: 40, height: 40)
            }

            VStack(alignment: .leading) {
                Text(user.firstName + " " + user.lastName)
                    .font(.headline)
                Text(user.adminRole == true ? "Admin" : "")
                        .font(.subheadline)
                        .foregroundColor(.gray)
            }

            Spacer()

            VStack(alignment: .trailing) {
                if (showPoints) {
                    Text("\(user.points) Pts")
                        .font(.headline)
                }
                HStack {
                    Text(user.groups.joined(separator: ", "))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                            .truncationMode(.tail)
                }

            }
        }
        .padding(.vertical, 8)
    }
}

struct GroupRowView: View {
    let title: String
    let members: [User]
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                HStack {
                    Text(members.map { $0.firstName }.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .padding(.leading, 5)
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(members.count)" + " Members")
                    .font(.headline)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    PeopleView()
        .environmentObject(UserVM())
}
