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
5. **Compare:** choose Pokémon from common choices/favorites or enter any name/number; load both via API, display BOTH official artworks, swap the comparison order, and compare all six stats and totals.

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

## Milestone 2 — December 13, 2026 (comparison enhancement)
- Added real artwork for both compared Pokémon (via the existing Kingfisher ImageLoader).
- Added a Swap action that reverses Pokémon and refreshes the comparison.
- Improved stat alignment in a dynamic-size label.
- All new image views and height/stack constraints live in Main.storyboard, not Swift code.
- Test selecting other Pokémon, swapping, and turning off the network.

## UI upgrade — Milestone 3 (December 2026)

- Compare is now vertically scrollable, with 2 colored progress indicators per stat (red for first Pokémon, blue for second).
- Detail displays six horizontal progress indicators for API-derived base stats.
- Compare keeps the live API lookup, choosing, retry, artwork, and Swap logic.
- All added layout views and constraints are in `Base.lproj/Main.storyboard`.
- Important: this package has been structurally checked but must be compiled and visually tested in Xcode 27.0.

## Milestone 4 — Search, Favorites & Interaction Upgrade (December 16, 2026)

- Search accepts case-insensitive Pokémon names, partial names, `#0025` and `025`.
- If no local match appears, press **Search** on the keyboard for an exact PokéAPI lookup; a successful result is added to the results list with artwork.
- **Swipe left on a Pokémon** in Home to add/remove it from Favorites without opening Details.
- **Pull down** on the Home list to refresh from PokéAPI, with a visible error and Retry on network failure.
- Filter & Sort modal now includes an **Only Favorites** switch and **Reset** action, in addition to 18 type filters and alphabetical/numeric sorting.
- Favorites sorts by Pokédex number and adds **Clear**, protected by a confirmation alert.
- Detail adds **Compare** (opens the Compare tab with the current Pokémon selected) and **Share** (native iOS share sheet).
- The service caches successfully decoded Pokémon details in memory, reducing repeated API requests during navigation and comparison.
- The filter screen's new switch and horizontal Stack View were authored in Main.storyboard, not by creating constraints in Swift.

### Milestone 4 checks in Xcode

1. Search `pika`, `#0025`, `025`, `Mr Mime` (press keyboard Search for exact remote lookup when needed).
2. Swipe left on Pikachu in Home, then open Favorites; verify the image and name are correct.
3. Open Filter & Sort, enable Only Favorites, filter Fire, and press Apply; confirm the visible list updates correctly.
4. Return to the modal and press Reset + Apply; verify the full catalog is restored.
5. Open Bulbasaur Details → Compare; confirm the first compare Pokémon changes to Bulbasaur.
6. Tap Share in Details; verify the native share sheet opens.
7. Pull down to refresh. Test without network and confirm a Retry action is visible.
8. Check on the smallest and largest iPhone simulator, including Dynamic Type and long names.

**Important:** The ZIP does not change your real GitHub repository by itself. Test in Xcode, then commit the verified changed files to the existing repository. Do not invent commit dates or claim tests passed before running them.
