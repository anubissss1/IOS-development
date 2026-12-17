import UIKit

final class DetailViewController: UIViewController {
    var pokemonName = "pikachu"
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var typeLabel: UILabel!
    @IBOutlet private weak var infoLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var evolutionsButton: UIButton!
    @IBOutlet private weak var indicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var valueLabel0: UILabel!
    @IBOutlet private weak var statBar0: UIProgressView!
    @IBOutlet private weak var valueLabel1: UILabel!
    @IBOutlet private weak var statBar1: UIProgressView!
    @IBOutlet private weak var valueLabel2: UILabel!
    @IBOutlet private weak var statBar2: UIProgressView!
    @IBOutlet private weak var valueLabel3: UILabel!
    @IBOutlet private weak var statBar3: UIProgressView!
    @IBOutlet private weak var valueLabel4: UILabel!
    @IBOutlet private weak var statBar4: UIProgressView!
    @IBOutlet private weak var valueLabel5: UILabel!
    @IBOutlet private weak var statBar5: UIProgressView!
    private var pokemon: PokemonDetail?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = pokemonName.capitalized
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(title: "Compare", style: .plain, target: self, action: #selector(comparePokemon)),
            UIBarButtonItem(barButtonSystemItem: .action, target: self, action: #selector(sharePokemon))
        ]
        infoLabel.numberOfLines = 0
        errorLabel.numberOfLines = 0
        view.backgroundColor = UIColor.systemGroupedBackground
        artworkView.backgroundColor = UIColor.systemBackground
        artworkView.layer.cornerRadius = 24
        artworkView.clipsToBounds = true
        favoriteButton.configuration = .filled()
        favoriteButton.configuration?.baseBackgroundColor = .systemRed
        favoriteButton.layer.cornerRadius = 14
        evolutionsButton.configuration = .filled()
        evolutionsButton.configuration?.baseBackgroundColor = .systemIndigo
        evolutionsButton.isHidden = true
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
        nameLabel.text = "\(p.title)  #\(p.id)"
        typeLabel.text = p.typeNames
        infoLabel.text = "Height: \(Double(p.height)/10) m   •   Weight: \(Double(p.weight)/10) kg\nAbilities: \(p.abilities.map { $0.ability.name.capitalized }.joined(separator: ", "))\nBase experience: \(p.baseExperience.map(String.init) ?? "Unknown")"
        let orderedStats = ["hp", "attack", "defense", "special-attack", "special-defense", "speed"]
        let values = Dictionary(uniqueKeysWithValues: p.stats.map { ($0.stat.name, $0.baseStat) })
        let amountLabels = [valueLabel0, valueLabel1, valueLabel2, valueLabel3, valueLabel4, valueLabel5]
        let bars = [statBar0, statBar1, statBar2, statBar3, statBar4, statBar5]
        for (index, key) in orderedStats.enumerated() {
            let value = values[key] ?? 0
            amountLabels[index]?.text = String(value)
            bars[index]?.progress = min(Float(value) / 180, 1)
            bars[index]?.progressTintColor = key == "hp" ? .systemGreen :
                (key == "speed" ? .systemOrange : .systemRed)
        }
        ImageLoader.show(p.artworkURL, in: artworkView)
        evolutionsButton.isHidden = false
        updateFavorite()
    }
    // MARK: - Evolutions

    @IBAction private func evolutionsTapped(_ sender: UIButton) {
        guard let pokemon,
              let controller = storyboard?.instantiateViewController(
                withIdentifier: "EvolutionsVC") as? EvolutionsViewController else { return }
        controller.pokemon = pokemon
        navigationController?.pushViewController(controller, animated: true)
    }

    // MARK: - Share / Compare

    @objc private func comparePokemon() {
        guard let name = pokemon?.name,
              let tabBar = tabBarController,
              let comparisonNavigation = tabBar.viewControllers?
                .compactMap({ $0 as? UINavigationController })
                .first(where: { $0.viewControllers.first is CompareViewController }),
              let comparison = comparisonNavigation.viewControllers.first as? CompareViewController
        else { return }
        comparison.selectFirstPokemon(name)
        tabBar.selectedViewController = comparisonNavigation
    }

    
    @objc private func sharePokemon() {
        guard let pokemon else { return }

        let shareText = "\(pokemon.title) — Pokédex #\(pokemon.id)\nTypes: \(pokemon.typeNames)"
        let activityItems: [Any]

        let cardImage = PokemonShareCardRenderer.detail(pokemon, artwork: artworkView.image)
        activityItems = [cardImage, shareText]

        let sheet = UIActivityViewController(activityItems: activityItems,
                                             applicationActivities: nil)
        sheet.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItems?.last
        present(sheet, animated: true)
    }

    // MARK: - Favorites

    private func updateFavorite() {
        let saved = FavoritesStore.shared.contains(pokemonName)
        favoriteButton.setTitle(saved ? "♥ Remove from Favorites" : "♡ Add to Favorites", for: .normal)
    }
    @IBAction private func favoriteTapped(_ sender: UIButton) {
        let added = FavoritesStore.shared.toggle(pokemonName, id: pokemon?.id)
        updateFavorite()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        UIView.animate(withDuration: 0.14, animations: {
            sender.transform = CGAffineTransform(scaleX: 1.09, y: 1.09)
        }, completion: { _ in
            UIView.animate(withDuration: 0.35, delay: 0,
                           usingSpringWithDamping: 0.5, initialSpringVelocity: 1.0,
                           options: [.allowUserInteraction], animations: {
                sender.transform = .identity
            })
        })
        if added { UIAccessibility.post(notification: .announcement, argument: "Added to Favorites") }
    }
}
