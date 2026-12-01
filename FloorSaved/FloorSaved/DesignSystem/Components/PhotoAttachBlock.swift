import PhotosUI
import SwiftUI

struct PhotoAttachBlock: View {
    let title: String
    let hint: String
    let image: UIImage?
    let onPick: (UIImage) -> Void
    let onRemove: () -> Void

    @State private var libraryItem: PhotosPickerItem?
    @State private var isCameraShown = false

    private var hasCamera: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            caption
            preview
            controls
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.surfaceRaised.opacity(0.6))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1))
        }
        .onChange(of: libraryItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let picked = UIImage(data: data) {
                    deliver(picked)
                }
                libraryItem = nil
            }
        }
        .fullScreenCover(isPresented: $isCameraShown) {
            CameraPicker { picked in
                deliver(picked)
            }
            .ignoresSafeArea()
        }
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(FloorFont.strong(11))
                .tracking(1.6)
                .foregroundStyle(Color.textTertiary)
            Text(hint)
                .font(FloorFont.regular(14))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var preview: some View {
        if let image {
            PhotoPin(image: image, height: 170, tilt: -2)
                .padding(.horizontal, 12)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
        }
    }

    private var controls: some View {
        FlowLayout(spacing: 8) {
            if hasCamera {
                ChipButton(title: "Camera", systemImage: "camera.fill", isSelected: false) {
                    isCameraShown = true
                }
            }
            PhotosPicker(selection: $libraryItem, matching: .images) {
                libraryLabel
            }
            .buttonStyle(PressableStyle(pressedScale: 0.93))
            if image != nil {
                ChipButton(title: "Remove", systemImage: "trash", isSelected: false) {
                    SoundPlayer.shared.play(.remove)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        onRemove()
                    }
                }
            }
        }
    }

    private var libraryLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: "photo.on.rectangle")
                .font(.system(size: 12, weight: .bold))
            Text(image == nil ? "Library" : "Replace")
                .font(FloorFont.strong(14))
        }
        .foregroundStyle(Color.textSecondary)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.surfaceRaised.opacity(0.7)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1))
    }

    private func deliver(_ picked: UIImage) {
        SoundPlayer.shared.play(.photoPinned)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
            onPick(picked)
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    let onCapture: (UIImage) -> Void

    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controller = UIImagePickerController()
        controller.sourceType = .camera
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onCapture(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
