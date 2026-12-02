# Notes for Claude (from Rose)

These apply to every chat that works on this repository.

- **Rose updates her addons with GitHub Desktop** (Fetch origin, then Pull origin, then `/reload` or a game restart). There is no automatic updater, and she doesn't want one.
- **Never add anything that runs on its own or runs downloaded code**: no scheduled tasks, no background updaters, no `Invoke-RestMethod`/`irm` piped into `scriptblock`/`iex`, no hidden PowerShell, no `-ExecutionPolicy Bypass` installers. On 2026-12-01 an hourly updater built that way was blocked by Windows Defender as a Trojan, and it was removed from all her repos.
- **Keep the addon installable from a GitHub Desktop clone.** The addon files sit at the top of the repo, so it is cloned straight into `_forever_\Interface\AddOns\ZoneTitleBanner`.
- **Other chats push here too.** Fetch before you push, rebase your commits on top, and never force-push over someone else's work. The release workflow may add "Version x.y.z [skip ci]" commits after a push.

## This addon

- WoW: Forever (1.60.1, `## Interface: 16001`), Lua 5.1. Load order: `Data_Lore.lua`, `Data_Looks.lua`, `ZoneTitle.lua`.
- **Lua's 200-local limit per function bit us before** ("main function has more than 200 local variables"). Keep top-level `local`s in `ZoneTitle.lua` low: put tables on `ns`, and keep the painted-art system inside its `do ... end` block. Check with `python3 dev/tools/countlocals.py ZoneTitle.lua` (top level, now about 155) and remember the art block adds its own locals on top (peak about 178). `dev/tools/luacheck.py` catches unbalanced blocks and unknown names (it has known false positives for `local x = ...; x:...` on one line).
- **Music:** `music/*.mp3` is Rose's own copy (Dune music for Tanaris sandstorms). It is gitignored. Never commit music files.
- **Art:** Claude can't generate images. Paintings are now made as 2:1 panoramas (`wide = true`, 2048x1024 source) so they span the banner; older square ones show "wings". Rose generates paintings with free tools (Gemini, Copilot, Krea, Perchance) from prompts Claude writes; originals are in `dev/art-src/`. `dev/tools/*.py` turn them into the TGA layers in `media/` (cut-outs, flipbook atlases, masks). Paths inside those scripts point at the old work folders; adjust them before reuse. Every `media/art_*` texture has a 2px transparent border (per cell in flipbook atlases) to stop edge bleeding; keep that when adding art.
- **Art textures are BLP, not TGA** (4.13/4.14): every `art_*` texture of 128px or more is BLP2 DXT5 with mipmaps (per cell for scene-flip atlases); emblems, particle sprites and the raven atlas stay TGA. Build scripts still write TGA; run `python3 dev/tools/to_blp.py` afterwards so they are converted and the TGA deleted. The Lua names textures without an extension, so nothing else changes.
- Painted art is data: `ns.ART.<key>` in `ZoneTitle.lua` (most use the shared `kind = "scene"` engine: base painting, `flips`, `lights`, `parts`, optional `beam`, `arrival` for capitals) and `ns.ART_ASSIGN` / `ns.ART_TINT` / `ns.CAPITALS` in `Data_Looks.lua`. General scenes are never assigned to capital cities; capitals get their own art (`capital = true`). Dungeons get their own art, one at a time.
