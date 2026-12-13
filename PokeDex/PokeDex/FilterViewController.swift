import UIKit

protocol PokemonFilterDelegate: AnyObject {
    func filterViewController(_ controller: FilterViewController, didApply selection: PokemonFilter)
}

final class FilterViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var sortControl: UISegmentedControl!
    weak var delegate: PokemonFilterDelegate?
    var selection = PokemonFilter()
    private let types = ["all","normal","fire","water","electric","grass","ice","fighting","poison","ground","flying","psychic","bug","rock","ghost","dragon","dark","steel","fairy"]
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Filter & Sort"
        tableView.dataSource = self
        tableView.delegate = self
        sortControl.selectedSegmentIndex = selection.sort.rawValue
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Apply", style: .done, target: self, action: #selector(apply))
    }
    @objc private func cancel() { dismiss(animated: true) }
    @objc private func apply() {
        selection.sort = SortOrder(rawValue: sortControl.selectedSegmentIndex) ?? .number
        delegate?.filterViewController(self, didApply: selection)
        dismiss(animated: true)
    }
}
extension FilterViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { types.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TypeCell", for: indexPath)
        let name = types[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = name.capitalized
        cell.contentConfiguration = content
        cell.accessoryType = name == selection.type ? .checkmark : .none
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selection.type = types[indexPath.row]
        tableView.reloadData()
    }
}
