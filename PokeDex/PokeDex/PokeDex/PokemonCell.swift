import UIKit
import Kingfisher

final class PokemonCell: UITableViewCell {
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var numberLabel: UILabel!
    @IBOutlet private weak var favoriteLabel: UILabel!

    func configure(with pokemon: PokemonSummary) {
        nameLabel.text = pokemon.title
        numberLabel.text = String(format: "#%04d", pokemon.id)
        favoriteLabel.text = FavoritesStore.shared.contains(pokemon.name) ? "♥" : "♡"
        favoriteLabel.textColor = .systemRed
        ImageLoader.show(pokemon.imageURL, in: artworkView)
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        artworkView.kf.cancelDownloadTask()
        artworkView.image = nil
        nameLabel.text = nil
        numberLabel.text = nil
        favoriteLabel.text = nil
    }
}
