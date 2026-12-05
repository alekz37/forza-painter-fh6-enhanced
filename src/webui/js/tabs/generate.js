import { callApi, onEvent } from "../bridge.js";

export class GenerateTab {
  constructor(app) {
    this.app = app;
    this.selectedImagePath = null;
    this.els = {
      addImagesBtn: document.getElementById("gen-add-images-btn"),
      dropzone: document.getElementById("gen-dropzone"),
      imageList: document.getElementById("gen-image-list"),
      profileSelect: document.getElementById("gen-profile-select"),
      profileDesc: document.getElementById("gen-profile-desc"),
      engineSeg: document.getElementById("gen-engine-seg"),
      gpuSelect: document.getElementById("gen-gpu-select"),
      gpuRefreshBtn: document.getElementById("gen-gpu-refresh-btn"),
      gpuHint: document.getElementById("gen-gpu-hint"),
      parallelSeg: document.getElementById("gen-parallel-seg"),
      importPresetBtn: document.getElementById("gen-import-preset-btn"),
      openPresetBtn: document.getElementById("gen-open-preset-btn"),
      customToggle: document.getElementById("gen-custom-toggle"),
      customBody: document.getElementById("gen-custom-body"),
      savePresetBtn: document.getElementById("gen-save-preset-btn"),
      stopAt: document.getElementById("custom-stop-at"),
      maxRes: document.getElementById("custom-max-res"),
      randomSamples: document.getElementById("custom-random"),
      mutatedSamples: document.getElementById("custom-mutated"),
      saveAt: document.getElementById("custom-save-at"),
      preprocess: document.getElementById("custom-preprocess"),
      shapeMode: document.getElementById("custom-shape-mode"),
      startBtn: document.getElementById("gen-start-btn"),
      stopBtn: document.getElementById("gen-stop-btn"),
      openOutputBtn: document.getElementById("gen-open-output-btn"),
      previewImg: document.getElementById("gen-preview-img"),
      previewEmpty: document.getElementById("gen-preview-empty"),
      previewName: document.getElementById("gen-preview-filename"),
      openPreviewBtn: document.getElementById("gen-open-preview-btn"),
      saveModal: document.getElementById("save-preset-modal"),
      saveNameInput: document.getElementById("save-preset-name"),
      saveCancelBtn: document.getElementById("save-preset-cancel"),
      saveConfirmBtn: document.getElementById("save-preset-confirm"),
    };
    this._bindEvents();
  }

  _bindEvents() {
    const { els } = this;
    els.addImagesBtn.addEventListener("click", () => this.pickImages());
    els.dropzone.addEventListener("click", () => this.pickImages());
    els.dropzone.addEventListener("dragover", (e) => {
      e.preventDefault();
      els.dropzone.classList.add("drag-over");
    });
    els.dropzone.addEventListener("dragleave", () => els.dropzone.classList.remove("drag-over"));
    els.dropzone.addEventListener("drop", () => els.dropzone.classList.remove("drag-over"));

    els.profileSelect.addEventListener("change", () => this.syncProfileDescription());
    els.gpuSelect.addEventListener("change", async () => {
      this.app.state.selected_gpu_key = els.gpuSelect.value;
      await callApi("set_gpu_device", els.gpuSelect.value);
    });
    els.gpuRefreshBtn.addEventListener("click", () => callApi("refresh_gpu_devices"));
    els.importPresetBtn.addEventListener("click", () => this.importPreset());
    els.openPresetBtn.addEventListener("click", () => callApi("open_preset_folder"));

    els.customToggle.addEventListener("change", () => this.syncCustomState());
    els.savePresetBtn.addEventListener("click", () => {
      els.saveNameInput.value = "";
      els.saveModal.classList.add("open");
      els.saveNameInput.focus();
    });
    els.saveCancelBtn.addEventListener("click", () => els.saveModal.classList.remove("open"));
    els.saveConfirmBtn.addEventListener("click", () => this.confirmSavePreset());

    els.startBtn.addEventListener("click", () => this.startGenerate());
    els.stopBtn.addEventListener("click", () => callApi("stop_generate"));
    els.openOutputBtn.addEventListener("click", () => callApi("open_output_folder"));
    if (els.openPreviewBtn) {
      els.openPreviewBtn.addEventListener("click", () => this.openInGamePreview());
    }
    if (els.previewImg) {
      els.previewImg.addEventListener("dblclick", () => this.openInGamePreview());
    }

    onEvent("images_updated", (data) => {
      this.app.state.images = data.images || [];
      if (data.json_files) this.app.syncJsonFiles(data.json_files);
      this.renderImages();
      if (data.added && data.added.length) {
        this.selectImage(data.added[0]);
      }
    });

    onEvent("gpu_devices_updated", (data) => {
      this.app.state.gpu_devices = data.gpu_devices || [];
      this.app.state.selected_gpu_key = data.selected_gpu_key || "";
      this.app.state.gpu_scan_done = Boolean(data.gpu_scan_done);
      this.renderGpuOptions();
    });

    onEvent("preview_updated", (data) => {
      if (data && data.ok && data.data_url) {
        this.showPreview(data.data_url, data.path);
      }
    });

    onEvent("status", (data) => {
      if (typeof data.generation_running === "boolean") {
        this.setRunningState(data.generation_running);
      }
    });
  }

