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

## R02 final polish
- Render the approved horizontal lockup from its visible source region instead of the transparent outer canvas. Fit larger, proportion-preserving header boxes on phone, portrait tablet and landscape; leave navigation and HUD positions unchanged.
- Relic reveal and journal detail use the Lost Ages menu scene, never old world/gameplay backdrops. Apply the dimming uniformly before logical-layout scaling so tablet margins cannot expose an unrelated backdrop. Preserve the existing reward acknowledgment, source links and save flow.
- Extend the UI regression to check background selection in all four worlds and proportional logo geometry. Capture relic reveal/detail in portrait tablet as well as phone/landscape, and capture landscape gameplay.
- CI font fetching retries temporary failures and caches licensed fonts; the baseline uses the same cached fonts for upgrade tests.

## Acceptance gates
- Validate develop workflow: existing gameplay, fair Quest, reward, special gem and optional rescue tests; R02 UI regression; phone/tablet/landscape screenshots. Inspect the updated Home, gameplay and journal screens.
- Build Android APK workflow on the R02 PR: debug export, v1/v2/v3 signatures, alignment and preserved package ID/version; old baseline save fixture restored by current source; install old and update to current using a single temporary debug key on Android 16, verify active quest, relics, effects, preferences and progression. The production preset and package identities remain unchanged.
- Evidence and final acceptance are recorded on PR #1. A pass on the temporary debug pair is not proof of signing with the production or Preview release key.

## Not in R02 acceptance / commercial release gates
- Original artifact-specific art and final historical/cultural and image-rights review; the neutral emblem remains an intentional placeholder.
- Remaining gameplay HUD/material/VFX redesign, monetization and new world content.
- Physical device/store verification, production/Preview release signing, release-specific installed-app upgrade and distribution. No production release is created by R02.
