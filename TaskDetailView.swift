//
//  TaskDetailView.swift
//  ScavangerHunt
//
//  Created by Ludlyne Alysha Janvier on 4/5/26.
//

import SwiftUI
import PhotosUI
import MapKit
import CoreLocation

struct TaskDetailView: View {
    @ObservedObject var task: Task
    @State private var showPhotoOptions = false
    @State private var showPHPicker = false
    @State private var showCamera = false
    @State private var showSuccessOverlay = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.97, blue: 0.97)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // task hero card
                    TaskHeroCard(task: task)
                        .padding(.horizontal, 20)

                    // photo / map Section
                    if task.isCompleted {
                        CompletedPhotoSection(task: task)
                            .padding(.horizontal, 20)
                    } else {
                        EmptyPhotoCard()
                            .padding(.horizontal, 20)
                    }

                    // add photo button
                    AddPhotoButton(isCompleted: task.isCompleted) {
                        showPhotoOptions = true
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 30)
                }
                .padding(.top, 20)
            }

            // success overlay
            if showSuccessOverlay {
                SuccessOverlayView {
                    withAnimation(.spring()) {
                        showSuccessOverlay = false
                    }
                }
                .transition(.scale.combined(with: .opacity))
                .zIndex(10)
            }
        }
        .navigationTitle(task.title)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Add a Photo", isPresented: $showPhotoOptions, titleVisibility: .visible) {
            Button("Choose from Library") { showPHPicker = true }
            Button("Take a Photo") { showCamera = true }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showPHPicker) {
            PHPickerRepresentable(task: task) {
                withAnimation(.spring()) { showSuccessOverlay = true }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraRepresentable(task: task) {
                withAnimation(.spring()) { showSuccessOverlay = true }
            }
        }
    }
}

struct TaskHeroCard: View {
    @ObservedObject var task: Task

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(task.isCompleted ? Color.red : Color.red.opacity(0.1))
                    .frame(width: 80, height: 80)
                if task.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: task.icon)
                        .font(.system(size: 36))
                        .foregroundColor(.red)
                }
            }
            .animation(.spring(), value: task.isCompleted)

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(task.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    if task.isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 18))
                    }
                }
                Text(task.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            if task.isCompleted {
                Label("Completed!", systemImage: "star.fill")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.red.opacity(0.1)))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 12, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(task.isCompleted ? Color.red.opacity(0.2) : Color.clear, lineWidth: 1.5)
        )
    }
}

struct CompletedPhotoSection: View {
    @ObservedObject var task: Task

    var body: some View {
        VStack(spacing: 0) {
            // photo
            if let img = task.completedImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipped()
                    .clipShape(TopRoundedShape(radius: 20))
            }

            // map
            if let coord = task.photoLocation {
                Divider()
                    .padding(.horizontal, 16)
                PhotoMapView(coordinate: coord)
                    .frame(height: 200)
                    .clipShape(BottomRoundedShape(radius: 20))

                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                    Text(String(format: "%.4f, %.4f", coord.latitude, coord.longitude))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .center)
                .background(Color.white)
                .clipShape(BottomRoundedShape(radius: 20))
            } else {
                // no location available
                HStack(spacing: 6) {
                    Image(systemName: "location.slash")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    Text("No location data available for this photo")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(BottomRoundedShape(radius: 20))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.07), radius: 10, x: 0, y: 4)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct EmptyPhotoCard: View {
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.06))
                    .frame(height: 140)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                            .foregroundColor(.gray.opacity(0.3))
                    )
                VStack(spacing: 8) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 36))
                        .foregroundColor(.gray.opacity(0.4))
                    Text("No photo yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 3)
        )
    }
}

