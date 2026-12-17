import UIKit

final class EvolutionCell: UITableViewCell {
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var requirementLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        artworkView.contentMode = .scaleAspectFit
        artworkView.clipsToBounds = true
        artworkView.layer.cornerRadius = 12
        artworkView.backgroundColor = .secondarySystemGroupedBackground
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        requirementLabel.font = .preferredFont(forTextStyle: .subheadline)
        requirementLabel.textColor = .secondaryLabel
        requirementLabel.numberOfLines = 0
        accessoryType = .disclosureIndicator
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        ImageLoader.show(nil, in: artworkView)
    }

    func configure(with stage: PokemonEvolutionStage) {
        let branchMarker = stage.depth > 0 ? "↳ " : ""
        let pokedexNumber = stage.id > 0 ? String(format: "#%04d", stage.id) : ""
        nameLabel.text = "\(branchMarker)\(stage.title)  \(pokedexNumber)"
        requirementLabel.text = stage.requirement
        ImageLoader.show(stage.imageURL, in: artworkView)
    }
}
