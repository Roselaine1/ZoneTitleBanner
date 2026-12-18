# ZoneTitleBanner (WoW: Forever 1.60.1)

Replaces the plain zone text with a cinematic banner: a unique title for every zone, town and dungeon, live weather and time of day, and animated painted art for most of the world.

## Installing and updating (GitHub Desktop)

1. Close WoW. Move any old `ZoneTitleBanner` folder out of `_forever_\Interface\AddOns` (the clone needs that name free). Keep your `music\dune.mp3` somewhere safe to copy back in.
2. In GitHub Desktop: **File > Clone repository**, pick `Roselaine1/ZoneTitleBanner`, and set **Local path** to `...\_forever_\Interface\AddOns\ZoneTitleBanner` (exactly that name).
3. Copy your `dune.mp3` back into `ZoneTitleBanner\music\`. It stays out of GitHub, and pulling never touches it.
4. **To update:** open GitHub Desktop, pick ZoneTitleBanner, click **Fetch origin**, then **Pull origin**, then `/reload` in game. When new art files arrive, restart the game instead, because WoW only picks up new textures on a restart.

Without GitHub Desktop: download `ZoneTitleBanner-v….zip` from the [latest release](https://github.com/Roselaine1/ZoneTitleBanner/releases/latest) and unzip it so the `ZoneTitleBanner` folder lands in `_forever_\Interface\AddOns`.

## Using it

- **Left-click** the minimap button to replay the banner for where you are.
- **Right-click** it for the options window. Tour all the painted art, pick any place from the list to preview it, try every time of day and weather, test weather alerts and the Tanaris music, and change the font, size, art size, height and how long the banner stays.
- Slash commands still exist (`/zonebanner`) but nothing needs them.

## What's in it

- **Painted, animated art** for 26 scenes:
  - **Hero pieces:** the plague skull (Plaguelands, Stratholme, Scholomance), the forge for smithing and mining spots (grander in the Great Forge and the Black Anvil), the Dalaran crystal, Karazhan, the Caverns of Time hourglass and Gadgetzan (Tanaris).
  - **Landscapes:** forest, moonlit night elf forest, snowy peaks, plains, swamp, jungle, volcanic, haunted, fel-scarred and coast. Each zone gets its own colour wash.
  - **Places:** Alliance and Horde banners for towns and outposts, night elf towns, and Alliance inns.
  - **All six capitals**, each with a grand arrival: a burst of light, the banners whip up, the title shines twice, and the banner lingers while the city music swells.
- **Cinematic motion:** a slow camera push with three depth layers (parallax), and a soft dissolve on the way out.
- **Living paintings:** they darken and turn blue at night (lights glow brighter), warm at dusk, dim in rain and storms, wash out in fog, turn dusty in sandstorms, and light up with lightning.
- **Wide banners:** each painting's colours spread out across the banner behind it.
- **Your own zone music:** put `dune.mp3` in `music\` and it plays in Tanaris during sandstorms (see `music\README.txt`).

## For developers

`dev/` holds the original paintings and the scripts that turn them into the animated layers in `media/`. It's left out of the release zip. See `CLAUDE.md` for how the art system fits together.

## Code checks

`python3 dev/tests/run.py` (needs `pip install lupa`) loads the addon in a fake WoW client and shows every painted zone's banner, by day and night and in each weather. Every push runs `.github/workflows/checks.yml`: `python3 dev/checks/lua51_check.py .` (nothing newer than the game's Lua 5.1), `luacheck .` (unused variables and functions; settings in `.luacheckrc`) and `python3 dev/checks/dead_exports.py . dev` (functions shared between files that nothing calls). These files are copies: the one copy lives in StealthCombatUI's `shared/` folder, and `shared/sync.py` updates them here.
