import UIKit

final class CompareViewController: UIViewController {
    @IBOutlet private weak var firstButton: UIButton!
    @IBOutlet private weak var secondButton: UIButton!
    @IBOutlet private weak var resultLabel: UILabel!
    @IBOutlet private weak var firstArtworkView: UIImageView!
    @IBOutlet private weak var secondArtworkView: UIImageView!
    @IBOutlet private weak var indicator: UIActivityIndicatorView!
    @IBOutlet private weak var valueLabel0: UILabel!
    @IBOutlet private weak var statBar0: UIProgressView!
    @IBOutlet private weak var secondBar0: UIProgressView!
    @IBOutlet private weak var valueLabel1: UILabel!
    @IBOutlet private weak var statBar1: UIProgressView!
    @IBOutlet private weak var secondBar1: UIProgressView!
    @IBOutlet private weak var valueLabel2: UILabel!
    @IBOutlet private weak var statBar2: UIProgressView!
    @IBOutlet private weak var secondBar2: UIProgressView!
    @IBOutlet private weak var valueLabel3: UILabel!
    @IBOutlet private weak var statBar3: UIProgressView!
    @IBOutlet private weak var secondBar3: UIProgressView!
    @IBOutlet private weak var valueLabel4: UILabel!
    @IBOutlet private weak var statBar4: UIProgressView!
    @IBOutlet private weak var secondBar4: UIProgressView!
    @IBOutlet private weak var valueLabel5: UILabel!
    @IBOutlet private weak var statBar5: UIProgressView!
    @IBOutlet private weak var secondBar5: UIProgressView!
    private var first = "pikachu"
    private var second = "charizard"
    private var displayedPair: (PokemonDetail, PokemonDetail)?
    private var shareButton: UIBarButtonItem?

    /// Called by the Detail screen to start a comparison with its selected Pokémon.
    func selectFirstPokemon(_ name: String) {
        first = name
        if first == second { second = name == "pikachu" ? "charizard" : "pikachu" }
        if isViewLoaded {
            updateButtons()
            compare()
        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Compare"
        let button = UIBarButtonItem(barButtonSystemItem: .action,
                                     target: self, action: #selector(shareComparison))
        button.isEnabled = false
        shareButton = button
        navigationItem.rightBarButtonItem = button
        resultLabel.numberOfLines = 0
        resultLabel.font = .preferredFont(forTextStyle: .headline)
        view.backgroundColor = .systemGroupedBackground
        firstButton.configuration = .tinted()
        secondButton.configuration = .tinted()
        firstButton.configuration?.baseForegroundColor = .systemRed
        secondButton.configuration?.baseForegroundColor = .systemBlue
        firstArtworkView.backgroundColor = .secondarySystemGroupedBackground
        secondArtworkView.backgroundColor = .secondarySystemGroupedBackground
        firstArtworkView.layer.cornerRadius = 18
        secondArtworkView.layer.cornerRadius = 18
        resultLabel.adjustsFontForContentSizeCategory = true
        firstArtworkView.contentMode = .scaleAspectFit
        secondArtworkView.contentMode = .scaleAspectFit
        updateButtons()
        compare()
    }
    private func updateButtons() { firstButton.setTitle(first.capitalized + " ▾", for: .normal); secondButton.setTitle(second.capitalized + " ▾", for: .normal) }
    @IBAction private func chooseFirst(_ sender: UIButton) { choose(isFirst: true) }
    @IBAction private func chooseSecond(_ sender: UIButton) { choose(isFirst: false) }
    private func choose(isFirst: Bool) {
        let names = Array(Set(["pikachu","charizard","bulbasaur","squirtle","eevee","mewtwo"] + Array(FavoritesStore.shared.names))).sorted()
        let alert = UIAlertController(title: "Select a Pokémon", message: "Favorites are included", preferredStyle: .actionSheet)
        for name in names {
            alert.addAction(UIAlertAction(title: name.capitalized, style: .default) { [weak self] _ in
                guard let self else { return }
                if isFirst { self.first = name } else { self.second = name }
                self.updateButtons(); self.compare()
            })
        }
        alert.addAction(UIAlertAction(title: "Enter any Pokémon name or ID…", style: .default) { [weak self] _ in
            self?.promptForPokemon(isFirst: isFirst)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = isFirst ? firstButton : secondButton
        present(alert, animated: true)
    }
    private func promptForPokemon(isFirst: Bool) {
        let prompt = UIAlertController(title: "Choose Pokémon", message: "Enter an exact name or Pokédex number", preferredStyle: .alert)
        prompt.addTextField { $0.placeholder = "e.g. lucario or 448" }
        prompt.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        prompt.addAction(UIAlertAction(title: "Select", style: .default) { [weak self, weak prompt] _ in
            guard let self, let name = prompt?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return }
            PokemonService.shared.detail(name) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let item):
                    if isFirst { self.first = item.name } else { self.second = item.name }
                    self.updateButtons(); self.compare()
                case .failure: self.resultLabel.text = "Pokémon not found: \(name)"
                }
            }
        })
        present(prompt, animated: true)
    }
    @IBAction private func compareTapped(_ sender: UIButton) { compare() }

