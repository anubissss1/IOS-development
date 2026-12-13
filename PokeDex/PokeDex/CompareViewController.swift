import UIKit

final class CompareViewController: UIViewController {
    @IBOutlet private weak var firstButton: UIButton!
    @IBOutlet private weak var secondButton: UIButton!
    @IBOutlet private weak var resultLabel: UILabel!
    @IBOutlet private weak var indicator: UIActivityIndicatorView!
    private var first = "pikachu"
    private var second = "charizard"
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Compare"; resultLabel.numberOfLines = 0
        updateButtons(); compare()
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
    private func compare() {
        guard first != second else { resultLabel.text = "Choose two different Pokémon."; return }
        indicator.startAnimating(); resultLabel.text = "Fetching both Pokémon from PokéAPI…"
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
    private func render(_ a: PokemonDetail, _ b: PokemonDetail) {
        let aStats = Dictionary(uniqueKeysWithValues: a.stats.map { ($0.stat.name, $0.baseStat) })
        let bStats = Dictionary(uniqueKeysWithValues: b.stats.map { ($0.stat.name, $0.baseStat) })
        let labels = ["hp","attack","defense","special-attack","special-defense","speed"]
        var lines = ["\(a.title.uppercased())     VS     \(b.title.uppercased())", ""]
        for stat in labels {
            let lhs = aStats[stat] ?? 0, rhs = bStats[stat] ?? 0
            let winner = lhs == rhs ? "=" : (lhs > rhs ? "◀" : "▶")
            lines.append("\(lhs)     \(winner)  \(stat.replacingOccurrences(of:"-",with:" ").capitalized)     \(rhs)")
        }
        let aTotal = aStats.values.reduce(0,+), bTotal = bStats.values.reduce(0,+)
        lines += ["", "TOTAL     \(aTotal)  :  \(bTotal)", aTotal == bTotal ? "It's a tie!" : "Winner by base stats: \((aTotal > bTotal ? a.title : b.title))"]
        resultLabel.text = lines.joined(separator: "\n")
    }
}
