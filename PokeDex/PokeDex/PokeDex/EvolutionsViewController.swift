import UIKit

final class EvolutionsViewController: UIViewController {
    /// Passed from Pokémon Details, so forms use the correct species resource.
    var pokemon: PokemonDetail?

    @IBOutlet private weak var headingLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var tableView: UITableView!

    private var stages: [PokemonEvolutionStage] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Evolutions"
        view.backgroundColor = .systemGroupedBackground
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 96
        tableView.backgroundColor = .clear
        headingLabel.text = (pokemon?.title ?? "Pokémon") + " family"
        descriptionLabel.text = ""
        descriptionLabel.numberOfLines = 0
        statusLabel.numberOfLines = 0
        loadFamily()
    }

    // MARK: - Chained API requests (Pokémon species → evolution chain)

    @objc private func retry() { loadFamily() }

    private func loadFamily() {
        guard let pokemon else {
            statusLabel.text = "No Pokémon selected."
            return
        }
        navigationItem.rightBarButtonItem = nil
        loadingIndicator.startAnimating()
        statusLabel.text = "Loading species information…"
        PokemonService.shared.species(for: pokemon) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.showError(error)
            case .success(let species):
                self.descriptionLabel.text = species.englishDescription ?? "No English Pokédex description available."
                guard let url = species.evolutionChain?.url else {
                    self.loadingIndicator.stopAnimating()
                    self.statusLabel.text = "No evolution data for this Pokémon."
                    return
                }
                self.statusLabel.text = "Loading evolution family…"
                PokemonService.shared.evolutionChain(at: url) { [weak self] result in
                    guard let self else { return }
                    self.loadingIndicator.stopAnimating()
                    switch result {
                    case .failure(let error): self.showError(error)
                    case .success(let response):
                        self.stages = PokemonEvolutionStage.flatten(response.chain)
                        self.tableView.reloadData()
                        self.statusLabel.text = self.stages.count == 1
                            ? "This Pokémon has no known evolutions."
                            : "Tap any evolution to open its profile."
                    }
                }
            }
        }
    }

    private func showError(_ error: Error) {
        loadingIndicator.stopAnimating()
        statusLabel.text = "Could not load evolution data: \(error.localizedDescription)"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Retry", style: .plain, target: self, action: #selector(retry))
    }
}

// MARK: - Evolution table

extension EvolutionsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        stages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "EvolutionCell", for: indexPath) as? EvolutionCell else {
            return UITableViewCell()
        }
        cell.configure(with: stages[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let stage = stages[indexPath.row]
        guard let detail = storyboard?.instantiateViewController(withIdentifier: "DetailVC") as? DetailViewController else {
            return
        }
        detail.pokemonName = stage.name
        navigationController?.pushViewController(detail, animated: true)
    }
}
