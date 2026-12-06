<p align="center">
  <img src="https://github.com/user-attachments/assets/d4f48f71-d76e-4ffe-9fb1-0b075d79bf05" alt="forza-painter FH6 logo" width="720">
</p>

<h1 align="center">forza-painter FH6</h1>

<p align="center">
  <strong>Image to Forza Horizon 6 Vinyl Group generator and importer.</strong>
</p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.zh-CN.md">中文</a> ·
  <a href="README.ko-KR.md">한국어</a>
  <a href="README.es-MX.md">Español</a>
</p>

<p align="center">
  <code>v2.0.0</code> · <code>Windows</code> · <code>Forza Horizon 6</code> · <code>GPU/OpenCL</code> · <code>One-file EXE</code>
</p>

<p align="center">
  <a href="https://github.com/bvzrays/forza-painter-fh6/graphs/contributors">
    <img src="https://contrib.rocks/image?repo=bvzrays/forza-painter-fh6" alt="Contributors" />
  </a>
</p>

Convert PNG/JPG/BMP images into Forza Horizon 6 Vinyl Group layers. The app handles generation, preview, and import in one desktop window; normal users do not need Python, `.venv`, batch files, or manual memory addresses.

> **Download the EXE:** get `forza-painter-fh6-enhanced-v2.0.0.exe` from [Releases](https://github.com/alekz37/forza-painter-fh6-enhanced/releases) and run it directly.
> **Turbo GPU Fork (`forza-painter-turbo`):** this fork includes a native Rust + OpenCL GPU generator (20x–31x faster on RTX 4080 SUPER with higher PSNR and lower DeltaE per layer) while keeping the legacy generator as fallback. See [docs/TURBO_FORK_COMPARISON.md](docs/TURBO_FORK_COMPARISON.md) for the full comparison and benchmarks.
> **Preset Market:** browse shared images, presets, and JSON packages at https://painter6.com or use the new in-app market banner.
> **If the result looks blurry:** raise `Random samples` first. Values above **200000** usually make a major quality difference; higher values are clearer but take much longer to generate.
> **Import can take time:** v1.4.1+ tries multiple FH6 template locators and can spend up to 5 minutes finding the safe layer table. Keep FH6 in Vinyl Group Editor, do not switch menus, and export a detailed log if it still fails.
| What it does | Details |
| --- | --- |
| Generate JSON | Convert images into geometry JSON with the bundled GPU/OpenCL generator. |
| Preview output | Show source and generated geometry previews inside the app. |
| Import to FH6 | Import JSON into the currently open FH6 Vinyl Group Editor. |
| Safe FH6 workflow | Auto-locate and verify the editable layer table before writing. |
| Full-shape import/export | Experimental type-code import on the Import page and current-group export on the Export page. |
| Preset Market | Open https://painter6.com from the app to browse shared images, presets, and JSON packages. |
| Update check | Check for new versions on startup and show changelog notes when available. |

## Quick Start

1. Download `forza-painter-fh6-enhanced-v2.0.0.exe` from [Releases](https://github.com/alekz37/forza-painter-fh6-enhanced/releases).
2. Put the EXE in a normal writable folder, for example `Desktop\forza-painter-fh6`.
3. Double-click the EXE. For FH6 import, run it as administrator if Windows blocks process access.
4. In FH6, open `Create Vinyl Group` / `Vinyl Group Editor`, load a sphere template, then `Ungroup` it.
5. In the app, generate JSON, open the `Import` page, enter the exact template layer count, then import.

Do not download GitHub's automatic `Source code` ZIP unless you are developing the project. Normal users only need the `.exe`.

## Preview

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/app-import-preview.png" alt="App import page"><br>
      <strong>App import page</strong>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/fh6-template-ready.png" alt="FH6 template ready"><br>
      <strong>Template ready in FH6</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/fh6-import-result.png" alt="FH6 import result"><br>
      <strong>Imported result</strong>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/fh6-car-applied.png" alt="FH6 car applied result"><br>
      <strong>Applied to car</strong>
    </td>
  </tr>
</table>

## Generate JSON

1. Open the `Generate JSON` page.
2. Click `Add images` and choose PNG/JPG/BMP images.
3. Select a quality preset.
4. Optional: pick a `Graphics card`. `Automatic (best GPU)` lets the generator choose; select a card to pin generation to it, for example to keep it off the GPU that runs the game.
5. Optional: raise `Parallel images` when several images are queued. See [Parallel images](#parallel-images) below.
6. Optional: enable `Use custom settings` to change output layers, resolution, random samples, and mutated samples.
7. Click the fixed bottom `Start generating` button.
8. Wait for the preview and logs to update.

Generated JSON and checkpoints are saved beside the app in `out/<image name>/<extension>/`. Original images used for generation are backed up in `image/<extension>/`. For example, `logo.png` outputs go to `out/logo/png/`, while `logo.jpg` outputs go to `out/logo/jpg/`.

One image can generate multiple checkpoint JSON files. Prefer the highest-layer JSON that matches your template; for example, use `image.3000.json` or the final `image.json` with a 3000-layer template. Importing a 500-layer JSON into a 3000-layer template will look blurry.

### Parallel images

The generator alternates a single-threaded CPU phase (picking candidate shapes) with a GPU phase (scoring them), so a single run leaves the GPU idle for roughly 40% of every layer. Running several images at once fills those gaps.

| Parallel images | Throughput |
| ---: | --- |
| 1 | baseline |
| 2 | ~1.5x |
| 3 | ~1.9x |

Measured on an RX 9070 XT. This only helps when more than one image is queued — a single image takes the same time at any setting. Above 1, the per-layer ETA is replaced by an image counter and each log line is prefixed with the image name. Each parallel job is a separate generator process with its own copy of the image on the GPU, so keep an eye on VRAM with high `maxResolution` presets.

| Preset | Output layers | Random samples | Use case |
| --- | ---: | ---: | --- |
| extremely fast | 500 | 30000 | Quick composition checks |
| fast | 1000 | 60000 | Quick usable drafts |
| balanced | 1800 | 120000 | Recommended default |
| slow | 2500 | 220000 | Final quality; starts using the 200k+ quality range |
| super slow | 3000 | 350000 | Best clarity, very slow |

## Import JSON

1. Start FH6 and keep `Vinyl Group Editor` open.
2. Load or create a template made from many simple sphere layers.
3. `Ungroup` the template and remember the exact in-game layer count.
4. In the app, open `Import`, click `Refresh`, and select `forzahorizon6.exe`.
5. Enter the exact template layer count.
6. Add the generated `.json`, or click `Use generated JSON`.
7. Leave advanced address fields empty and click `Import JSON`.

FH needs 4 extra boundary layers to save the cover and apply bounds correctly. Example: a 1000-layer JSON should use at least a 1004-layer template; a 3000-layer template can import about 2996 drawable shapes.

## Experimental Full-Shape Import/Export

v1.8.1 adds a new Region Paint tab for iterative region-focused painting; v1.8.0 adds FH6 type-code JSON research support directly to the main workflow: import full-shape/type-code JSONs from the `Import` page, and export the current editable FH6 group from the `Export` page.

Use this only for full-shape JSONs. Normal generated ellipse JSON should still use the regular `Import` page.

- Export is read-only and validates the editable FH6 layer table before writing JSON.
- Import auto-detects full-shape/type-code JSONs from the normal JSON list and expects a saved/reopened plain white circle template, usually 3000 layers, ungrouped before import.
- Supported full-shape JSON markers include `type_word`, `shape_word`, FH6 full type codes, Kloudy/Fabric handmade JSON fields, font-shape fields, and simple primitive names like `Circle`, `Square`, `Triangle`, and `Ellipse`.
- Type-code JSON previews use bundled FH6 vinyl vertex resources, so multi-shape JSONs from the new exporter and Kloudy/Fabric-style handmade JSONs can be previewed without rectangle fallbacks.
- Mask layers are previewed as transparent cutouts against already drawn lower layers; FH6 UI thumbnails may still show the mask shape itself.
- After full-shape import, save and reopen the vinyl group before judging the result; FH6 can keep showing stale live template resources in the current editor.
- If full-shape import/export fails, the app shows a direct reminder for the important FH6/editor/template checks. Use `Export full-shape report` only when you need to send debug data.
- The importer writes only stable visual fields and the 16-bit shape word at layer offset `0x7A`.
- It does not copy volatile FH6 resource pointers such as `0xA8`.
- After import completes, save and reload the FH6 vinyl group before judging stale UI thumbnails.

## Experimental Region Paint

Region Paint is an iterative painting workflow that generates a base layer pass across the whole image, then lets you select regions (using Rectangle or Ellipse tools) and refine only those areas with additional layers.

- Add a single image, choose a Quality Profile (which sets the Total budget from `stopAt`), and adjust First-pass and Region layers.
- Click `Start First Pass` to generate base layers. A preview appears on the right canvas.
- Use the Rectangle or Ellipse tool on the left canvas to draw a selection region. The red overlay shows your selection.
- Check the `Exclude Mode` checkbox to draw exclusion zones (shown as a semi-transparent **black** overlay) instead. Use the `Toggle Include/Exclude` button to switch a selected shape between include and exclude. When include and exclude shapes overlap, exclude takes priority — `Paint Selected Region` will generate layers everywhere *except* the excluded areas.
- Click `Paint Selected Region` to add more layers only inside that region. Repeat for each area.
- After all passes, use `Open Result Folder` or `Save Result JSON` to get the final `base.json`.
- Import the result JSON using the `Import` tab — same workflow as standard generation.
- The remaining budget is shown next to `Remaining`. Each region pass consumes layers from this budget.

## Important Rules

- The FH6 template must be ungrouped before import.
- The layer count in the app must exactly match the game.
- Do not switch game menus while importing.
- After restarting FH6, reloading the template, or changing layer count, import again with the new correct count.
- If JSON has fewer layers than the template, unused template layers are hidden.
- If JSON has more layers than the template, extra shapes are trimmed.
- Transparent PNG backgrounds are not imported as visible backgrounds.

## Runtime Files

The one-file EXE extracts its internal files temporarily and stores normal runtime data outside the EXE. The app shows the exact paths in the startup log.

Expected external folders beside the EXE:

- `runtime/`: logs, generated session data, and temporary app files.
- `webui-data/`: local browser/UI cache.

These folders can be deleted when the app is closed if you want to reset local runtime data.

## Troubleshooting

- **EXE will not import into FH6:** close the app and run the EXE as administrator.
- **GPU/OpenCL error:** update NVIDIA/AMD/Intel graphics drivers. The bundled generator uses OpenCL.
- **Graphics card list is empty or a card is missing:** the app lists the cards the OpenCL ICD loader reports. Update the graphics drivers, then click `Refresh GPUs`. Intel GPUs can be listed but not pinned, because the Intel runtime exposes no device selector.
- **Template cannot be located:** confirm you are in Vinyl Group Editor, the template is ungrouped, the layer count is exact, and the menu was not changed during scanning.
- **Imported result is blurry:** use a higher-layer JSON or increase `Output layers` / `Random samples`.
- **Need help debugging:** use `Export detailed log` in the app and attach the log to an issue.

## Resources

- Import walkthrough video: https://www.bilibili.com/video/BV1hG5Z6nENZ
- Preset Market: https://painter6.com
- Bundled GPU generator source/reference: https://github.com/zjl88858/forza-painter-geometrize-gpu
- Full changelog: [CHANGELOG.md](CHANGELOG.md)

## Changelog

Only versioned release entries are kept here. See [CHANGELOG.md](CHANGELOG.md) for the app update prompt changelog.
