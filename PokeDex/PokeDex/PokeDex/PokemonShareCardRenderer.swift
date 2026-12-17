import UIKit

/// Generates standalone images for the iOS Share Sheet. Does not use Auto Layout.
/// UIKit view layout remains in Main.storyboard; UIGraphicsImageRenderer only draws an exported PNG.
@MainActor
enum PokemonShareCardRenderer {
    private static let size = CGSize(width: 1080, height: 1350)
    private static let red = UIColor(red: 0.94, green: 0.26, blue: 0.33, alpha: 1)
    private static let blue = UIColor(red: 0.25, green: 0.50, blue: 0.92, alpha: 1)
    private static let background = UIColor(red: 0.965, green: 0.972, blue: 0.99, alpha: 1)
    private static let keys = ["hp", "attack", "defense", "special-attack", "special-defense", "speed"]
    private static let names = ["HP", "Attack", "Defense", "Sp. Attack", "Sp. Defense", "Speed"]

    static func detail(_ pokemon: PokemonDetail, artwork: UIImage?) -> UIImage {
        return UIGraphicsImageRenderer(size: size).image { context in
            drawBackground(context.cgContext, heading: "POKÉMON PROFILE")
            write("\(pokemon.title)  #\(pokemon.id)", in: CGRect(x: 95, y: 150, width: 890, height: 80), size: 57, bold: true)
            let artRect = CGRect(x: 95, y: 255, width: 420, height: 390)
            rounded(artRect, fill: .white, radius: 28)
            drawArtwork(artwork, inside: artRect.insetBy(dx: 20, dy: 20))
            write("TYPE", in: CGRect(x: 555, y: 292, width: 390, height: 40), size: 26, color: red, bold: true)
            write(pokemon.typeNames, in: CGRect(x: 555, y: 344, width: 390, height: 100), size: 36, bold: true)
            write("ABILITIES", in: CGRect(x: 555, y: 468, width: 390, height: 35), size: 25, color: red, bold: true)
            let abilities = pokemon.abilities.map { $0.ability.name.replacingOccurrences(of: "-", with: " ").capitalized }.joined(separator: ", ")
            write(abilities, in: CGRect(x: 555, y: 514, width: 405, height: 120), size: 29)
            write("Height: \(Double(pokemon.height)/10)m    Weight: \(Double(pokemon.weight)/10)kg", in: CGRect(x: 96, y: 679, width: 880, height: 52), size: 29)
            write("BASE STATISTICS", in: CGRect(x: 96, y: 762, width: 800, height: 50), size: 31, bold: true)
            let values = stats(pokemon)
            for (index, key) in keys.enumerated() {
                let y = CGFloat(832 + index * 61)
                write(names[index], in: CGRect(x: 96, y: y, width: 205, height: 36), size: 26)
                drawBar(x: 313, y: y + 9, width: 544, value: values[key] ?? 0, color: index == 0 ? .systemGreen : (index == 5 ? .systemOrange : red))
                write("\(values[key] ?? 0)", in: CGRect(x: 875, y: y, width: 100, height: 36), size: 28, bold: true)
            }
            footer()
        }
    }

