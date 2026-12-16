import UIKit
import Kingfisher

// Kingfisher provides memory/disk image caching and cancellation on reused cells.
@MainActor
enum ImageLoader {
    static func show(_ url: URL?, in view: UIImageView) {
        view.kf.cancelDownloadTask()
        view.image = UIImage(systemName: "circle.dotted.circle")
        view.tintColor = .systemGray3
        guard let url else { return }
        view.kf.setImage(with: url, placeholder: UIImage(systemName: "circle.dotted.circle"), options: [.transition(.fade(0.15)), .cacheOriginalImage])
    }
}
