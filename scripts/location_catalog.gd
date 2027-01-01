extends RefCounted
## Location names are thematic expedition stops, not artifact provenance claims.
## Arcane locations are explicitly fictional.
const NAMES := [
    ["Birka","Hedeby","Skåne","Jelling","Ribe","Uppsala","Kaupang","Oseberg","Gotland","Trelleborg","Roskilde","Borg"],
    ["Giza","Saqqara","Memphis","Dahshur","Abydos","Dendera","Karnak","Luxor","Valley of Kings","Edfu","Philae","Abu Simbel"],
    ["Liangzhu","Anyang","Xi'an","Luoyang","Dunhuang","Nanjing","Nara","Kyoto","Gyeongju","Buyeo","Kaesong","Hōryū-ji"],
    ["Astral Gate","Moon Vault","Lost Archive","Star Chamber","Echo Sanctum","Mirror Hall","Celestial Well","Obsidian Gate","Oracle Vault","Aether Library","Time Observatory","Eternal Archive"]
]

static func title(world: int, level: int) -> String:
    if world < 0 or world >= NAMES.size() or level < 1 or level > 12:
        return ""
    return NAMES[world][level-1]

static func image_path(world: int, level: int) -> String:
    return "res://assets/lost_ages/locations/%d_%02d.webp" % [world,level]
