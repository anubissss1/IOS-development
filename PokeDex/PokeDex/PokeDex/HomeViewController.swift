import UIKit

final class HomeViewController: UIViewController {
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var filterButton: UIButton!

    private var allPokemon: [PokemonSummary] = []
    private var discoveredPokemon: [PokemonSummary] = []
    private var visible: [PokemonSummary] = []
    private var filter = PokemonFilter()
    private var allowedTypeNames: Set<String>?
    private var typeCache: [String: Set<String>] = [:]
    private var requestGeneration = 0
    private var searchGeneration = 0
    private var isLoadingCatalog = false
    private var isSearchingRemote = false
    private var isFilteringType = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Pokédex"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Recent", style: .plain, target: self, action: #selector(showRecentSearches))
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 86
        tableView.keyboardDismissMode = .onDrag
        searchBar.delegate = self
        searchBar.returnKeyType = .search
        statusLabel.numberOfLines = 0
        statusLabel.text = "Loading Pokémon…"
        tableView.refreshControl = UIRefreshControl()
        tableView.refreshControl?.addTarget(self, action: #selector(refreshList), for: .valueChanged)
        NotificationCenter.default.addObserver(self, selector: #selector(favoritesChanged),
                                               name: FavoritesStore.didChange, object: nil)
        updateFilterButton()
        loadList()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func favoritesChanged() {
        if !isLoadingCatalog && !isFilteringType { applyFilter() }
        else { tableView.reloadData() }
    }

    // MARK: - Recent searches

    @objc private func showRecentSearches() {
        let queries = SearchHistoryStore.shared.queries
        guard !queries.isEmpty else {
            let alert = UIAlertController(title: "Recent Searches",
                message: "Search for Pokémon to build your history.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        let sheet = UIAlertController(title: "Recent Searches",
            message: "Tap a search to use it again.", preferredStyle: .actionSheet)
        for query in queries {
            sheet.addAction(UIAlertAction(title: query, style: .default) { [weak self] _ in
                self?.restoreSearch(query)
            })
        }
        sheet.addAction(UIAlertAction(title: "Clear History", style: .destructive) { _ in
            SearchHistoryStore.shared.clear()
        })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        sheet.popoverPresentationController?.barButtonItem = navigationItem.leftBarButtonItem
        present(sheet, animated: true)
    }

    private func restoreSearch(_ text: String) {
        searchBar.text = text
        searchBar.resignFirstResponder()
        searchGeneration += 1
        if !isLoadingCatalog && !isFilteringType { applyFilter() }
        if visible.isEmpty { searchRemotely(text) }
    }

    // MARK: - Loading and retry

    private func setLoading(_ loading: Bool) {
        loading ? loadingIndicator.startAnimating() : loadingIndicator.stopAnimating()
        filterButton.isEnabled = !loading
    }

    @objc private func refreshList() { loadList() }

    private func loadList() {
        guard !isLoadingCatalog else { tableView.refreshControl?.endRefreshing(); return }
        isLoadingCatalog = true
        setLoading(true)
        statusLabel.text = "Connecting to PokéAPI…"
        PokemonService.shared.list { [weak self] result in
            guard let self else { return }
            self.isLoadingCatalog = false
            self.tableView.refreshControl?.endRefreshing()
            self.setLoading(false)
            switch result {
            case .success(let list):
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(
                    title: "Surprise", style: .plain, target: self,
                    action: #selector(self.surprisePokemon))
                self.allPokemon = list
                self.applyFilter()
            case .failure(let error):
                self.applyFilter()
                self.statusLabel.text = "⚠️ \(error.localizedDescription)\nPull down or tap Retry."
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(
                    title: "Retry", style: .plain, target: self, action: #selector(self.retry))
            }
        }
    }

    @objc private func retry() { loadList() }

    // MARK: - Search and filters

    private func updateFilterButton() {
        let type = filter.type == "all" ? "All types" : filter.type.capitalized
        let favorite = filter.favoritesOnly ? " · ♥ Favorites" : ""
        filterButton.setTitle("☷  \(type) · \(filter.sort.title)\(favorite)", for: .normal)
    }

    private func applyFilter() {
        let query = searchBar.text ?? ""
        // A remote exact-match result is kept with the main list, so its real artwork
        // can appear in the search results instead of only opening a detail screen.
        let catalog = allPokemon + discoveredPokemon.filter { discovered in
            !allPokemon.contains(where: { $0.id == discovered.id })
        }
        visible = catalog.filter { item in
            PokemonSearch.matches(item, query: query)
                && (allowedTypeNames?.contains(item.name) ?? true)
                && (!filter.favoritesOnly || FavoritesStore.shared.contains(item.name))
        }
        switch filter.sort {
        case .number: visible.sort { $0.id < $1.id }
        case .name: visible.sort { $0.name < $1.name }
        }
        updateFilterButton()
        let scope = filter.favoritesOnly ? "Favorites" : filter.type.capitalized
        statusLabel.text = visible.isEmpty
            ? (query.isEmpty ? "No Pokémon match these filters." : "No results yet. Try Search for an exact name or number.")
            : "\(visible.count) Pokémon · \(scope) · \(filter.sort.title)"
        tableView.reloadData()
    }

    @IBAction private func filterTapped(_ sender: UIButton) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "FilterVC") as? FilterViewController else { return }
        vc.selection = filter
        vc.delegate = self
        present(UINavigationController(rootViewController: vc), animated: true)
    }

    @objc private func surprisePokemon() {
        guard let randomPokemon = allPokemon.randomElement() else { return }
        searchBar.resignFirstResponder()
        openDetail(randomPokemon.name)
    }

    private func openDetail(_ name: String) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "DetailVC") as? DetailViewController else { return }
        vc.pokemonName = name
        navigationController?.pushViewController(vc, animated: true)
    }

