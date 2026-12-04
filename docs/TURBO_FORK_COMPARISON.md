# Forza Painter FH6 — Turbo GPU Fork: Confronto con il Progetto Originale

Questo fork introduce **`forza-painter-turbo.exe`** (un motore nativo **Rust + OpenCL C** compilato in un singolo eseguibile standalone senza dipendenze SDK esterne) mantenendo **100% compatibilità** con il progetto originale (`forza-painter-fh6`), con `Region Paint`, con l'import in Forza Horizon 6 e con il motore legacy (`forza-painter-geometrize-go.exe`) sempre disponibile come fallback nella UI.

---

## 1. Confronto Architetturale e Funzionale

| Area | Progetto Originale (`Geometrize-Go`) | Questo Fork (`Turbo GPU v0.2.0`) | Vantaggio pratico per l'utente |
| --- | --- | --- | --- |
| **Utilizzo GPU** | Alterna CPU single-thread (sampling + mutazioni) e GPU (scoring): la GPU resta **ferma ~40–43% del tempo** su una singola immagine. | **Pipeline 100% residente in VRAM**: RNG `PCG32`, sampling, scoring, riduzione hill-climb (`reduce_hc_winners`, zero round-trip PCIe tra i round) e rasterizzazione su union bounding box girano interamente su GPU. | Satura davvero schede discrete (es. RTX 4080 SUPER) senza tempi morti CPU. |
| **Strategia di campionamento** | Campionamento casuale uniforme su tutto il canvas (serve `120k–350k` campioni/layer). | **Error-Weighted Importance Sampling** (`80%` guidato da griglia d'errore + prefix-sum CDF su GPU, `20%` esplorazione) + **Sobel Edge-Aligned Sampling** (`50%` allineato ai bordi) + protezione contorni trasparenti (`trans_dist` + `bleed_transparent_rgb`). | Meno campioni sprecati su sfondi già risolti; bordi netti, contorni PNG puliti e zero aloni sui bordi trasparenti. |
| **Ottimizzazione della forma (Hill-Climb)** | Mutazione casuale simultanea su tutti gli assi. | **Hill-Climb chirurgico a 6 round proporzionali**: corsie dedicate per sola posizione, sola dimensione, *one-edge-locked sliding*, sola rotazione/alpha, mutazione combinata e **Oklab RGB micro-polish** finale. | Ellissi agganciate al pixel sui bordi e colori più fedeli senza aloni sRGB. |
| **Parallelismo sulla singola immagine** | Strettamente **1 layer alla volta** (`K = 1`). | **Batching spaziale disgiunto (Top-K)**: accetta e raffina in parallelo fino a `8` ellissi non sovrapposte per step (con vincolo `hill_climb_pad = 48` rispettato anche durante il hill-climb). | Riduce drasticamente il numero di step sequenziali senza cuciture o artefatti di tiling. |
| **Efficienza del budget layer (3000 max FH6)** | Nessun riciclo garantito in tutte le fasi. | **Occlusion Culling lossless atomico su GPU** (al 60% e 88% sui run nuovi): rimuove i layer completamente coperti (`trasmittanza ≤ 0.4%`) e ricicla gli slot in dettagli nuovi. | Ogni layer conta davvero; qualità superiore a parità di layer (o stessa qualità con meno layer). |
| **Metrica di qualità** | `DeltaE` standard. | **Energia percettiva ibrida Oklab** (`d + 0.025·d²`) accelerata via `native_powr` SFU, griglia coarse a **4 livelli di alpha** (`64..255`) con raffinamento continuo `32..255` e fast-path opaco `alpha == 255`. | Massima velocità GPU mantenendo alta fedeltà cromatica (`DeltaE`) e nitidezza (`PSNR`). |
| **Stabilità & Preview su Windows** | Nessuna modifica. | **Retry/backoff sui lock di file Windows** (`os error 5`), salvataggio preview PNG **asincrono su thread dedicato**, preview non-fatale se bloccata e chunking kernel `< 50 ms` (anti-TDR). | Zero crash `Access is denied` e zero stalli GPU durante il polling della preview. |
| **Integrazione UI & Compatibilità** | Solo motore `forza-painter-geometrize-go.exe` + Classic UI Tkinter. | **Liquid Glass UI** (`pywebview` + WebView2) con **In-Game Vinyl Preview Modal**, selettore motore `GPU engine` (`Turbo GPU` / `Legacy`), supporto `-resume` coerente anche su immagini `< 768 px` e fallback automatico a Classic UI / Legacy. | Esperienza moderna con anteprima interattiva in-game e zero regressioni sui flussi esistenti. |

---

## 2. Benchmark Reali (NVIDIA GeForce RTX 4080 SUPER)

Misurati con [`tests/benchmarks/bench_generators.py`](../tests/benchmarks/bench_generators.py) sul profilo `c. balanced - good quality and speed.ini` (`1400×1400` per `logo`/`scene`, `1024×1024` trasparente per `sprite`):

| Test / Immagine | Originale (`Legacy`, 500 layer) | **Turbo v0.2.0 baseline (500L)** | **Turbo v0.2.0 ottimizzato (500L)** | Guadagno vs Originale (`Legacy`) |
| --- | --- | --- | --- | --- |
| **`bench_logo`** (`1400×1400`) | `70.36 s` · `28.04 dB` · `ΔE 2.46` | `2.26 s` · `29.21 dB` · `ΔE 0.87` | **`1.49 s` · `29.26 dB` · `ΔE 0.82`** | **47.2× più veloce**, **+1.22 dB PSNR**, **3.0× meno errore colore** |
| **`bench_scene`** (`1400×1400`) | `65.90 s` · `27.47 dB` · `ΔE 5.71` | `2.16 s` · `27.57 dB` · `ΔE 4.29` | **`1.51 s` · `27.48 dB` · `ΔE 4.30`** | **43.6× più veloce**, **+0.01 dB PSNR**, **25% meno errore colore** |
| **`bench_sprite`** (`1024×1024` alpha) | `43.19 s` · `32.84 dB` · `ΔE 0.50` | `1.97 s` · `34.57 dB` · `ΔE 0.18` | **`1.66 s` · `34.20 dB` · `ΔE 0.18`** *(1.42–1.50 s · 34.65 dB su seed multipli)* | **26.0× più veloce**, **+1.36 dB PSNR**, **2.8× meno errore colore** |

### Preset completo `balanced` (1800 layer a `1400×1400`)
- **`bench_logo` (1800 layer)**: **`4.46 s`** (`2.48 ms/layer`) — `PSNR = 29.99 dB`, `RMSE = 8.07`, `DeltaE = 0.34` (vs `6.53 s` in v0.2.0 baseline e ~4 minuti stimati sul motore originale).
- **`bench_scene` (1800 layer)**: **`4.06 s`** (`2.25 ms/layer`) — `PSNR = 32.06 dB`, `RMSE = 6.36`, `DeltaE = 1.75` (vs `6.05 s` in v0.2.0 baseline).

---

## 3. Build e Test del Fork

```powershell
# Test e build del motore nativo Rust + OpenCL
cargo test --manifest-path engine\Cargo.toml
cargo build --release --manifest-path engine\Cargo.toml
Copy-Item engine\target\release\forza-painter-turbo.exe bin\forza-painter-turbo.exe -Force

# Suite di test di contratto Python
.\.venv\Scripts\python.exe -m pytest tests/test_turbo_engine_contract.py -v
```
