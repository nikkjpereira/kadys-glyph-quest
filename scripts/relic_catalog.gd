extends RefCounted
## Existing save identity is world index + milestone slot, not the artifact's title.
## Each row contains a real museum object, with original educational copy.
## Museum photographs are distributed under CC BY 4.0 or CC0; see docs/RELIC_IMAGE_CREDITS.json.
const RECORDS := [
    [
        ["Mjölnir pendant","Viking Age • Skåne, Sweden","Silver hammer pendant","A small silver pendant depicts the hammer associated with Thor, the Norse god of thunder. Viking-age people wore hammer-shaped amulets; their exact meanings varied. The pendant is a real artifact, while Thor's mighty hammer belongs to mythology.","Swedish History Museum","https://vikingar.historiska.se/object_details.php?e=&l=en&object=11C2B7D5-585B-49F8-ADC5-3EBF3C65927D"],
        ["Unna's runestone","c. 1050–1080 CE • Sweden","Inscribed memorial stone","Unna commissioned this stone in memory of her son. Its runic inscription and Christian imagery show how writing, remembrance and changing religious traditions could coexist in late Viking-age Scandinavia.","Swedish History Museum","https://historiska.se/en/explore-history/history-hub/unnas-stone/"],
        ["Merchant's weight","Viking Age • Scandinavia","Trade weight","Merchants weighed silver to exchange goods. A surviving weight carries designs resembling Arabic writing, evidence of how objects and visual ideas travelled along long-distance trading routes.","Swedish History Museum","https://historiska.se/en/explore-history/history-hub/pseudo-arabic-on-a-viking-age-weight/"],
        ["Viking gaming piece","Viking Age • Scandinavia","Gaming-piece fragment","Board games were part of Viking-age life. This surviving fragment has been interpreted as a possible king piece, a reminder that archaeological objects sometimes leave their precise purpose uncertain.","Swedish History Museum","https://vikingar.historiska.se/object_details.php?e=no&l=en&object=B8D8C6D4-82CB-4758-BC44-ADE7CFCD4006"]
    ],
    [
        ["Jasper scarab","c. 2030–1550 BCE • Egypt","Jasper amulet","This beetle-shaped amulet was found on a mummy's ring finger. Scarabs were associated with the rising sun and renewal; Egyptians used such symbols to express hopes for rebirth.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/545636"],
        ["Ankh amulet","c. 1386–1347 BCE • Egypt","Faience ankh and was amulet","The ankh sign represented life, while the was scepter signified power or dominion. This faience amulet combines these ancient Egyptian symbols and comes from the tomb of Amenhotep III.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/559728"],
        ["Wedjat eye","332–30 BCE • Egypt","Gold amulet","The wedjat depicts the healed eye of Horus from Egyptian mythology. Ancient Egyptians associated it with restoration and protection, beliefs reflected in the many eye-shaped amulets that survive.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/550940"],
        ["Djed pillar","Third Intermediate Period • Egypt","Funerary amulet","The djed pillar was associated with stability and endurance. This amulet was found alongside other objects on a mummy's left arm, illustrating the protective symbolism of Egyptian burial practices.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/587565"]
    ],
    [
        ["Jade bi disc","Mid-3rd millennium BCE • China","Nephrite disc","Liangzhu craftspeople shaped and polished nephrite into discs with central holes. Such objects appear in elite burials, although their exact ceremonial meanings are still debated.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/49371"],
        ["Bronze ding","12th–11th century BCE • China","Ritual vessel","Shang bronze tripods were used in ceremonies involving food offerings. Their demanding casting techniques and elaborate decoration reveal specialized craftsmanship and the importance of ritual among elites.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/61239"],
        ["Oracle bone","Shang dynasty • China","Inscribed divination object","Shang diviners used heated animal bones or turtle shells and interpreted the cracks. Written inscriptions recorded questions and events; they are among the earliest surviving evidence of Chinese writing.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/60696"],
        ["Han bronze mirror","1st–2nd century CE • China","Bronze mirror","The decorated reverse of this Eastern Han mirror depicts animals associated with the four directions and other mythical creatures. The imagery reflects historical ideas about the cosmos.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/44313"]
    ],
    [
        ["Talismanic scroll","11th century CE • Fatimid Egypt","Printed paper scroll","Printed prayers on this small scroll reflect religious traditions of seeking protection. Its survival also provides evidence of early printing practices in the medieval Islamic world.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/452895"],
        ["Astrological bowl","Late 12th–early 13th century • Iran","Decorated bowl","Images associated with the planets and the sun appear on this bowl. Its decoration reflects medieval interest in the sky and astrology, a historically influential system of beliefs.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/451379"],
        ["Planispheric astrolabe","1654–55 CE • Mashhad, Iran","Astronomical instrument","An astrolabe uses a model of the sky to make observations and calculations, including determining local time. Instruments such as this also had uses in historical astrology.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/451699"],
        ["Amulet holder","Late 19th century • Central Asia or Iran","Silver-gilt amulet holder","This triangular holder is decorated with ornamental chains and carnelian. Containers of this kind could hold protective prayers or charms, connecting personal adornment and devotional practice.","The Metropolitan Museum of Art","https://www.metmuseum.org/art/collection/search/455508"]
    ]
]

static func entry(world: int, slot: int) -> Dictionary:
    if world<0 or world>=RECORDS.size() or slot<0 or slot>=RECORDS[world].size():
        return {}
    var row: Array=RECORDS[world][slot]
    return {"id":"%s-%s" % [world,slot],"world":world,"slot":slot,"level":(slot+1)*3,
        "image_path":"res://assets/lost_ages/relics/%d-%d.webp" % [world,slot],
        "image_credit":(["Ola Myrin","Helena Bonnevier","Jenny Nyberg","Ola Myrin"][slot]+" / SHM • CC BY 4.0 • resized") if world==0 else "The Met • CC0",
        "name":row[0],"period":row[1],"kind":row[2],"history":row[3],"source":row[4],"url":row[5]}
