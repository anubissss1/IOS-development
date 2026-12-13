import UIKit

final class DetailViewController: UIViewController {
    var pokemonName = "pikachu"
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var typeLabel: UILabel!
    @IBOutlet private weak var infoLabel: UILabel!
    @IBOutlet private weak var statsLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var indicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorLabel: UILabel!
    private var pokemon: PokemonDetail?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = pokemonName.capitalized
        infoLabel.numberOfLines = 0
        statsLabel.numberOfLines = 0
        errorLabel.numberOfLines = 0
        nameLabel.text = "Loading..."
        load()
    }
    private func load() {
        indicator.startAnimating()
        errorLabel.text = ""
        PokemonService.shared.detail(pokemonName) { [weak self] result in
            guard let self else { return }
            self.indicator.stopAnimating()
            switch result {
            case .success(let item): self.pokemon = item; self.render(item)
            case .failure(let error):
                self.errorLabel.text = "Could not load: \(error.localizedDescription)"
                self.nameLabel.text = "No Pokémon data"
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Retry", style: .plain, target: self, action: #selector(self.retry))
            }
        }
    }
    @objc private func retry() { navigationItem.rightBarButtonItem = nil; load() }
    private func render(_ p: PokemonDetail) {
        nameLabel.text = "#\(p.id)  \(p.title)"
        typeLabel.text = p.typeNames
        infoLabel.text = "Height: \(Double(p.height)/10) m   •   Weight: \(Double(p.weight)/10) kg\nAbilities: \(p.abilities.map { $0.ability.name.capitalized }.joined(separator: ", "))\nBase experience: \(p.baseExperience.map(String.init) ?? "Unknown")"
        statsLabel.text = p.statText.map { "\($0.0):  \($0.1)" }.joined(separator: "\n")
        ImageLoader.show(p.artworkURL, in: artworkView)
        updateFavorite()
    }
    private func updateFavorite() {
        let saved = FavoritesStore.shared.contains(pokemonName)
        favoriteButton.setTitle(saved ? "♥ Remove from Favorites" : "♡ Add to Favorites", for: .normal)
    }
    @IBAction private func favoriteTapped(_ sender: UIButton) {
        FavoritesStore.shared.toggle(pokemonName, id: pokemon?.id)
        updateFavorite()
    }
}
