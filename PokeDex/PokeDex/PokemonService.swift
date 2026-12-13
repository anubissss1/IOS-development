import Foundation

enum NetworkError: LocalizedError {
    case badURL, invalidResponse, http(Int), emptyData
    var errorDescription: String? {
        switch self {
        case .badURL: return "Invalid API URL."
        case .invalidResponse: return "Unexpected server response."
        case .http(let code): return "Server returned HTTP \(code). Check the name or connection."
        case .emptyData: return "No response data."
        }
    }
}

final class PokemonService {
    static let shared = PokemonService()
    private let session: URLSession
    private init(session: URLSession = .shared) { self.session = session }

    func request<T: Decodable>(_ url: URL, completion: @escaping (Result<T,Error>) -> Void) {
        session.dataTask(with: url) { data, response, error in
            let result: Result<T,Error>
            if let error = error { result = .failure(error) }
            else if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                result = .failure(NetworkError.http(http.statusCode))
            } else if response as? HTTPURLResponse == nil { result = .failure(NetworkError.invalidResponse) }
            else if let data = data {
                do { result = .success(try JSONDecoder().decode(T.self, from: data)) }
                catch { result = .failure(error) }
            } else { result = .failure(NetworkError.emptyData) }
            DispatchQueue.main.async { completion(result) }
        }.resume()
    }

    func list(completion: @escaping (Result<[PokemonSummary],Error>) -> Void) {
        guard let url = URL(string: "https://pokeapi.co/api/v2/pokemon?limit=1302&offset=0") else { completion(.failure(NetworkError.badURL)); return }
        request(url) { (result: Result<PokemonListResponse,Error>) in completion(result.map(\.results)) }
    }
    func detail(_ name: String, completion: @escaping (Result<PokemonDetail,Error>) -> Void) {
        guard let escaped = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://pokeapi.co/api/v2/pokemon/\(escaped.lowercased())") else { completion(.failure(NetworkError.badURL)); return }
        request(url, completion: completion)
    }
    func names(ofType type: String, completion: @escaping (Result<Set<String>,Error>) -> Void) {
        guard let escaped = type.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://pokeapi.co/api/v2/type/\(escaped)") else { completion(.failure(NetworkError.badURL)); return }
        request(url) { (result: Result<PokemonTypeResponse,Error>) in
            completion(result.map { Set($0.pokemon.map(\.pokemon.name)) })
        }
    }
}