    static func comparison(_ first: PokemonDetail, _ second: PokemonDetail,
                           firstArtwork: UIImage?, secondArtwork: UIImage?) -> UIImage {
        return UIGraphicsImageRenderer(size: size).image { context in
            drawBackground(context.cgContext, heading: "POKÉMON BATTLE · STATS")
            let aRect = CGRect(x: 90, y: 155, width: 435, height: 405)
            let bRect = CGRect(x: 555, y: 155, width: 435, height: 405)
            rounded(aRect, fill: UIColor(red: 1, green: 0.93, blue: 0.93, alpha: 1), radius: 32)
            rounded(bRect, fill: UIColor(red: 0.91, green: 0.95, blue: 1, alpha: 1), radius: 32)
            drawArtwork(firstArtwork, inside: CGRect(x: 150, y: 198, width: 315, height: 285))
            drawArtwork(secondArtwork, inside: CGRect(x: 615, y: 198, width: 315, height: 285))
            write(first.title, in: CGRect(x: 105, y: 484, width: 405, height: 58), size: 39, color: red, bold: true, center: true)
            write(second.title, in: CGRect(x: 570, y: 484, width: 405, height: 58), size: 39, color: blue, bold: true, center: true)
            write("VS", in: CGRect(x: 480, y: 314, width: 120, height: 55), size: 32, bold: true, center: true)
            write("BASE STAT COMPARISON", in: CGRect(x: 90, y: 610, width: 900, height: 54), size: 35, bold: true)
            let a = stats(first), b = stats(second)
            for (index, key) in keys.enumerated() {
                let y = CGFloat(688 + index * 75)
                write(names[index], in: CGRect(x: 90, y: y, width: 230, height: 38), size: 27, bold: true)
                let av = a[key] ?? 0, bv = b[key] ?? 0
                drawBar(x: 325, y: y + 7, width: 224, value: av, color: red)
                drawBar(x: 609, y: y + 7, width: 224, value: bv, color: blue)
                write("\(av)", in: CGRect(x: 555, y: y, width: 51, height: 42), size: 26, color: red, bold: true)
                write("\(bv)", in: CGRect(x: 846, y: y, width: 90, height: 42), size: 26, color: blue, bold: true)
            }
            let totalA = a.values.reduce(0,+), totalB = b.values.reduce(0,+)
            let winner = totalA == totalB ? "It's a tie!" : "Stronger overall: \(totalA > totalB ? first.title : second.title)"
            rounded(CGRect(x: 90, y: 1158, width: 900, height: 94), fill: UIColor(red: 0.12, green: 0.16, blue: 0.25, alpha: 1), radius: 25)
            write("\(totalA)  :  \(totalB)     \(winner)", in: CGRect(x: 118, y: 1181, width: 850, height: 52), size: 30, color: .white, bold: true)
            footer()
        }
    }

    private static func stats(_ item: PokemonDetail) -> [String: Int] {
        Dictionary(uniqueKeysWithValues: item.stats.map { ($0.stat.name, $0.baseStat) })
    }
    private static func drawBackground(_ ctx: CGContext, heading: String) {
        background.setFill()
        ctx.fill(CGRect(origin: .zero, size: size))
        rounded(CGRect(x: 46, y: 45, width: 988, height: 1260), fill: .white, radius: 44)
        rounded(CGRect(x: 70, y: 70, width: 940, height: 62), fill: UIColor(red: 0.12, green: 0.16, blue: 0.25, alpha: 1), radius: 22)
        write(heading, in: CGRect(x: 103, y: 84, width: 880, height: 42), size: 28, color: .white, bold: true)
    }
    private static func rounded(_ rect: CGRect, fill: UIColor, radius: CGFloat) {
        fill.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: radius).fill()
    }
    @MainActor
    private static func write(_ string: String, in rect: CGRect, size: CGFloat,
                              color: UIColor? = nil, bold: Bool = false, center: Bool = false) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = center ? .center : .left
        paragraph.lineBreakMode = .byTruncatingTail
        (string as NSString).draw(in: rect, withAttributes: [
            .font: UIFont.systemFont(ofSize: size, weight: bold ? .bold : .regular),
            .foregroundColor: color ?? UIColor(red: 0.12, green: 0.16, blue: 0.25, alpha: 1), .paragraphStyle: paragraph
        ])
    }
    private static func drawArtwork(_ image: UIImage?, inside rect: CGRect) {
        guard let image, image.size.width > 0, image.size.height > 0 else {
            write("No artwork", in: rect, size: 28, color: .secondaryLabel, center: true)
            return
        }
        let scale = min(rect.width / image.size.width, rect.height / image.size.height)
        let w = image.size.width * scale, h = image.size.height * scale
        image.draw(in: CGRect(x: rect.midX - w/2, y: rect.midY - h/2, width: w, height: h))
    }
    private static func drawBar(x: CGFloat, y: CGFloat, width: CGFloat, value: Int, color: UIColor) {
        let track = CGRect(x: x, y: y, width: width, height: 18)
        rounded(track, fill: UIColor(red: 0.88, green: 0.90, blue: 0.94, alpha: 1), radius: 9)
        let fraction = min(1, max(0, CGFloat(value) / 180))
        if fraction > 0 { rounded(CGRect(x: x, y: y, width: max(8, fraction*width), height: 18), fill: color, radius: 9) }
    }
    private static func footer() {
        write("Made with PokeDex  •  Data: PokéAPI", in: CGRect(x: 100, y: 1266, width: 890, height: 34), size: 22, color: .secondaryLabel)
    }
}
