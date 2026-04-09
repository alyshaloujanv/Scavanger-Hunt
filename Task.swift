//
//  Task.swift
//  ScavangerHunt
//
//  Created by Ludlyne Alysha Janvier on 4/5/26.
//

import Foundation
import CoreLocation
import UIKit
internal import Combine

class Task: ObservableObject, Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String

    @Published var completedImage: UIImage?
    @Published var photoLocation: CLLocationCoordinate2D?

    var isCompleted: Bool { completedImage != nil }

    init(title: String, description: String, icon: String) {
        self.title = title
        self.description = description
        self.icon = icon
        self.completedImage = nil
        self.photoLocation = nil
    }
}

class TaskStore: ObservableObject {
    @Published var tasks: [Task] = [
        Task(title: "Find a Red Door",
             description: "Snap a photo of any red door you can find in your neighborhood or nearby area.",
             icon: "door.left.hand.closed"),
        Task(title: "Capture a Sunset",
             description: "Find the perfect spot and photograph a beautiful sunset or sunrise.",
             icon: "sun.horizon.fill"),
        Task(title: "Spot a Dog",
             description: "Find a furry friend and take a photo. Any breed counts!",
             icon: "pawprint.fill"),
        Task(title: "Find Public Art",
             description: "Discover a mural, sculpture, or any public art installation near you.",
             icon: "paintpalette.fill"),
        Task(title: "Locate a Fountain",
             description: "Find a decorative fountain, whether in a park or plaza.",
             icon: "drop.fill"),
        Task(title: "Photograph a Tree",
             description: "Find an interesting or uniquely shaped tree and capture it.",
             icon: "tree.fill"),
        Task(title: "Find a Bicycle",
             description: "Spot a bicycle parked or in motion and take a photo.",
             icon: "bicycle"),
        Task(title: "Capture Blue Sky",
             description: "Find a perfect patch of clear blue sky, ideally with interesting clouds.",
             icon: "cloud.sun.fill"),
    ]
}