struct AddPhotoButton: View {
    let isCompleted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 36, height: 36)
                    Image(systemName: isCompleted ? "arrow.triangle.2.circlepath.camera.fill" : "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                Text(isCompleted ? "Replace Photo" : "Add Photo")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.red)
                    .shadow(color: .red.opacity(0.35), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}


struct PhotoMapView: UIViewRepresentable {
    let coordinate: CLLocationCoordinate2D

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.isUserInteractionEnabled = true
        mapView.delegate = context.coordinator
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.removeAnnotations(mapView.annotations)
        let region = MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
        mapView.setRegion(region, animated: false)
        let annotation = PhotoAnnotation(coordinate: coordinate)
        mapView.addAnnotation(annotation)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            let id = "photoPin"
            var view = mapView.dequeueReusableAnnotationView(withIdentifier: id)
            if view == nil {
                view = MKAnnotationView(annotation: annotation, reuseIdentifier: id)
                view?.canShowCallout = false
            }
            view?.annotation = annotation
            let pinView = UIView(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
            pinView.backgroundColor = .systemRed
            pinView.layer.cornerRadius = 16
            let img = UIImageView(image: UIImage(systemName: "camera.fill"))
            img.tintColor = .white
            img.frame = CGRect(x: 7, y: 7, width: 18, height: 18)
            img.contentMode = .scaleAspectFit
            pinView.addSubview(img)
            view?.addSubview(pinView)
            view?.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
            view?.centerOffset = CGPoint(x: 0, y: -16)
            return view
        }
    }
}

class PhotoAnnotation: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    init(coordinate: CLLocationCoordinate2D) { self.coordinate = coordinate }
}

struct PHPickerRepresentable: UIViewControllerRepresentable {
    let task: Task
    let onComplete: () -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(task: task, onComplete: onComplete) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let task: Task
        let onComplete: () -> Void
        init(task: Task, onComplete: @escaping () -> Void) {
            self.task = task
            self.onComplete = onComplete
        }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let result = results.first else { return }

            if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
                    if let image = object as? UIImage {
                        DispatchQueue.main.async {
                            self?.task.completedImage = image
                        }
                    }
                }
            }

            // extract location from asset
            if let assetID = result.assetIdentifier {
                let assets = PHAsset.fetchAssets(withLocalIdentifiers: [assetID], options: nil)
                if let asset = assets.firstObject, let loc = asset.location {
                    DispatchQueue.main.async {
                        self.task.photoLocation = loc.coordinate
                        self.onComplete()
                    }
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.onComplete()
                    }
                }
            }
        }
    }
}

struct CameraRepresentable: UIViewControllerRepresentable {
    let task: Task
    let onComplete: () -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(task: task, onComplete: onComplete) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let task: Task
        let onComplete: () -> Void
        let locationManager = CLLocationManager()
        var capturedLocation: CLLocation?

        init(task: Task, onComplete: @escaping () -> Void) {
            self.task = task
            self.onComplete = onComplete
            super.init()
            locationManager.requestWhenInUseAuthorization()
            locationManager.startUpdatingLocation()
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            picker.dismiss(animated: true)
            if let image = info[.originalImage] as? UIImage {
                DispatchQueue.main.async {
                    self.task.completedImage = image
                    if let loc = self.locationManager.location {
                        self.task.photoLocation = loc.coordinate
                    }
                    self.onComplete()
                }
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

struct SuccessOverlayView: View {
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.red)
                }

                VStack(spacing: 8) {
                    Text("Task Complete!")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Photo saved and location pinned on map.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                Button("Awesome!") { onDismiss() }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.red))
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.15), radius: 30, x: 0, y: 10)
            )
            .padding(.horizontal, 40)
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

struct TopRoundedShape: Shape {
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        UnevenRoundedRectangle(
            topLeadingRadius: radius, bottomLeadingRadius: 0,
            bottomTrailingRadius: 0, topTrailingRadius: radius
        ).path(in: rect)
    }
}

struct BottomRoundedShape: Shape {
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        UnevenRoundedRectangle(
            topLeadingRadius: 0, bottomLeadingRadius: radius,
            bottomTrailingRadius: radius, topTrailingRadius: 0
        ).path(in: rect)
    }
}

#Preview {
    NavigationStack {
        TaskDetailView(task: Task(title: "Find a Red Door", description: "Snap a photo of any red door nearby.", icon: "door.left.hand.closed"))
    }
}
