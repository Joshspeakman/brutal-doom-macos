import AppKit

let gold = NSColor(srgbRed: 0.86, green: 0.77, blue: 0.55, alpha: 1)
let parchment = NSColor(srgbRed: 0.94, green: 0.91, blue: 0.84, alpha: 1)
let muted = NSColor(srgbRed: 0.68, green: 0.64, blue: 0.55, alpha: 1)
func copper(_ size: CGFloat, bold: Bool = false) -> NSFont {
    NSFont(name: bold ? "Copperplate-Bold" : "Copperplate-Light", size: size) ?? .systemFont(ofSize: size, weight: bold ? .bold : .regular)
}
func label(_ text: String, _ rect: NSRect, size: CGFloat = 14, color: NSColor = parchment, bold: Bool = false, align: NSTextAlignment = .left) -> NSTextField {
    let field = NSTextField(wrappingLabelWithString: text)
    field.frame = rect; field.font = copper(size, bold: bold); field.textColor = color
    field.alignment = align; field.maximumNumberOfLines = 0
    return field
}
final class FlippedView: NSView { override var isFlipped: Bool { true } }
final class MetalButton: NSButton {
    var primary = false
    var hovering = false
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self))
    }
    override func mouseEntered(with event: NSEvent) { hovering = true; needsDisplay = true }
    override func mouseExited(with event: NSEvent) { hovering = false; needsDisplay = true }
    override func draw(_ dirtyRect: NSRect) {
        let lift: CGFloat = isHighlighted ? -0.06 : hovering ? 0.06 : 0
        let r = bounds.insetBy(dx: 1.5, dy: 1.5)
        let edge = NSBezierPath(roundedRect: r, xRadius: 3, yRadius: 3)
        NSGradient(starting: NSColor(white: 0.29 + lift, alpha: 1), ending: NSColor(white: 0.11 + lift, alpha: 1))!.draw(in: edge, angle: 90)
        NSColor(srgbRed: 0.61, green: 0.49, blue: 0.29, alpha: 1).setStroke(); edge.lineWidth = 1.5; edge.stroke()
        NSColor(white: 0.04, alpha: 1).setStroke()
        NSBezierPath(roundedRect: r.insetBy(dx: 3, dy: 3), xRadius: 2, yRadius: 2).stroke()
        let shadow = NSShadow(); shadow.shadowColor = NSColor.black; shadow.shadowOffset = NSSize(width: 0, height: -1); shadow.shadowBlurRadius = 2
        let font = copper(primary ? 23 : 18, bold: true)
        let paragraph = NSMutableParagraphStyle(); paragraph.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: isEnabled ? (primary ? gold : parchment) : muted, .shadow: shadow, .paragraphStyle: paragraph]
        let h = font.ascender - font.descender + 2
        (title as NSString).draw(in: NSRect(x: 6, y: (bounds.height - h) / 2, width: bounds.width - 12, height: h + 4), withAttributes: attrs)
        if window?.firstResponder === self {
            gold.withAlphaComponent(0.8).setStroke()
            NSBezierPath(roundedRect: r.insetBy(dx: -1, dy: -1), xRadius: 4, yRadius: 4).stroke()
        }
    }
}
final class Panel: NSView {
    var framed = true
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        NSColor(srgbRed: 0.055, green: 0.045, blue: 0.035, alpha: framed ? 1 : 0.87).setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 4, yRadius: 4).fill()
        if framed {
            for (inset, width, shade) in [(2.0, 5.0, 0.12), (3.0, 2.0, 0.48), (6.0, 1.0, 0.10)] {
                let p = NSBezierPath(rect: bounds.insetBy(dx: inset, dy: inset)); p.lineWidth = width
                NSColor(white: shade, alpha: 1).setStroke(); p.stroke()
            }
            for x in [10.0, bounds.width - 10] { for y in [10.0, bounds.height - 10] {
                let p = NSBezierPath(ovalIn: NSRect(x: x - 3.5, y: y - 3.5, width: 7, height: 7))
                NSGradient(starting: gold, ending: NSColor(srgbRed: 0.36, green: 0.23, blue: 0.09, alpha: 1))!.draw(in: p, angle: 80)
            }}
        } else {
            gold.withAlphaComponent(0.6).setStroke()
            let p = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 4, yRadius: 4); p.lineWidth = 1.5; p.stroke()
        }
    }
}
/// Store artwork for the banner: fetched on first use into the user's Caches folder (nothing from the
/// publishers ships in the app or the repository). `crop` is the part of the source shown, as fractions
/// from the top-left, with the banner's 508:252 shape. Without it (offline, or a mod), the local title
/// picture extracted at install is drawn instead.
struct StoreArt { let url: String; let crop: NSRect }
let storeArt: [String: StoreArt] = [
    "doom": StoreArt(url: "https://cdn.cloudflare.steamstatic.com/steam/apps/2280/library_hero_2x.jpg", crop: NSRect(x: 0.06, y: 0.065, width: 0.425, height: 0.653)),
    "doom2": StoreArt(url: "https://cdn.cloudflare.steamstatic.com/steam/apps/2300/library_hero_2x.jpg", crop: NSRect(x: 0.15, y: 0, width: 0.651, height: 1)),
    "wolfenstein": StoreArt(url: "https://cdn.cloudflare.steamstatic.com/steam/apps/2270/library_hero_2x.jpg", crop: NSRect(x: 0.12, y: 0, width: 0.651, height: 1)),
    "hexen": StoreArt(url: "https://cdn.cloudflare.steamstatic.com/steam/apps/2360/library_hero_2x.jpg", crop: NSRect(x: 0.15, y: 0, width: 0.651, height: 1)),
    "doom64": StoreArt(url: "https://cdn.cloudflare.steamstatic.com/steam/apps/1148590/page_bg_raw.jpg", crop: NSRect(x: 0, y: 0.04, width: 1, height: 0.88)),
    "chex": StoreArt(url: "https://images.launchbox-app.com/321e5834-2a62-4510-bdd4-4f9b7c421031.png", crop: NSRect(x: 0.015, y: 0.035, width: 0.97, height: 0.483)),
    "chex3": StoreArt(url: "https://images.launchbox-app.com/321e5834-2a62-4510-bdd4-4f9b7c421031.png", crop: NSRect(x: 0.015, y: 0.035, width: 0.97, height: 0.483)),
]
final class Backdrop: NSView {
    let assets: URL
    var gameID = "doom2" { didSet { needsDisplay = true } }
    var images: [String: NSImage] = [:]
    var fetching: Set<String> = []
    /// Set for the offscreen screenshot: store art is fetched before drawing instead of in the background.
    var fetchNow = false
    /// The version in the folder name is the cache key: change it when the store art list changes.
    let storeCache = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("Brutal Doom/StoreArt-v1")
    init(frame: NSRect, assets: URL) { self.assets = assets; super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override var isFlipped: Bool { true }
    func art(_ name: String) -> NSImage? {
        if let image = images[name] { return image }
        let image = NSImage(contentsOf: assets.appendingPathComponent(name + ".png")); images[name] = image
        return image
    }
    func storeImage(_ name: String) -> NSImage? {
        guard let entry = storeArt[name] else { return nil }
        let file = storeCache.appendingPathComponent(name + "." + (entry.url as NSString).pathExtension)
        if let image = images["store:" + name] { return image }
        if let image = NSImage(contentsOf: file) { images["store:" + name] = image; return image }
        guard !fetching.contains(name), let url = URL(string: entry.url) else { return nil }
        fetching.insert(name)
        let keep: (Data?) -> Void = { [weak self] data in
            // Kept only when it decodes and carries the banner's 2x pixels (1016 x 504) in the cropped part.
            guard let data = data, let rep = NSBitmapImageRep(data: data),
                  CGFloat(rep.pixelsWide) * entry.crop.width >= 1016, CGFloat(rep.pixelsHigh) * entry.crop.height >= 504,
                  let cache = self?.storeCache else { return }
            try? FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
            try? data.write(to: file, options: .atomic)
        }
        if fetchNow { keep(try? Data(contentsOf: url)); return NSImage(contentsOf: file) }
        // Ephemeral: the cached file is the only copy kept on disk.
        URLSession(configuration: .ephemeral).dataTask(with: url) { [weak self] data, response, _ in
            keep((response as? HTTPURLResponse)?.statusCode == 200 ? data : nil)
            DispatchQueue.main.async { self?.needsDisplay = true }
        }.resume()
        return nil
    }
    /// Art drawn with its left edge faded out over 72 points, so it melts into the banner instead of a hard seam.
    func fadingLeftEdge(at x: CGFloat, _ draw: () -> Void) {
        let context = NSGraphicsContext.current
        context?.cgContext.beginTransparencyLayer(auxiliaryInfo: nil)
        draw()
        context?.compositingOperation = .destinationOut
        NSGradient(starting: .black, ending: .clear)!.draw(in: NSRect(x: x, y: 0, width: 72, height: 252), angle: 0)
        context?.compositingOperation = .sourceOver
        context?.cgContext.endTransparencyLayer()
    }
    override func draw(_ dirtyRect: NSRect) {
        NSColor(white: 0.045, alpha: 1).setFill(); bounds.fill()
        if let stone = art("stone") {
            NSGraphicsContext.current?.imageInterpolation = .none
            for x in stride(from: CGFloat(0), to: bounds.width, by: 128) { for y in stride(from: CGFloat(0), to: bounds.height, by: 128) {
                stone.draw(in: NSRect(x: x, y: y, width: 128, height: 128), from: .zero, operation: .sourceOver, fraction: 0.25, respectFlipped: true, hints: nil)
            }}
        }
        let hero = NSRect(x: 0, y: 0, width: bounds.width, height: 252)
        NSGraphicsContext.saveGraphicsState(); NSBezierPath(rect: hero).addClip()
        let artName = gameID == "pbmonsters" ? "doom2" : gameID
        NSGraphicsContext.current?.imageInterpolation = .high
        if let image = storeImage(artName), let crop = storeArt[artName]?.crop {
            let s = image.size   // the crop counts from the top; the image's own coordinates from the bottom
            let from = NSRect(x: s.width * crop.minX, y: s.height * (1 - crop.maxY), width: s.width * crop.width, height: s.height * crop.height)
            fadingLeftEdge(at: 272) { image.draw(in: NSRect(x: 272, y: 0, width: 508, height: 252), from: from, operation: .sourceOver, fraction: 0.92, respectFlipped: true, hints: nil) }
        } else if let image = art(artName), image.size.width > 0, image.size.height > 0 {
            // Never stretched: title pictures (16:10) and wide art fill the banner's 510 x 319 frame, cropped evenly;
            // 4:3 title cards fit the visible banner's height, on its right.
            let s = image.size, aspect = s.width / s.height
            if aspect >= 1.5 {
                let frame = NSRect(x: 272, y: -26, width: 510, height: 319), scale = max(frame.width / s.width, frame.height / s.height)
                let w = frame.width / scale, h = frame.height / scale
                fadingLeftEdge(at: 272) { image.draw(in: frame, from: NSRect(x: (s.width - w) / 2, y: (s.height - h) / 2, width: w, height: h), operation: .sourceOver, fraction: 0.92, respectFlipped: true, hints: nil) }
            } else {
                // The bottom tenth (fine print, bars) is left off so the card ends above the banner's rule.
                let w = 252 * aspect / 0.9
                fadingLeftEdge(at: 780 - w) { image.draw(in: NSRect(x: 780 - w, y: 0, width: w, height: 252), from: NSRect(x: 0, y: s.height * 0.1, width: s.width, height: s.height * 0.9), operation: .sourceOver, fraction: 0.92, respectFlipped: true, hints: nil) }
            }
        }
        if gameID == "lambda" {
            ("λ" as NSString).draw(at: NSPoint(x: 480, y: -18), withAttributes: [.font: NSFont.systemFont(ofSize: 230, weight: .bold), .foregroundColor: NSColor.systemOrange.withAlphaComponent(0.65)])
        }
        NSGradient(colorsAndLocations: (NSColor(white: 0.025, alpha: 1), 0), (NSColor(white: 0.025, alpha: 0.93), 0.32), (NSColor(white: 0.025, alpha: 0.10), 0.72), (NSColor.clear, 1))!.draw(in: hero, angle: 0)
        NSGradient(starting: .clear, ending: NSColor(white: 0.025, alpha: 1))!.draw(in: NSRect(x: 0, y: 185, width: bounds.width, height: 67), angle: 90)
        NSGraphicsContext.restoreGraphicsState()
        let specialTitles: [String: (String, String)] = [
            "schism": ("SCHISM", "FOUR HEROES"),
            "projectbrutality": ("PROJECT", "BRUTALITY"),
            "pbmonsters": ("BRUTAL DOOM", "EXPANDED MONSTERS"),
            "aliens": ("ALIENS", "ERADICATION"),
            "lambda": ("LAMBDA", "HALF-LIFE ARSENAL")
        ]
        let family: (String, String) = specialTitles[gameID] ?? (gameID.hasPrefix("chex") ? ("BRUTAL", "CHEX QUEST") : gameID == "wolfenstein" ? ("BRUTAL", "WOLFENSTEIN") : gameID == "hexen" ? ("BRUTAL", "HEXEN RPG") : gameID == "doom64" ? ("BRUTAL", "DOOM 64") : ("BRUTAL", "DOOM"))
        let shadow = NSShadow(); shadow.shadowColor = NSColor.black; shadow.shadowOffset = NSSize(width: 1, height: -3); shadow.shadowBlurRadius = 5
        let attributes: [NSAttributedString.Key: Any] = [.font: copper(47, bold: true), .foregroundColor: parchment, .strokeColor: NSColor(srgbRed: 0.38, green: 0.17, blue: 0.09, alpha: 1), .strokeWidth: -2, .shadow: shadow, .kern: 2]
        (family.0 as NSString).draw(at: NSPoint(x: 42, y: 51), withAttributes: attributes)
        var second = attributes; second[.font] = copper(family.1.count > 9 ? 30 : 47, bold: true)
        (family.1 as NSString).draw(at: NSPoint(x: 42, y: 105), withAttributes: second)
        ("THE BRUTAL COLLECTION" as NSString).draw(at: NSPoint(x: 46, y: 181), withAttributes: [.font: copper(14), .foregroundColor: gold, .kern: 1.1])
        gold.withAlphaComponent(0.45).setFill(); NSRect(x: 40, y: 240, width: bounds.width - 80, height: 1).fill()
    }
}
