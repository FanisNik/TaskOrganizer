//
//  ProfileImageStore.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import UIKit

enum ProfileImageStore {
    private static var url: URL {
        URL.documentsDirectory.appending(path: "profile.jpg")
    }

    static func load() -> UIImage? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func save(_ image: UIImage) {
        try? image.jpegData(compressionQuality: 0.85)?.write(to: url, options: .atomic)
    }
}
