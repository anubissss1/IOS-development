import UIKit

final class FavoritesViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!
    private var entries: [PokemonSummary] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Favorites"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 86
        NotificationCenter.default.addObserver(self, selector: #selector(reloadFavorites), name: FavoritesStore.didChange, object: nil)
    }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); reloadFavorites() }
    deinit { NotificationCenter.default.removeObserver(self) }
    @objc private func reloadFavorites() {
        entries = FavoritesStore.shared.ids.keys.sorted().compactMap { name in
            guard let url = URL(string: "https://pokeapi.co/api/v2/pokemon/\(FavoritesStore.shared.ids[name] ?? 0)/") else { return nil }
            return PokemonSummary(name: name, url: url)
        }
        emptyLabel.isHidden = !entries.isEmpty
        tableView.reloadData()
    }
}
extension FavoritesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { entries.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "PokemonCell", for: indexPath) as? PokemonCell else { return UITableViewCell() }
        cell.configure(with: entries[indexPath.row]); return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "DetailVC") as? DetailViewController else { return }
        vc.pokemonName = entries[indexPath.row].name
        navigationController?.pushViewController(vc, animated: true)
    }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete { FavoritesStore.shared.toggle(entries[indexPath.row].name) }
    }
}
