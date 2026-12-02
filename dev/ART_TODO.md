# Art checklist

Work down this list a few images a day. Tick a box (`[x]`) when the art is built into the addon. Any chat can pick this up: send the image, name the item, and it gets processed and pushed.

## Daily routine

1. Pick the next unticked items (top sections first).
2. Generate with whichever free tool still has room today: **Gemini** (best, can widen uploaded images), then **Leonardo** (150 tokens/day, its Canvas can extend images), then **Copilot**, then **Krea**.
3. Always attach a finished painting from `dev/art-src/` as the **style reference** (Ironforge or Darnassus match the set best).
4. Send the image to Claude with the item's name. Nearly-right images are fine: signatures, frames and edges can be fixed.

## The two prompts

**A. New art.** Paste this and replace `[SUBJECT]` with the item's subject line:

> Painterly oil-painting style World of Warcraft emblem art with visible brushstrokes, as if made by Blizzard concept artists, matching the reference image's style. [SUBJECT]. Centred, symmetrical composition, rich detail, dramatic lighting. Plain pure black background, square, soft vignette fading to black at the edges.

Negative / avoid: `people, figures, characters, hands, faces, statues of people, creatures, text, letters, logo, watermark, signature, frame, border, ring, vector art, flat colours, cartoon, asymmetrical, off-centre, blurry`

**New art is asked for as a 2:1 panorama** (add "Make it twice as wide as it is tall (a 2:1 panorama)" to prompt A) so it fills the banner. Wide art uses `wide = true` and a 2048x1024 source canvas.

**B. Widen an existing painting.** Upload the painting from `dev/art-src/` and paste:

> Extend this painting to a wide 2:1 panorama. Keep the centre exactly as it is and continue the scene naturally to the left and right in the same painterly style, lighting and colours. No frame or border. The far left and right edges fade softly into black.

---

## 0. Quick fix first (code only, no images)