  render() {
    this.renderImages();
    this.renderProfiles();
    this.renderEngines();
    this.renderGpuOptions();
    this.renderParallelOptions();
    this.syncCustomState();
    this.setRunningState(Boolean(this.app.state.generation_running));
    if (this.app.state.images.length && !this.selectedImagePath) {
      this.selectImage(this.app.state.images[0].path);
    }
  }

  async pickImages() {
    const res = await callApi("pick_images");
    if (res) {
      this.app.state.images = res.images || [];
      if (res.json_files) this.app.syncJsonFiles(res.json_files);
      this.renderImages();
      if (res.added && res.added.length) {
        await this.selectImage(res.added[0]);
      }
    }
  }

  renderImages() {
    const { imageList } = this.els;
    const images = this.app.state.images || [];
    imageList.innerHTML = "";
    if (!images.length) {
      const empty = document.createElement("div");
      empty.className = "muted-text";
      empty.style.padding = "6px 8px";
      empty.textContent = this.app.tr("preview_hint");
      imageList.appendChild(empty);
      return;
    }
    for (const item of images) {
      const row = document.createElement("div");
      row.className = `queue-item${item.path === this.selectedImagePath ? " selected" : ""}`;
      const name = document.createElement("span");
      name.className = "queue-item-name";
      name.textContent = item.name;
      name.title = item.path;

      const rm = document.createElement("button");
      rm.className = "queue-remove";
      rm.type = "button";
      rm.textContent = "✕";
      rm.addEventListener("click", async (e) => {
        e.stopPropagation();
        const res = await callApi("remove_image", item.path);
        this.app.state.images = res.images || [];
        if (this.selectedImagePath === item.path) {
          this.selectedImagePath = null;
          this.clearPreview();
        }
        this.renderImages();
      });

      row.addEventListener("click", () => this.selectImage(item.path));
      row.append(name, rm);
      imageList.appendChild(row);
    }
  }

  async selectImage(path) {
    this.selectedImagePath = path;
    this.renderImages();
    const res = await callApi("get_preview", "image", path, false);
    if (res && res.ok) {
      this.showPreview(res.data_url, path);
    }
  }

  showPreview(dataUrl, path) {
    const { previewImg, previewEmpty, previewName } = this.els;
    previewImg.src = dataUrl;
    previewImg.classList.add("visible");
    previewEmpty.style.display = "none";
    if (path) {
      const base = path.split(/[\\/]/).pop();
      previewName.textContent = base;
      previewName.style.display = "inline-flex";
    }
  }

  clearPreview() {
    const { previewImg, previewEmpty, previewName } = this.els;
    previewImg.classList.remove("visible");
    previewImg.removeAttribute("src");
    previewEmpty.style.display = "block";
    previewName.style.display = "none";
  }

  openInGamePreview() {
    if (!this.app.ingamePreview) return;
    if (this.selectedImagePath) {
      this.app.ingamePreview.open("image", this.selectedImagePath);
    } else {
      this.app.ingamePreview.openFilePicker();
    }
  }

  renderProfiles() {
    const { profileSelect } = this.els;
    const settings = this.app.state.settings || [];
    profileSelect.innerHTML = "";
    for (const item of settings) {
      const opt = document.createElement("option");
      opt.value = item.label;
      opt.textContent = item.label;
      profileSelect.appendChild(opt);
    }
    if (this.app.state.selected_profile_label) {
      profileSelect.value = this.app.state.selected_profile_label;
    }
    this.syncProfileDescription();
  }