    private func searchRemotely(_ query: String) {
        let lookup = PokemonSearch.apiLookupName(query)
        guard !lookup.isEmpty else { return }
        searchGeneration += 1
        let generation = searchGeneration
        isSearchingRemote = true
        setLoading(true)
        statusLabel.text = "Searching PokéAPI for \(query)…"
        PokemonService.shared.detail(lookup) { [weak self] result in
            guard let self, generation == self.searchGeneration else { return }
            self.isSearchingRemote = false
            self.setLoading(false)
            switch result {
            case .success(let detail):
                if let summary = PokemonSummary(name: detail.name, pokemonID: detail.id),
                   !self.discoveredPokemon.contains(where: { $0.id == summary.id }) {
                    self.discoveredPokemon.append(summary)
                }
                self.applyFilter()
                if self.visible.isEmpty {
                    self.statusLabel.text = "Found \(detail.title), but your active filter hides it. Change the filter."
                }
            case .failure(let error):
                self.applyFilter()
                if let networkError = error as? NetworkError, case .http(404) = networkError {
                    self.statusLabel.text = "No Pokémon found for ‘\(query)’. Check the name or number."
                } else {
                    self.statusLabel.text = "Search failed: \(error.localizedDescription). Check your connection."
                }
            }
        }
    }
}

// MARK: - UITableView

extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { visible.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "PokemonCell", for: indexPath) as? PokemonCell
        else { return UITableViewCell() }
        cell.configure(with: visible[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        searchBar.resignFirstResponder()
        if let query = searchBar.text, !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            SearchHistoryStore.shared.record(query)
        }
        openDetail(visible[indexPath.row].name)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let pokemon = visible[indexPath.row]
        let saved = FavoritesStore.shared.contains(pokemon.name)
        let action = UIContextualAction(style: .normal, title: saved ? "Remove" : "Favorite") { _, _, complete in
            FavoritesStore.shared.toggle(pokemon.name, id: pokemon.id)
            complete(true)
        }
        action.backgroundColor = saved ? .systemGray : .systemRed
        action.image = UIImage(systemName: saved ? "heart.slash" : "heart.fill")
        return UISwipeActionsConfiguration(actions: [action])
    }
}

// MARK: - UISearchBar

extension HomeViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchGeneration += 1  // Ignore older network results if the query changes.
        if isSearchingRemote {
            isSearchingRemote = false
            setLoading(false)
        }
        if !isLoadingCatalog && !isFilteringType { applyFilter() }
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !query.isEmpty else { return }
        SearchHistoryStore.shared.record(query)
        if visible.isEmpty { searchRemotely(query) }
    }
}

// MARK: - Custom delegate (modal returns data to Home)

extension HomeViewController: PokemonFilterDelegate {
    func filterViewController(_ controller: FilterViewController, didApply selection: PokemonFilter) {
        let oldFilter = filter
        let oldAllowedNames = allowedTypeNames
        filter = selection
        requestGeneration += 1
        let generation = requestGeneration

        if selection.type == "all" {
            allowedTypeNames = nil
            isFilteringType = false
            applyFilter()
        } else if selection.type == oldFilter.type, oldAllowedNames != nil {
            applyFilter()
        } else if let cachedNames = typeCache[selection.type] {
            allowedTypeNames = cachedNames
            isFilteringType = false
            applyFilter()
        } else {
            isFilteringType = true
            setLoading(true)
            statusLabel.text = "Filtering \(selection.type.capitalized) Pokémon…"
            PokemonService.shared.names(ofType: selection.type) { [weak self] result in
                guard let self, generation == self.requestGeneration else { return }
                self.isFilteringType = false
                self.setLoading(false)
                switch result {
                case .success(let names):
                    self.typeCache[selection.type] = names
                    self.allowedTypeNames = names
                    self.applyFilter()
                case .failure(let error):
                    self.filter = oldFilter
                    self.allowedTypeNames = oldAllowedNames
                    self.applyFilter()
                    self.statusLabel.text = "Filter failed: \(error.localizedDescription). Previous filter restored."
                }
            }
        }
    }
}