- [x] **City districts show no art.** (Done in 4.2: districts show their capital's art, without the grand arrival.) Trade District, Valley of Strength, The Commons and the others have their own entries, so they skip the capital's painting. Make every district show its capital's art until it gets its own.

## 1. Widen the existing paintings (prompt B)

Capitals first. Every visit there shows off the art.

- [x] Stormwind City (`capital_sw.png`), done in 4.3 (`wide_stormwind.png`)
- [x] Ironforge, done in 4.4 as a new painting (`wide_ironforge.png`)
- [x] Darnassus (`capital_dn.png`), done in 4.7 (`wide_darnassus.png`)
- [x] Orgrimmar (`capital_og.png`), done in 4.3 (`wide_orgrimmar.png`)
- [x] Thunder Bluff (`capital_tb.png`), done in 4.6 (`wide_thunderbluff.png`)
- [x] Undercity (`capital_uc.png`), done in 4.4 (`wide_undercity.png`)
- [x] Karazhan / Deadwind Pass (`karazhan_tower.png`), done in 4.8 (`wide_karazhan.png`)
- [x] Gadgetzan / Tanaris (`gadgetzan.png`), done in 4.8 (`wide_gadgetzan.png`)
- [ ] Caverns of Time (`caverns_hourglass.png`)
- [ ] Stratholme, Scholomance (`plague_skull.png`); both Plaguelands got their own paintings in 4.11
- [x] Dalaran: wide painting with the dome (4.17)
- [ ] Forge: smithies and mines (`forge.png`)
- [ ] Alliance towns (`place_alli.png`)
- [ ] Horde towns (`place_horde.png`)
- [ ] Night elf towns (`place_nelf_town.png`)
- [ ] Alliance inns (`place_inn.png`)
- [x] Forest: replaced in 4.9 by seven zone paintings (`wide_elwynn`, `wide_hillsbrad`, `wide_feralas`, `wide_ashenvale`, `wide_teldrassil`, `wide_darkshore`, `wide_moonglade`)
- [x] Snowy peaks: replaced by per-zone paintings (4.11, Winterspring 4.12)
- [x] Plains: replaced by per-zone paintings (4.11, Mulgore 4.12)
- [x] Swamp: replaced by per-zone paintings (4.11, Dustwallow 4.12)
- [x] Jungle: replaced by per-zone paintings (4.11, Un'Goro 4.12)
- [x] Volcanic: replaced in 4.11 by `wide_searinggorge`, `wide_burningsteppes`
- [x] Haunted: replaced in 4.11 by `wide_duskwood`, `wide_tirisfal`, `wide_silverpine`
- [x] Fel: replaced by `wide_felwood` (4.12)
- [x] Coast: replaced by `wide_bootybay`, `wide_ratchet`, `wide_menethil`, `wide_theramore` (4.12)

## 2. Zones with no art yet (prompt A)

- [x] **Durotar** (done in 4.3, wide): a red-rock canyon road under a hot orange sky, spiked orcish watchtower and a Horde banner on the cliff, scrubby thornbushes, dust in the air
- [x] **Redridge Mountains** (done in 4.4, wide): a calm lake below red-roofed stone cottages and an arched stone bridge, autumn trees and rust-red ridges at sunset
- [x] **The Hinterlands** (done in 4.6, wide): lush green highland hills with crumbling troll ziggurats, a gryphon aerie tower on a crag, misty waterfall
- [x] **Badlands** (done in 4.8, wide): cracked red desert mesas and enormous ancient dragon bones half-buried in dust, a lone dwarven dig-site scaffold, harsh sun
- [x] **Blasted Lands** (done in 4.8, wide): the colossal Dark Portal, a towering ancient stone gateway glowing with swirling green energy, in a blood-red ash wasteland under a burning sky
- [x] **Stonetalon Mountains** (done in 4.12, wide): towering grey peaks with a giant ancient tree on the summit, and a scarred valley below with goblin logging machines and stumps
- [x] **Thousand Needles** (done in 4.12, wide): towering thin rock spires rising from a canyon floor, rope bridges and wooden platforms between the needle tops, golden haze
- [ ] **Desolace**: a bleak grey wasteland of cracked earth and giant bleached kodo skeletons, distant centaur tents and pale dust storms
- [ ] **Azshara**: an autumn coast of red and gold trees around ruined elegant night elf marble columns, crashing turquoise sea
- [ ] **Silithus**: an alien desert of hardened amber hives and jagged insect spires, a glowing scarab gong and swarming dust under a bruised violet sky
- [ ] **Shen'dralas** (Dire Maul's Highborne ruins): elegant ancient Highborne arches and broken marble stairs overgrown with blue-glowing vines, arcane runes faintly lit
- [ ] **Mount Hyjal** (Forever): *describe what Forever's Hyjal looks like and the subject gets written*
- [ ] **Riverglades** (Forever): *describe it*
- [ ] **Zephras Isle** (Forever): *describe it*
- [ ] **Darkspear Islands** (Forever): troll huts on stilts over turquoise shallows, carved tiki totems, palm trees and torches at dusk

## 3. Towns and places with no art (prompt A)

- [ ] **Horde inn** (for all Horde inns): a rough orcish tavern with a fire pit under a hide roof, spiked wooden beams, a blood-red Horde banner, tankards and roast meat on a crude table, warm firelight
- [ ] **Northshire Abbey**: a peaceful stone abbey with a tall bell tower in a green forest valley, morning light, a small vineyard
- [ ] **Everlook**: a snowy goblin trading town of wooden buildings and smoking chimneys inside a stockade, lanterns glowing in the blue dusk
- [ ] **Light's Hope Chapel**: a small white stone chapel glowing with holy golden light on a hill in the blighted Plaguelands, dead trees and green fog around it
- [ ] **Shimmering Flats**: a vast white salt flat with a goblin racing track, mirages and heat shimmer, distant needle-shaped rock spires
- [ ] **Deeprun Tram**: an underground gnomish tram station of riveted brass and stone, a tram car on rails disappearing into a glowing tunnel

## 4. Capital districts (prompt A, after the quick fix in section 0)

Each would replace its capital's painting inside that district.

**Stormwind:**
- [ ] Trade District: a busy stone market street with blue-awninged shops, hanging signs and canal bridges
- [ ] Cathedral Square / Cathedral of Light (one painting): the grand white cathedral with tall spires and stained-glass windows glowing gold, a fountain in the square
- [ ] Mage Quarter: a violet-lit square under a tall wizard tower with floating arcane runes and glowing lamps
- [ ] SI:7: a shadowy courtyard with a narrow stone building, hooded lanterns and hidden daggers, moonlight and fog
- [ ] Old Town: weathered stone houses and a tavern sign in the evening, lanterns on cobbled streets
- [ ] Stormwind Keep: the throne hall with blue banners, tall windows and golden light
- [ ] Stormwind Harbor: stone docks with tall ships at sunset, seagulls and crates
- [ ] The Park: a quiet green park with a stone gazebo and old trees by the canal
- [ ] The Canals: blue canals between white stone walls, small bridges and reflections
- [ ] Valley of Heroes: the stone bridge into Stormwind lined with tall pillars and blue banners
- [ ] The Slaughtered Lamb: a dark cellar tavern with candles, a hidden staircase down and a purple summoning circle

**Ironforge:**
- [ ] The Commons: a vast dwarven hall with an enormous stone ring road, lamps and banners
- [ ] The Mystic Ward: a quiet mystical hall with braziers of blue fire and carved runes
- [ ] Hall of Explorers: a grand library hall with a giant dinosaur skeleton, maps and globes
- [ ] Tinker Town: a cluttered gnomish workshop district of gears, pipes, steam and blinking lights
- [ ] The Military Ward: an armoury hall with racks of axes and shields and battle banners
- [ ] Hall of Thanes / throne: the great throne room with the forge glow and carved stone kings

**Orgrimmar:**
- [ ] Valley of Strength: covered by the current painting, so it just needs the district fix
- [ ] Valley of Spirits: troll huts and glowing shamanic totems by a pool, green smoke
- [ ] Valley of Wisdom: tauren tents and a great totem on a high hill, sunset
- [ ] The Drag: a narrow canyon street of orcish shops, hanging hides and torches
- [ ] Cleft of Shadow: a dark cave street lit by green and purple fire, shadowy doorways
- [ ] Grommash Hold: the great hall with a central fire, war banners and a skull throne

**Undercity:**
- [ ] The Apothecarium: green chemistry vats and glowing flasks, bubbling tubes
- [ ] The Magic Quarter: a circular hall with purple arcane light and floating books
- [ ] The War Quarter: dark armoury vaults with weapons and cages
- [ ] Royal Quarter: the throne room of the Banshee Queen, purple banners, a cold blue glow
- [ ] Trade Quarter: a circular market of stone stalls around the slime canal

**Thunder Bluff:**
- [ ] Elder Rise: a sacred mesa with a great carved totem and a glowing spring
- [ ] Spirit Rise: a misty mesa with spirit totems and floating blue lights
- [ ] Hunter Rise: hunting lodges with trophies, a great totem and the canyon below

**Darnassus:**
- [ ] Temple of the Moon: covered by the current painting, so it just needs the district fix
- [ ] Cenarion Enclave: druid groves around a giant tree with glowing green moonwells
- [ ] Warrior's Terrace: a training ground with weapon racks and purple banners under huge trees
- [ ] Craftsmen's Terrace: elegant night elf workshops and lanterns over a pond

## 5. Dungeons (prompt A, one at a time)

Each currently shows its zone's colours with no painting.

- [x] Ragefire Chasm (4.19): a fiery cave beneath Orgrimmar, lava pools and cultist candles
- [x] Wailing Caverns (4.19): lush glowing-green caves with waterfalls and huge ferns
- [x] The Deadmines (4.19): a pirate ship (the Defias juggernaut) docked in a huge underground cavern, mine carts and lanterns
- [x] Shadowfang Keep (4.19): a dark castle on a cliff under a full moon, wolf banners
- [x] Blackfathom Deeps (4.19): sunken night elf ruins in deep blue water, glowing statues
- [x] The Stockade (4.19): a grim stone prison corridor with barred cells and torches
- [x] Gnomeregan (4.19): a ruined gnomish city of pipes and gears, toxic green radiation glow
- [x] Razorfen Kraul (4.19): giant thorny bramble tunnels with quilboar totems
- [x] Scarlet Monastery (4.19): a crimson-bannered stone monastery with a chapel and graveyard
- [x] Razorfen Downs (4.19): bramble mounds under a grey sky, bones and undead lights
- [x] Uldaman (4.19): an ancient titan vault with huge stone doors and glowing runes
- [x] Zul'Farrak (4.19): a sandstone troll city with stepped pyramids and tiki idols in the desert
- [x] Maraudon (4.20): a crystal cavern with purple and green waterfalls and giant roots
- [x] Sunken Temple (Atal'Hakkar) (4.20): a half-sunken troll temple in a misty swamp lake
- [x] Blackrock Depths (4.20): a vast dwarven fire city inside a mountain, lava rivers and an anvil throne
- [x] Blackrock Spire (4.20): a towering black fortress spire over lava with dragon banners
- [x] Dire Maul (4.20): covered by Shen'dralas above, or its own Highborne gate painting
- [x] Scholomance and Stratholme (4.20, own paintings): already have the plague skull, but could get their own paintings later

## 6. Raids (prompt A)

- [x] Molten Core (4.20): a vast lava cavern with obsidian pillars and a fire elemental glow
- [x] Onyxia's Lair (4.20): a smoky cave with a huge pile of gold and dragon eggs, red glow
- [x] Blackwing Lair (4.20): a black dragon lair of dark stone, chained cages and green experiments
- [x] Zul'Gurub (4.20): a jungle troll temple city with a giant blood-red serpent idol
- [x] Ruins of Ahn'Qiraj (4.21): sandstone ruins and qiraji obelisks before a great scarab wall
- [x] Temple of Ahn'Qiraj (4.21): a colossal alien temple of chitin and gold with glowing eyes
- [x] Naxxramas (4.21): a dark floating necropolis ziggurat in a green sky over the Plaguelands

## 7. Battlegrounds (prompt A, Alliance and Horde versions)

- [ ] Warsong Gulch, Alliance: a night elf stronghold gate among Ashenvale trees, Silverwing flag
- [ ] Warsong Gulch, Horde: an orcish lumber mill gate with Warsong flag and spiked palisade
- [ ] Arathi Basin, Alliance: a farm stable and blacksmith in golden fields, League banner
- [ ] Arathi Basin, Horde: the same fields with Defilers banners and smoke
- [ ] Alterac Valley, Alliance: Dun Baldar, a dwarven snow fortress with Stormpike banners
- [ ] Alterac Valley, Horde: Frostwolf Keep, an orcish snow keep with wolf banners

## 8. Forever-only instances (describe what each looks like first)

- [x] City of Dalaran (4.17)
- [x] The Drowned City (4.21)
- [x] Krol'dok Stronghold (4.21)
- [x] Alcaz Prison (4.21)
- [x] Blackmaw Hold (4.21)
- [x] Shaper's Terrace (4.21)
- [x] Barrow Deeps (4.21)
- [ ] Hyjal Summit
- [x] Ruins of Lordaeron (4.21)
- [x] Excavation Site: Wetlands (4.21)

---

## Already done (for reference)

Painted art in the addon now: the six capitals (with grand arrival); plague skull; forge and grand forge (13 smithy and mine spots); Dalaran crystal; Karazhan; Caverns of Time hourglass; Gadgetzan; and the general scenes forest, moonlit forest, snowy peaks, plains, swamp, jungle, volcanic, haunted, fel and coast; Alliance banner (9 towns), Horde banner (17 towns), night elf towns (10), Alliance inns (5).

## Wide per-zone paintings (4.11 / 4.12)

Done: every zone in dev/PROMPTS.md plus Mount Hyjal. The Riverglades, Shen'dralas and Zephras Isle followed in 4.16. Every outdoor zone now has its own painting.