  syncProfileDescription() {
    const label = this.els.profileSelect.value;
    this.app.state.selected_profile_label = label;
    const item = (this.app.state.settings || []).find((s) => s.label === label);
    this.els.profileDesc.textContent = item ? item.description : "";
    if (item && !this.els.customToggle.checked) {
      const v = item.values || {};
      this.els.stopAt.value = v.stopAt || "3000";
      this.els.maxRes.value = v.maxResolution || "1200";
      this.els.randomSamples.value = v.randomSamples || "3000";
      this.els.mutatedSamples.value = v.mutatedSamples || "1000";
      this.els.saveAt.value = v.saveAt || v.stopAt || "3000";
      this.els.preprocess.value = v.preprocessMode || "none";
      if (this.els.shapeMode) {
        this.els.shapeMode.value = v.shapeMode || "dynamic";
      }
    }
  }

  renderEngines() {
    const { engineSeg } = this.els;
    engineSeg.innerHTML = "";
    for (const eng of this.app.state.engines || []) {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = `segmented-btn${eng.key === this.app.state.selected_engine ? " active" : ""}`;
      btn.textContent = eng.label;
      btn.disabled = !eng.available;
      btn.addEventListener("click", async () => {
        const res = await callApi("set_engine", eng.key);
        this.app.state.selected_engine = res.selected_engine;
        if (Array.isArray(res.settings)) {
          this.app.state.settings = res.settings;
          this.app.state.selected_profile_label = res.selected_profile_label || "";
          this.renderProfiles();
        }
        this.renderEngines();
        this.app.updateEngineBadge();
      });
      engineSeg.appendChild(btn);
    }
  }

  renderGpuOptions() {
    const { gpuSelect, gpuHint } = this.els;
    const devices = this.app.state.gpu_devices || [];
    gpuSelect.innerHTML = "";
    const autoOpt = document.createElement("option");
    autoOpt.value = "";
    autoOpt.textContent = this.app.tr("gpu_device_auto");
    gpuSelect.appendChild(autoOpt);
    for (const dev of devices) {
      const opt = document.createElement("option");
      opt.value = dev.key;
      opt.textContent = dev.label;
      gpuSelect.appendChild(opt);
    }
    gpuSelect.value = this.app.state.selected_gpu_key || "";
    const empty = this.app.state.gpu_scan_done && !devices.length;
    gpuHint.textContent = this.app.tr(empty ? "gpu_device_none" : "gpu_device_hint");
  }

  renderParallelOptions() {
    const { parallelSeg } = this.els;
    const maxJobs = this.app.state.max_parallel_jobs || 4;
    parallelSeg.innerHTML = "";
    for (let n = 1; n <= maxJobs; n++) {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = `segmented-btn${n === this.app.state.parallel_jobs ? " active" : ""}`;
      btn.textContent = String(n);
      btn.addEventListener("click", async () => {
        const res = await callApi("set_parallel_jobs", n);
        this.app.state.parallel_jobs = res.parallel_jobs;
        this.renderParallelOptions();
      });
      parallelSeg.appendChild(btn);
    }
  }

  syncCustomState() {
    const enabled = this.els.customToggle.checked;
    this.els.customBody.classList.toggle("open", enabled);
    if (!enabled) {
      this.syncProfileDescription();
    }
  }

  async importPreset() {
    const res = await callApi("import_preset_file");
    if (res && res.ok) {
      this.app.state.settings = res.settings;
      this.app.state.selected_profile_label = res.selected_profile_label;
      this.renderProfiles();
    }
  }

  async confirmSavePreset() {
    const name = this.els.saveNameInput.value.trim();
    const res = await callApi("save_custom_preset", name, this.els.profileSelect.value, this._customValues());
    if (res && res.ok) {
      this.app.state.settings = res.settings;
      this.app.state.selected_profile_label = res.selected_profile_label;
      this.renderProfiles();
      this.els.saveModal.classList.remove("open");
    }
  }

  _customValues() {
    return {
      stopAt: this.els.stopAt.value.trim(),
      maxResolution: this.els.maxRes.value.trim(),
      randomSamples: this.els.randomSamples.value.trim(),
      mutatedSamples: this.els.mutatedSamples.value.trim(),
      saveAt: this.els.saveAt.value.trim(),
      preprocessMode: this.els.preprocess.value,
      shapeMode: this.els.shapeMode ? this.els.shapeMode.value : "dynamic",
    };
  }

  async startGenerate() {
    const res = await callApi("start_generate", {
      profile_label: this.els.profileSelect.value,
      use_custom: this.els.customToggle.checked,
      custom_values: this._customValues(),
    });
    if (res && res.ok) {
      this.setRunningState(true);
    }
  }

  setRunningState(running) {
    this.app.state.generation_running = running;
    this.els.startBtn.disabled = running;
    this.els.stopBtn.disabled = !running;
  }
}
