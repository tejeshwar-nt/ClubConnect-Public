//
//  PeopleVM.swift
//  ClubConnect
//
//  Created by Akshat Shenoi on 11/12/24.
//


//
//  PeopleVM.swift
//  SBE-Internal
//
//  Created by Akshat Shenoi on 10/24/24.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class PeopleVM: ObservableObject {
    func getUsers() async throws -> [User] {
        let docs = try await Firestore.firestore().collection("users").getDocuments()
        let users = docs.documents.compactMap {try? $0.data(as: User.self)}
        return users
    }

    func getGroups() async throws -> [Groups] {
        let docs = try await Firestore.firestore().collection("groups").whereField("clubName", isEqualTo: "SBE").getDocuments()
        let groups = docs.documents.compactMap {
            group -> Groups in
            let id = group.documentID
            let clubName = group["clubName"] as? String ?? ""
            let name = group["name"] as? String ?? ""
            let members = [] as [User]
            let isAdminGroup = group["isAdminGroup"] as? Bool ?? false
            return Groups(id: id, clubName: clubName, name: name, members: members, isAdminGroup: isAdminGroup)
        }
        return groups
    }

    func addGroup(groupName: String) {
        Firestore.firestore().collection("groups").addDocument(data: ["name": groupName, "clubName": "SBE", "isAdminGroup": false])
    }

    func editGroup(group: Groups, newName: String, members: [User]) {
        Firestore.firestore().collection("groups").document(group.id).updateData(["name": newName])
        for member in members {
            var memGroups = member.groups
            for index in 0..<memGroups.count {
                if memGroups[index] == group.name {
                    memGroups[index] = newName
                }
            }
            Firestore.firestore().collection("users").document(member.id).updateData(["groups": memGroups])
        }
    }

    func deleteGroup(group: Groups, members: [User]) {
        Firestore.firestore().collection("groups").document(group.id).delete()
        for member in members {
            var memGroups = member.groups
            for index in 0..<memGroups.count {
                if memGroups[index] == group.name {
                    memGroups.remove(at: index)
                }
            }
            Firestore.firestore().collection("users").document(member.id).updateData(["groups": memGroups])
        }
    }

    func addUsersToGroup(groupName: String, users: [String], isAdminGroup: Bool) {
        for user in users {
            Firestore.firestore().collection("users").document(user).updateData(["groups": FieldValue.arrayUnion([groupName])])
            let userDocRef = Firestore.firestore().collection("users").document(user)

            userDocRef.getDocument { document, error in
                if let document = document, document.exists {
                    let currentAdminRole = document.get("adminRole") as? Bool ?? false

                    // Only update if the current value in Firestore is false
                    if currentAdminRole == false {
                        userDocRef.updateData(["adminRole": isAdminGroup]) { error in
                            if let error = error {
                                print("Error updating adminRole: \(error.localizedDescription)")
                            }
                        }
                    }
                } else if let error = error {
                    print("Error fetching document: \(error.localizedDescription)")
                }
            }
        }
    }

    func removeMember(groupName: String, memberID: String) {
        Firestore.firestore().collection("users").document(memberID).updateData(["groups": FieldValue.arrayRemove([groupName])])
        Firestore.firestore().collection("users").document(memberID).updateData(["adminRole": false])
    }
}
