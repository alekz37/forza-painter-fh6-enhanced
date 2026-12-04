import { callApi, onEvent } from "./bridge.js";
import { InGamePreviewModal } from "./ingame_preview.js";
import { GenerateTab } from "./tabs/generate.js";
import { ImportTab } from "./tabs/import_fh6.js";
import { RegionTab } from "./tabs/region.js";
import { TextTab } from "./tabs/text.js";
import { ExportTab } from "./tabs/export_fh6.js";

class LiquidGlassApp {
  constructor() {
    this.state = null;
    this.activeTab = "generate";
    this.logsOpen = false;
    this.generateTab = null;
    this.importTab = null;
    this.regionTab = null;
    this.textTab = null;
    this.exportTab = null;
    this.ingamePreview = null;

    this.els = {
      appTitle: document.getElementById("app-title"),
      versionBadge: document.getElementById("app-version-badge"),
      navDock: document.getElementById("nav-dock"),
      navIndicator: document.getElementById("nav-indicator"),
      navTabs: Array.from(document.querySelectorAll(".nav-tab")),
      tabPanels: {
        generate: document.getElementById("tab-generate"),
        import: document.getElementById("tab-import"),
        region: document.getElementById("tab-region"),
        text: document.getElementById("tab-text"),
        export: document.getElementById("tab-export"),
        tutorial: document.getElementById("tab-tutorial"),
      },
      processPillBtn: document.getElementById("process-pill-btn"),
      processDot: document.getElementById("process-dot"),
      processPillText: document.getElementById("process-pill-text"),
      processPopover: document.getElementById("process-popover"),
      processRefreshBtn: document.getElementById("process-refresh-btn"),
      globalProcessSelect: document.getElementById("global-process-select"),
      ecoToggleBtn: document.getElementById("eco-toggle-btn"),
      blurToggleText: document.getElementById("blur-toggle-text"),
      langSelect: document.getElementById("lang-select"),
      updateBtn: document.getElementById("update-btn"),
      updateBadge: document.getElementById("update-badge"),
      updateModal: document.getElementById("update-modal"),
      updateCloseBtn: document.getElementById("update-close-btn"),
      updateLaterBtn: document.getElementById("update-later-btn"),
      updateOpenBtn: document.getElementById("update-open-btn"),
      updateMsg: document.getElementById("update-modal-msg"),
      updateChangelog: document.getElementById("update-modal-changelog"),
      statusDot: document.getElementById("status-dot"),
      statusText: document.getElementById("status-text"),
      progressFill: document.getElementById("progress-fill"),
      progressText: document.getElementById("progress-text"),
      engineBadge: document.getElementById("engine-badge"),
      toggleLogsBtn: document.getElementById("toggle-logs-btn"),
      closeLogsBtn: document.getElementById("close-logs-btn"),
      exportLogsBtn: document.getElementById("export-logs-btn"),
      logsChevron: document.getElementById("logs-chevron"),
      logDrawer: document.getElementById("log-drawer"),
      logOutput: document.getElementById("log-output"),
      tutorialBody: document.getElementById("tutorial-body"),
      openMarketBtn: document.getElementById("open-market-btn"),
    };
  }

  async init() {
    this.state = await callApi("get_initial_state");
    this.ingamePreview = new InGamePreviewModal(this);
    this.generateTab = new GenerateTab(this);
    this.importTab = new ImportTab(this);
    this.regionTab = new RegionTab(this);
    this.textTab = new TextTab(this);
    this.exportTab = new ExportTab(this);

    this.els.appTitle.textContent = this.state.display_name || "Forza Painter FH6";
    this.els.versionBadge.textContent = `v${this.state.version}`;

    this.populateLanguages();
    this.applyGlassMode(this.state.glass_mode || "full");
    this.applyTranslations();
    this.renderProcesses();
    this.updateEngineBadge();
    this.renderInitialLogs();

    this.generateTab.render();
    this.importTab.render();
    this.regionTab.render();
    this.exportTab.render();
    this.textTab.init().catch((err) => console.error("TextTab init error:", err));

    this._bindShellEvents();
    this._bindPushEvents();
    this.switchTab("generate");
  }

  tr(key) {
    return (this.state && this.state.translations && this.state.translations[key]) || key;
  }

  populateLanguages() {
    const { langSelect } = this.els;
    langSelect.innerHTML = "";
    for (const item of this.state.languages || []) {
      const opt = document.createElement("option");
      opt.value = item.code;
      opt.textContent = item.name;
      langSelect.appendChild(opt);
    }
    langSelect.value = this.state.lang || "en";
  }

