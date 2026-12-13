# PokeDex — UIKit Final Project

A multi-screen iOS Pokédex that searches live Pokémon, displays official artwork, saves favorites, filters by type, and compares base stats.

**Developer(s):** Add your name(s) here before submission.

## Requirements
- Xcode 27.0; Swift 5 language mode; iOS 16+
- Swift + UIKit + Storyboard (no SwiftUI)
- Internet access for PokéAPI and artwork
- [PokéAPI documentation](https://pokeapi.co/docs/v2)

## Features
1. **Home:** API-sourced list with custom reusable cells, images, name and Pokédex ID, search and Retry.
2. **Detail:** API profile with official artwork, types, height, weight, abilities, experience, six power stats, favorite button.
3. **Filter & Sort:** modal list of 18 Pokémon types plus All, number/name sorting. Changes returned to Home with a custom `PokemonFilterDelegate`.
4. **Favorites:** persistent via UserDefaults; open detail and swipe to delete.
5. **Compare:** choose Pokémon from common choices/favorites or enter any name/number; load both via API, compare each stat and totals.

## Networking
- `PokemonService.swift` isolates `URLSession` and `JSONDecoder` using a generic method and a closure.
- `PokemonModels.swift` defines `Decodable` structs with CodingKeys for snake_case JSON.
- `ImageLoader.swift` uses Kingfisher to download/cache Pokémon artwork and cancel image tasks when a table cell is reused.
- The image URL comes from PokéAPI's sprites.other.official-artwork.front_default, with an official-artwork repository fallback.
- UI updates are dispatched onto the main queue by the API service.
- Loading and network error states are user-visible.

## Swift Package Manager
**Kingfisher:** https://github.com/onevcat/Kingfisher.git — caches remote images and prevents wrong images appearing after rapid scrolling.

The Xcode project references Kingfisher >= 8.17.1 < 9.0. **On your Mac:** Open the `.xcodeproj` while online and use **File → Packages → Resolve Package Versions**. Xcode will create `Package.resolved`; commit the generated file to the repository. This ZIP does NOT contain a fabricated Package.resolved and resolution cannot be confirmed without macOS Xcode.

## Run
1. Open `PokeDex.xcodeproj` in Xcode 27.0.
2. Wait for Kingfisher to resolve and download.
3. Select your iPhone simulator, press Cmd+B, then Cmd+R.
4. Try `Pikachu`, Filter `Fire`, opening detail, saving a favorite and comparing it to `Charizard`.
5. Turn the simulator's network off, relaunch, and capture the error/Retry state. Restore connection and tap Retry.

## Architecture
- `PokemonModels`: Swift value types, enum/computed properties.
- `PokemonService`: network boundary and reusable generic JSON request closure.
- `FavoritesStore`: encapsulates persistence and change notifications.
- `ImageLoader`: third-party image loading/caching.
- `HomeViewController`, `DetailViewController`, `FilterViewController`, `FavoritesViewController`, `CompareViewController`: screens with UIKit delegate/target-action responsibilities.
- `PokemonCell`: reusable custom UITableViewCell.
- `Main.storyboard`: all Auto Layout constraints, navigation and views. No programmatic NSLayoutConstraint creation.

## Screenshots required for final submission
Add actual screenshots taken from the simulator under `screenshots/`: Home (loaded), Detail (two Pokémon), Filter & Sort, Favorites, Compare, loading, and network error/Retry. Do not use mockups as evidence of a running application.

## GitHub submission
Upload the **project files and source code**, not the ZIP archive. Include `.gitignore`, generated `Package.resolved`, and this README. Use real commits as development/testing milestones; don't backdate commits.

## Figma
[Editable PokeDex design](https://www.figma.com/design/Xy6UZS8y1M119l3blTNUds)

## Verification status
- Verified in this environment: Swift parsing, Codable/Foundation model typecheck, Storyboard XML references, project.pbxproj syntax, archive integrity.
- **Unverified:** actual `xcodebuild`, Kingfisher package resolution, runtime, no compiler/layout warnings, smallest/largest iPhone layouts. These need explicit checks on a Mac before teacher submission.
