# Forza Painter FH6 — Turbo GPU Fork: Confronto con il Progetto Originale

Questo fork introduce **`forza-painter-turbo.exe`** (un motore nativo **Rust + OpenCL C** compilato in un singolo eseguibile standalone senza dipendenze SDK esterne) mantenendo **100% compatibilità** con il progetto originale (`forza-painter-fh6`), con `Region Paint`, con l'import in Forza Horizon 6 e con il motore legacy (`forza-painter-geometrize-go.exe`) sempre disponibile come fallback nella UI.

---

## 1. Confronto Architetturale e Funzionale

| Area | Progetto Originale (`Geometrize-Go`) | Questo Fork (`Turbo GPU v0.2.0`) | Vantaggio pratico per l'utente |
| --- | --- | --- | --- |
| **Utilizzo GPU** | Alterna CPU single-thread (sampling + mutazioni) e GPU (scoring): la GPU resta **ferma ~40–43% del tempo** su una singola immagine. | **Pipeline 100% residente in VRAM**: RNG `PCG32`, sampling, scoring, hill-climb e rasterizzazione girano interamente su GPU. | Satura davvero schede discrete (es. RTX 4080 SUPER) senza tempi morti CPU. |
| **Strategia di campionamento** | Campionamento casuale uniforme su tutto il canvas (serve `120k–350k` campioni/layer). | **Error-Weighted Importance Sampling** (`80%` guidato da griglia d'errore + prefix-sum CDF su GPU, `20%` esplorazione) + **Sobel Edge-Aligned Sampling** (`38%` allineato ai bordi). | Meno campioni sprecati su sfondi già risolti; bordi netti, scritte e linee diagonali risolti con meno layer. |
| **Ottimizzazione della forma (Hill-Climb)** | Mutazione casuale simultanea su tutti gli assi. | **Hill-Climb chirurgico a 6 round proporzionali**: corsie dedicate per sola posizione, sola dimensione, *one-edge-locked sliding*, sola rotazione/alpha e **Oklab RGB micro-polish** finale. | Ellissi agganciate al pixel sui bordi e colori più fedeli senza aloni sRGB. |
| **Parallelismo sulla singola immagine** | Strettamente **1 layer alla volta** (`K = 1`). | **Batching spaziale disgiunto (Top-K)**: accetta e raffina in parallelo fino a `8` ellissi non sovrapposte per step (con soglia qualità `≥ 65%` del migliore e `K = 1` nelle macro-forme iniziali). | Riduce drasticamente il numero di step sequenziali senza cuciture o artefatti di tiling. |
| **Efficienza del budget layer (3000 max FH6)** | Nessun riciclo garantito in tutte le fasi. | **Occlusion Culling lossless su GPU** (al 60% e 88% sui run nuovi): rimuove i layer completamente coperti (`trasmittanza ≤ 0.4%`) e ricicla gli slot in dettagli nuovi. | Ogni layer conta davvero; qualità superiore a parità di layer (o stessa qualità con meno layer). |
| **Metrica di qualità** | `DeltaE` standard. | **Energia percettiva ibrida Oklab** (`d + 0.025·d²`) + griglia a **6 livelli di alpha** (`48..255`). | Migliora insieme sia la fedeltà cromatica (`DeltaE`) sia la nitidezza (`PSNR`). |
| **Stabilità su Windows** | Nessuna modifica. | **Retry/backoff sui lock di file Windows** (`os error 5`), throttling preview (`300 ms`), preview non-fatale se bloccata dalla UI e chunking kernel `< 50 ms` (anti-TDR). | Zero crash `Access is denied` durante il polling live della preview nella UI. |
| **Integrazione UI & Compatibilità** | Solo motore `forza-painter-geometrize-go.exe`. | **Selettore motore `GPU engine`** (`Turbo GPU` / `Legacy`) persistito in `ui_preferences.json`, tradotto in 6 lingue, cablato anche in `Region Paint` (`-resume` a prefisso immutabile) con fallback automatico al Legacy. | Scelta immediata con 1 click e zero regressioni sui flussi esistenti. |

---

## 2. Benchmark Reali (NVIDIA GeForce RTX 4080 SUPER)

Misurati con [`tests/benchmarks/bench_generators.py`](../tests/benchmarks/bench_generators.py) sul profilo `c. balanced - good quality and speed.ini` (`1400×1400` per `logo`/`scene`, `1024×1024` trasparente per `sprite`):

| Test / Immagine | Originale (`Legacy`, 500 layer) | **Turbo v0.2.0 (300 layer)** | **Turbo v0.2.0 (500 layer)** | Guadagno complessivo (500L vs 500L) |
| --- | --- | --- | --- | --- |
| **`bench_logo`** (`1400×1400`) | `70.36 s` · `28.04 dB` · `ΔE 2.46` | `1.55 s` · `27.67 dB` · `ΔE 1.40` | **`2.26 s` · `29.21 dB` · `ΔE 0.87`** | **31.1× più veloce**, **+1.17 dB PSNR**, **2.8× meno errore colore** |
| **`bench_scene`** (`1400×1400`) | `65.90 s` · `27.47 dB` · `ΔE 5.71` | `1.56 s` · `25.31 dB` · `ΔE 6.29` | **`2.16 s` · `27.57 dB` · `ΔE 4.29`** | **30.5× più veloce**, **+0.10 dB PSNR**, **25% meno errore colore** |
| **`bench_sprite`** (`1024×1024` alpha) | `43.19 s` · `32.84 dB` · `ΔE 0.50` | **`1.40 s` · `34.15 dB` · `ΔE 0.18`** | **`1.97 s` · `34.57 dB` · `ΔE 0.18`** | **21.9× più veloce**, **+1.73 dB PSNR** (già battuto con soli **300 layer**!) |

### Preset completo `balanced` (1800 layer a `1400×1400`)
- **`bench_logo` (1800 layer)**: **`6.53 s`** (`3.63 ms/layer`) — `PSNR = 29.92 dB`, `DeltaE = 0.35` (contro ~4 minuti stimati sul motore originale).
- **`bench_scene` (1800 layer)**: **`6.05 s`** (`3.36 ms/layer`) — `PSNR = 32.00 dB`, `DeltaE = 1.77`.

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
