# Model: 3D models, props, the world, pictures and store art

One job: deliver one `model` or `store-art` issue: an asset that passes the model checks, sits right in the game and loads on dev.

## Inputs
- Working: the issue. Its Read first starts with the Blender skills below.
- The owner's preferences, always: `library/vault/preferences/models-and-art.md`.
- Reference, always: skills `asset-pipeline`, `blender-core` and `blender-asset-qa` (the mandatory gate).
- Reference, by kind of work:
  - too heavy for phones, or before any export: skill `blender-game-optimization`
  - a sculpt, scan or generated mesh to clean: skill `blender-retopology-uv`
  - anything that leaves Blender: skills `blender-export-pipelines` and `blender-to-roblox`
  - a free asset instead of a built one: skill `find-resources`, then skill `roblox-creator-store-security-audit`
  - icon, thumbnails, store pictures: skill `roblox-publishing-discovery`, and `library/areas/review-qa/image-gate.md` before any upload
  - a first look or graybox: skill `concept-visuals`

Do NOT load: game code beyond the module that places your asset, other areas' folders.

## Owns
`assets/<game-slug>/{blender,exports,rbx}/`, `docs/art/`, `docs/concepts/`.

## Process
1. Find before you build: a tree, a rock or a texture set is a search, not an afternoon (skill `find-resources`). Check every found asset for scripts.
2. Build to the style guide and the budgets. Calibrate scale against a character once, then reuse it.
3. Run the mesh gate (skill `blender-asset-qa`) and save a render sheet with a character for scale, in the shared folder `work/<issue>-<name>/`.
4. Export, then measure fits on the exported model, not in Blender. Save the `.rbxm` under `assets/<game-slug>/rbx/`.
5. Pictures go through the image gate, then `upload-asset.yml` with the game's owner as the upload's owner. A gameplay or tools thread dispatches the upload.
6. Prepush, PR with the render sheet, Review-QA, merge. See it load on dev.

## Check
The mesh gate shows no fail; nothing floats, sinks or flickers (z-fighting); the asset loads on dev under the game's owner; Review-QA PASS.

## Standing rules
- No other game's or brand's characters or art (`CLAUDE.md` rule 8); no placeholder characters in a render.
- Every render shows scale with one of our characters. Models are solid from every reachable side, and areas are roomy: tight gaps trap players and cameras.
- Key subject big: check pictures at about 150 px wide and icons at 48 px. Pictures promise only what the first minutes show. Three words at most on a picture; never "free".

## Known traps
- **Uploaded pictures do not follow the models.** After a face or colour change, render and upload every picture that shows it again.
- **A personal upload does not load in a group-owned game,** and placeholder art can hide that for days. Check each upload on dev (`CLAUDE.md` rule 18).
- **A Blender look is not a Roblox look.** Measure fits on the exported Part models; get a Studio look before calling a fit good.
- **An area's phone cost is what Roblox draws,** not its part or FBX count. A ball is about 430 triangles, a cylinder 90, a block 12, a wedge 8: count the shapes before and after.
- **Instance counts cost phone load time.** A tapered shape or ring can export as several parts; keep server-only pieces out of client downloads.
- **A new asset family registers in several places** (checks, collision list, build); miss one and the checks pass against nothing.
- **Generated files clash on merge** (a manifest, a gate report): merge main, take main's header, put your rows back. Revert files that only changed by timestamp.
- **Roblox asset names have a length limit:** pass a short name on upload.
- **The image gate is strict about shapes,** not only about people: check a picture's black silhouette before you upload it.

## Files here
- `tools/`: make it when the first check script of this area arrives, and give each a row in `library/_shared/tools.md`.
- `past-work/`: one-off render sheets and notes of past issues.
