/// The welcome's words (the director's): each step's title, line and (for a step with a little task) the line once
/// it's done, one for every habitat or one each for the Ocean, the Web and the Meadow. The menu step with the icon
/// hidden has its own words.
extension Tour.Step {
    private static let words: [Tour.Step: (title: [String], line: [String], done: [String])] = [
        .habitat: (["Meet ASCII Animals."], ["Pick a habitat. You can change it any time."], [""]),
        .hello: (["Your desktop is now an ocean.", "Your desktop is now covered in webs.", "Your desktop is now a meadow."],
                 ["Sharks hunt, fish school, and all of it is drawn in text.",
                  "Orb weavers spin, flies wander, and all of it is drawn in text.",
                  "Butterflies drift between the flowers, and all of it is drawn in text."], [""]),
        .pointer: (["Move your pointer."],
                   ["The fish scatter out of its way.", "The silk rings, and the spiders turn toward it.",
                    "The air stirs. The flowers sway and the butterflies veer."], ["They noticed."]),
        .splash: (["Click for a splash.", "Click to drop a fly.", "Click to bloom a flower."],
                  ["Anywhere in the water.", "Anywhere near a web.", "Anywhere on the meadow."], ["Splash.", "Dinner.", "Bloom."]),
        .menu: (["Settings live up here."], ["Click the fish in the menu bar for habitats, looks and pause."], ["That's the one."]),
        .choose: (["Make it yours."], ["Pick a look and a line-up. Both can change in Settings."], [""]),
        .dive: (["Dive in."], ["It swims behind your windows from now on.", "It lives behind your windows from now on.",
                               "It flutters behind your windows from now on."], [""]),
    ]

    private static func pick(_ list: [String], _ h: HabitatKind) -> String {
        guard list.count == 3 else { return list[0] }
        switch h {
        case .ocean: return list[0]
        case .web: return list[1]
        case .meadow: return list[2]
        }
    }

    public func title(iconHidden: Bool, habitat: HabitatKind) -> String {
        if self == .menu, iconHidden { return "Settings are one launch away." }
        return Self.pick(Self.words[self]?.title ?? [""], habitat)
    }

    public func subtitle(iconHidden: Bool, habitat: HabitatKind) -> String {
        if self == .menu, iconHidden { return "The menu bar icon is hidden. Open ASCII Animals again any time to get Settings." }
        return Self.pick(Self.words[self]?.line ?? [""], habitat)
    }

    /// The steps with chips: their clicks pick, they don't move on.
    public var hasChoices: Bool { self == .habitat || self == .choose }

    /// Shown once the step's little task is done.
    public func doneLine(habitat: HabitatKind) -> String { Self.pick(Self.words[self]?.done ?? [""], habitat) }
}