    @IBAction private func swapTapped(_ sender: UIButton) {
        let previousFirst = first
        first = second
        second = previousFirst
        updateButtons()
        compare()
    }
    private func compare() {
        displayedPair = nil
        shareButton?.isEnabled = false
        guard first != second else { resultLabel.text = "Choose two different Pokémon."; return }
        indicator.startAnimating()
        resultLabel.text = "Fetching both Pokémon from PokéAPI…"
        firstArtworkView.image = nil
        secondArtworkView.image = nil
        let selectedFirst = first, selectedSecond = second
        PokemonService.shared.detail(first) { [weak self] firstResult in
            guard let self, self.first == selectedFirst, self.second == selectedSecond else { return }
            switch firstResult {
            case .failure(let error): self.indicator.stopAnimating(); self.resultLabel.text = error.localizedDescription
            case .success(let a):
                PokemonService.shared.detail(selectedSecond) { [weak self] secondResult in
                    guard let self, self.first == selectedFirst, self.second == selectedSecond else { return }
                    self.indicator.stopAnimating()
                    switch secondResult {
                    case .failure(let error): self.resultLabel.text = error.localizedDescription
                    case .success(let b): self.render(a, b)
                    }
                }
            }
        }
    }

    @objc private func shareComparison() {
        guard let (a, b) = displayedPair else { return }
        let image = PokemonShareCardRenderer.comparison(a, b,
            firstArtwork: firstArtworkView.image, secondArtwork: secondArtworkView.image)
        let text = "Pokémon comparison: \(a.title) vs \(b.title)"
        let sheet = UIActivityViewController(activityItems: [image, text],
                                              applicationActivities: nil)
        sheet.popoverPresentationController?.barButtonItem = shareButton
        present(sheet, animated: true)
    }

    private func render(_ a: PokemonDetail, _ b: PokemonDetail) {
        displayedPair = (a, b)
        shareButton?.isEnabled = true
        ImageLoader.show(a.artworkURL, in: firstArtworkView)
        ImageLoader.show(b.artworkURL, in: secondArtworkView)
        let aStats = Dictionary(uniqueKeysWithValues: a.stats.map { ($0.stat.name, $0.baseStat) })
        let bStats = Dictionary(uniqueKeysWithValues: b.stats.map { ($0.stat.name, $0.baseStat) })
        let keys = ["hp", "attack", "defense", "special-attack", "special-defense", "speed"]
        let names = ["HP", "Attack", "Defense", "Sp. Attack", "Sp. Defense", "Speed"]
        let labels = [valueLabel0, valueLabel1, valueLabel2, valueLabel3, valueLabel4, valueLabel5]
        let aBars = [statBar0, statBar1, statBar2, statBar3, statBar4, statBar5]
        let bBars = [secondBar0, secondBar1, secondBar2, secondBar3, secondBar4, secondBar5]
        for (index, key) in keys.enumerated() {
            let firstValue = aStats[key] ?? 0
            let secondValue = bStats[key] ?? 0
            labels[index]?.text = "\(names[index]):  \(firstValue)  vs  \(secondValue)"
            aBars[index]?.progress = min(Float(firstValue) / 180, 1)
            bBars[index]?.progress = min(Float(secondValue) / 180, 1)
            aBars[index]?.progressTintColor = .systemRed
            bBars[index]?.progressTintColor = .systemBlue
        }
        let aTotal = aStats.values.reduce(0, +)
        let bTotal = bStats.values.reduce(0, +)
        resultLabel.text = "\(a.title): \(aTotal) pts  ·  \(b.title): \(bTotal) pts\n" +
            (aTotal == bTotal ? "Equal total base stats" : "Higher total: \(aTotal > bTotal ? a.title : b.title)")
    }
}

