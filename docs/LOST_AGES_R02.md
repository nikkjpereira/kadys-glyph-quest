# Lost Ages R02 — Brand and interaction foundation

Base: develop at 7fea8d0c9038f4f82c62694e4558b546887571d9.

## Scope
- Public title, tagline, shared semantic UI colors, button/heading/panel recipes; approved raster logo, menu background and launcher/splash exports.
- Keep Android package ID, internal project name, save path and schema 4 unchanged. Preview package remains separate. Version remains 0.7.5 until release coordination.
- Preserve all 48 puzzle definitions, 16 milestone identities, restoration and achievements. No level, match algorithm, ad or billing behavior changes.
- Shared goal HUD correctly uses collection targets or score targets in all aspect ratios. Landscape map persists quest mode, zero-hammer guard applies everywhere, collection tab/card hit boxes match drawing. Landscape settings gain two functional volume controls and explicit reset confirmation. Effects Back returns to settings after rotation.
- Genuine historical objects replace fictional names in the journal. Each slot maps to the same world and milestone. Every entry includes contextual date, object type, short original text and museum source. Historical religious beliefs and myth are described as beliefs, not evidence of supernatural powers.
- China is the current focus of the East Asia relic set, not a silent replacement of the existing mixed East Asian puzzle symbols. Arcane Archive is a cross-cultural theme, not a historical civilization.

## Catalog
| World index | Level 3 | Level 6 | Level 9 | Level 12 |
|---|---|---|---|---|
| 0 Norse | Mjölnir pendant | Unna's runestone | Merchant's weight | Viking gaming piece |
| 1 Egypt | Jasper scarab | Ankh amulet | Wedjat eye | Djed pillar |
| 2 East Asia | Jade bi disc | Bronze ding | Oracle bone | Han bronze mirror |
| 3 Arcane Archive | Talismanic scroll | Astrological bowl | Planispheric astrolabe | Amulet holder |

Details stored in scripts/relic_catalog.gd. Sources open in the system browser only on player request; journal text works offline. The generic crystal emblem is deliberately a placeholder until artifact-specific illustrations are produced, rather than inaccurately depicting a real object using old fictional art. Each artifact still needs a final historical/cultural review and original illustration with museum reference and rights review before commercial release.

## Verification
- Local Godot 4.8 source-only test tests/ui_r02.gd passes; it bypasses _ready and exercises handlers, catalog, and persistent save APIs. This partial checkout does not include the original gameplay textures/audio and is not a full build.
- Develop validation on draft PR: existing gameplay and reward regression tests, new UI test, actual 1200x1920 portrait tablet capture, landscape collection/journal/settings/reset captures.
- Full device visual inspection, Android metadata/signature/upgrade verification, complete redesign of gameplay HUD and visual effects, original artifact art and historical/cultural review remain pending. No production release.
