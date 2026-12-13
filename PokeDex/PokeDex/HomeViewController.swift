import UIKit

final class HomeViewController: UIViewController {
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var filterButton: UIButton!
    private var allPokemon: [PokemonSummary] = []
    private var visible: [PokemonSummary] = []
    private var filter = PokemonFilter()
    private var allowedTypeNames: Set<String>?
    private var requestGeneration = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Pokédex"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 86
        searchBar.delegate = self
        statusLabel.text = "Loading Pokémon…"
        NotificationCenter.default.addObserver(self, selector: #selector(favoritesChanged), name: FavoritesStore.didChange, object: nil)
        loadList()
    }
    deinit { NotificationCenter.default.removeObserver(self) }
    @objc private func favoritesChanged() { tableView.reloadData() }
    private func setLoading(_ loading: Bool) {
        loading ? loadingIndicator.startAnimating() : loadingIndicator.stopAnimating()
        filterButton.isEnabled = !loading
    }
    private func loadList() {
        setLoading(true)
        statusLabel.text = "Connecting to PokéAPI…"
        PokemonService.shared.list { [weak self] result in
            guard let self else { return }
            self.setLoading(false)
            switch result {
            case .success(let list): self.allPokemon = list; self.applyFilter()
            case .failure(let error):
                self.statusLabel.text = "⚠️ \(error.localizedDescription). Tap Retry."
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Retry", style: .plain, target: self, action: #selector(self.retry))
            }
        }
    }
    @objc private func retry() { navigationItem.rightBarButtonItem = nil; loadList() }
    private func applyFilter() {
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        visible = allPokemon.filter { item in
            let matchesSearch = query.isEmpty || item.name.contains(query) || String(item.id) == query
            let matchesType = allowedTypeNames?.contains(item.name) ?? true
            return matchesSearch && matchesType
        }
        switch filter.sort {
        case .number: visible.sort { $0.id < $1.id }
        case .name: visible.sort { $0.name < $1.name }
        }
        statusLabel.text = visible.isEmpty ? "No matching Pokémon. Try another search." : "\(visible.count) Pokémon · \(filter.type.capitalized) · \(filter.sort.title)"
        tableView.reloadData()
    }
    @IBAction private func filterTapped(_ sender: UIButton) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "FilterVC") as? FilterViewController else { return }
        vc.selection = filter
        vc.delegate = self
        present(UINavigationController(rootViewController: vc), animated: true)
    }
    private func openDetail(_ name: String) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "DetailVC") as? DetailViewController else { return }
        vc.pokemonName = name
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { visible.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "PokemonCell", for: indexPath) as? PokemonCell else { return UITableViewCell() }
        cell.configure(with: visible[indexPath.row]); return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        openDetail(visible[indexPath.row].name)
    }
}

extension HomeViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { applyFilter() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        guard visible.isEmpty, let name = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return }
        // Pokémon outside the initial catalog can be found by exact name or ID.
        setLoading(true)
        PokemonService.shared.detail(name) { [weak self] result in
            guard let self else { return }; self.setLoading(false)
            switch result {
            case .success(let detail): self.openDetail(detail.name)
            case .failure: self.statusLabel.text = "Pokémon not found. Check the spelling or number."
            }
        }
    }
}

extension HomeViewController: PokemonFilterDelegate {
    func filterViewController(_ controller: FilterViewController, didApply selection: PokemonFilter) {
        filter = selection
        requestGeneration += 1
        let generation = requestGeneration
        allowedTypeNames = nil
        guard selection.type != "all" else { applyFilter(); return }
        setLoading(true); statusLabel.text = "Filtering \(selection.type)…"
        PokemonService.shared.names(ofType: selection.type) { [weak self] result in
            guard let self, generation == self.requestGeneration else { return }
            self.setLoading(false)
            switch result {
            case .success(let names): self.allowedTypeNames = names; self.applyFilter()
            case .failure(let error): self.statusLabel.text = "Type filter failed: \(error.localizedDescription)"; self.visible = []; self.tableView.reloadData()
            }
        }
    }
}