  applyTranslations() {
    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const key = el.getAttribute("data-i18n");
      const text = this.tr(key);
      if (text) el.textContent = text;
    });
    document.querySelectorAll("[data-i18n-title]").forEach((el) => {
      const key = el.getAttribute("data-i18n-title");
      const text = this.tr(key);
      if (text) {
        el.title = text;
        el.setAttribute("aria-label", text);
      }
    });
    if (this.els.tutorialBody) {
      this.els.tutorialBody.textContent = this.tr("tutorial");
    }
    this.els.statusText.textContent = this.tr("ready");
    this.updateEngineBadge();
    this.renderProcesses();
    requestAnimationFrame(() => this._positionNavIndicator());
  }

  applyGlassMode(mode) {
    const isEco = mode === "eco";
    document.body.classList.toggle("eco-mode", isEco);
    if (this.els.blurToggleText) {
      this.els.blurToggleText.textContent = isEco ? "Blur: Off" : "Blur: On";
    }
    this.state.glass_mode = mode;
  }

  updateEngineBadge() {
    const eng = (this.state.engines || []).find((e) => e.key === this.state.selected_engine);
    this.els.engineBadge.textContent = eng ? eng.label : "GPU";
  }

  renderProcesses() {
    const procs = this.state.processes || [];
    const { processDot, processPillText, globalProcessSelect } = this.els;
    globalProcessSelect.innerHTML = "";

    if (!procs.length) {
      processDot.className = "status-dot";
      processPillText.textContent = this.tr("no_game");
      const opt = document.createElement("option");
      opt.value = "";
      opt.textContent = this.tr("no_game");
      globalProcessSelect.appendChild(opt);
      return;
    }

    processDot.className = "status-dot live";
    processPillText.textContent = this.state.selected_pid || procs[0].label;
    for (const p of procs) {
      const opt = document.createElement("option");
      opt.value = p.label;
      opt.textContent = p.label;
      globalProcessSelect.appendChild(opt);
    }
    globalProcessSelect.value = this.state.selected_pid || procs[0].label;
  }

  syncJsonFiles(files) {
    this.state.json_files = files;
    if (this.importTab) {
      this.importTab.renderJsonList();
    }
  }

  renderInitialLogs() {
    this.els.logOutput.textContent = (this.state.logs || []).join("\n");
    this.els.logOutput.scrollTop = this.els.logOutput.scrollHeight;
  }

  appendLog(line) {
    if (!line) return;
    const el = this.els.logOutput;
    el.textContent += (el.textContent ? "\n" : "") + line;
    el.scrollTop = el.scrollHeight;
  }

  switchTab(tabId) {
    this.activeTab = tabId;
    for (const btn of this.els.navTabs) {
      btn.classList.toggle("active", btn.dataset.tab === tabId);
    }
    for (const [id, panel] of Object.entries(this.els.tabPanels)) {
      if (panel) panel.classList.toggle("active", id === tabId);
    }
    this._positionNavIndicator();
  }

  _positionNavIndicator() {
    const activeBtn = this.els.navTabs.find((b) => b.dataset.tab === this.activeTab);
    const indicator = this.els.navIndicator;
    if (!activeBtn || !indicator) return;
    indicator.style.width = `${activeBtn.offsetWidth}px`;
    indicator.style.transform = `translateX(${activeBtn.offsetLeft - 4}px)`;
  }

  _bindShellEvents() {
    const { els } = this;

    for (const btn of els.navTabs) {
      btn.addEventListener("click", () => this.switchTab(btn.dataset.tab));
    }
    window.addEventListener("resize", () => this._positionNavIndicator());

    els.processPillBtn.addEventListener("click", (e) => {
      e.stopPropagation();
      els.processPopover.classList.toggle("open");
    });
    document.addEventListener("click", (e) => {
      if (!els.processPopover.contains(e.target) && e.target !== els.processPillBtn) {
        els.processPopover.classList.remove("open");
      }
    });
    els.processRefreshBtn.addEventListener("click", () => callApi("refresh_processes"));
    els.globalProcessSelect.addEventListener("change", () => {
      this.state.selected_pid = els.globalProcessSelect.value;
      els.processPillText.textContent = this.state.selected_pid || this.tr("no_game");
      if (this.importTab) {
        this.importTab.syncProcess(this.state.selected_game, this.state.selected_pid);
      }
      if (this.exportTab) {
        this.exportTab.syncProcess(this.state.selected_pid);
      }
    });

    els.ecoToggleBtn.addEventListener("click", async () => {
      const next = this.state.glass_mode === "eco" ? "full" : "eco";
      const res = await callApi("set_glass_mode", next);
      this.applyGlassMode(res.glass_mode);
    });

    els.langSelect.addEventListener("change", async () => {
      const res = await callApi("set_language", els.langSelect.value);
      this.state.lang = res.lang;
      this.state.translations = res.translations;
      this.applyTranslations();
      this.generateTab.renderEngines();
      this.generateTab.renderGpuOptions();
      if (this.regionTab) this.regionTab.applyRegionState(this.regionTab.regionState || {});
      if (this.textTab) this.textTab.render();
      if (this.exportTab) this.exportTab.renderNotes();
    });

    els.toggleLogsBtn.addEventListener("click", () => this.toggleLogs());
    els.closeLogsBtn.addEventListener("click", () => this.toggleLogs(false));
    els.exportLogsBtn.addEventListener("click", () => callApi("export_detailed_log"));

    els.updateBtn.addEventListener("click", () => this.openUpdateModal());
    els.updateCloseBtn.addEventListener("click", () => els.updateModal.classList.remove("open"));
    els.updateLaterBtn.addEventListener("click", () => els.updateModal.classList.remove("open"));
    els.updateOpenBtn.addEventListener("click", () => {
      callApi("open_url", this.state.release_url);
      els.updateModal.classList.remove("open");
    });

    els.openMarketBtn.addEventListener("click", () => callApi("open_url", this.state.market_url));
  }

  _bindPushEvents() {
    onEvent("log", (data) => this.appendLog(data.line));

    onEvent("progress", (data) => {
      if (typeof data.percent === "number") {
        this.els.progressFill.style.width = `${Math.max(0, Math.min(100, data.percent))}%`;
      }
      if (typeof data.text === "string") {
        this.els.progressText.textContent = data.text;
      }
    });

    onEvent("status", (data) => {
      this.els.statusText.textContent = data.label || this.tr("ready");
      const st = data.state || "ready";
      if (st === "running") this.els.statusDot.className = "status-dot running";
      else if (st === "failed") this.els.statusDot.className = "status-dot error";
      else if (st === "stopped") this.els.statusDot.className = "status-dot warn";
      else this.els.statusDot.className = "status-dot live";
    });

    onEvent("processes_updated", (data) => {
      this.state.processes = data.processes || [];
      this.state.selected_pid = data.selected_pid || "";
      this.state.selected_game = data.selected_game || "fh6";
      this.renderProcesses();
      if (this.importTab) {
        this.importTab.syncProcess(this.state.selected_game, this.state.selected_pid);
      }
      if (this.exportTab) {
        this.exportTab.syncProcess(this.state.selected_pid);
      }
    });

    onEvent("update_status", (data) => {
      this.state.update_state = data;
      const available = data && data.status === "available";
      this.els.updateBadge.classList.toggle("visible", Boolean(available));
      if (available) {
        this.openUpdateModal();
      }
    });
  }

  toggleLogs(force) {
    this.logsOpen = typeof force === "boolean" ? force : !this.logsOpen;
    this.els.logDrawer.classList.toggle("open", this.logsOpen);
    this.els.logsChevron.textContent = this.logsOpen ? "▾" : "▴";
    if (this.logsOpen) {
      this.els.logOutput.scrollTop = this.els.logOutput.scrollHeight;
    }
  }

  openUpdateModal() {
    const st = this.state.update_state || {};
    if (st.status === "available") {
      this.els.updateMsg.textContent = this.tr("update_available_message")
        .replace("{current}", st.current || this.state.version)
        .replace("{latest}", st.latest || "");
      this.els.updateChangelog.textContent = st.changelog || "No changelog section was available.";
      this.els.updateOpenBtn.style.display = "inline-flex";
    } else if (st.status === "failed") {
      this.els.updateMsg.textContent = this.tr("update_check_failed_message").replace("{error}", st.error || "");
      this.els.updateChangelog.textContent = "";
      this.els.updateOpenBtn.style.display = "none";
    } else {
      this.els.updateMsg.textContent = this.tr("update_current").replace("{version}", this.state.version);
      this.els.updateChangelog.textContent = st.changelog || "";
      this.els.updateOpenBtn.style.display = "inline-flex";
    }
    this.els.updateModal.classList.add("open");
  }
}

window.addEventListener("DOMContentLoaded", () => {
  const app = new LiquidGlassApp();
  app.init().catch((err) => console.error("UI init error:", err));
});
