(() => {
  "use strict";

  const COLORS = {
    blue: "#2d74b8",
    teal: "#0f9388",
    orange: "#ed6a36",
    plum: "#80528b",
    ink: "#10212b",
    muted: "#6a7773",
    grid: "#e7dfd3",
    axis: "#b9b1a5",
    paper: "#fffdf8"
  };

  const nf = new Intl.NumberFormat("en-US", { maximumFractionDigits: 2 });
  const nf0 = new Intl.NumberFormat("en-US", { maximumFractionDigits: 0 });

  const state = { data: null, tab: "vehicle", charts: [], observer: null };

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));

  const TAB_CONFIG = {
    vehicle: {
      hint: "Speed, reference tracking and torque sign are shown directly from the 24 s run.",
      charts: [
        {
          title: "Speed tracking",
          sub: "MIDC reference against the simulated vehicle",
          unit: "km/h",
          zero: true,
          x: d => d.series.t_s,
          series: [
            { label: "MIDC reference", color: COLORS.blue, dash: [6, 4], get: d => d.series.speedRef_kmh },
            { label: "Vehicle speed", color: COLORS.teal, get: d => d.series.speedVeh_kmh }
          ]
        },
        {
          title: "Motor torque command",
          sub: "Positive traction and negative regen are both retained",
          unit: "N·m",
          zero: true,
          x: d => d.series.t_s,
          series: [
            { label: "Torque command", color: COLORS.orange, get: d => d.series.torque_Nm }
          ]
        }
      ]
    },
    battery: {
      hint: "Voltage, current, state of charge and pack temperature share one time base.",
      charts: [
        {
          title: "Pack voltage",
          sub: "Terminal voltage across the 109S2P equivalent pack",
          unit: "V",
          x: d => d.series.t_s,
          series: [{ label: "Pack voltage", color: COLORS.blue, get: d => d.series.packVoltage_V }]
        },
        {
          title: "Pack current",
          sub: "Positive discharge, negative regen · 1 ms logging",
          unit: "A",
          zero: true,
          x: d => d.series.t_s,
          series: [{ label: "Pack current", color: COLORS.orange, get: d => d.series.packCurrent_A }]
        },
        {
          title: "State of charge",
          sub: "Coulomb-counted SOC over the short validation window",
          unit: "%",
          x: d => d.series.t_s,
          series: [{ label: "SOC", color: COLORS.teal, get: d => d.series.soc_pct }]
        },
        {
          title: "Pack temperature",
          sub: "Lumped thermal model, not a cell-level gradient",
          unit: "°C",
          x: d => d.series.t_s,
          series: [{ label: "Pack temperature", color: COLORS.plum, get: d => d.series.packTemp_C }]
        }
      ]
    },
    drive: {
      hint: "The gear reverses motor direction relative to the wheel. The torque plot is absolute command magnitude.",
      charts: [
        {
          title: "Motor speed",
          sub: "Signed shaft speed through the opposite-direction 10:1 gear",
          unit: "rpm",
          zero: true,
          x: d => d.series.t_s,
          series: [{ label: "Motor speed", color: COLORS.blue, get: d => d.series.motorRpm }]
        },
        {
          title: "DC power",
          sub: "Pack terminal power, including regen intervals",
          unit: "kW",
          zero: true,
          x: d => d.series.t_s,
          series: [{ label: "DC power", color: COLORS.orange, get: d => d.series.dcPower_kW }]
        },
        {
          title: "Pack heat",
          sub: "Lumped heat input used by the thermal path",
          unit: "W",
          wide: true,
          x: d => d.series.t_s,
          series: [{ label: "Heat", color: COLORS.plum, get: d => d.series.heat_W }]
        }
      ]
    },
    comparison: {
      hint: "Excel MIDC reference against the Simulink model, using the recorded comparison CSV.",
      charts: [
        {
          title: "Speed: Excel vs model",
          sub: "MIDC reference speed for the same 1 s sample grid",
          unit: "km/h",
          zero: true,
          x: d => d.comparison.t_s,
          series: [
            { label: "Excel reference", color: COLORS.orange, dash: [6, 4], get: d => d.comparison.excel.speed_kmh },
            { label: "Simulink model", color: COLORS.teal, get: d => d.comparison.sim.speed_kmh }
          ]
        },
        {
          title: "Current: Excel vs model",
          sub: "Pack current comparison over the overlap window",
          unit: "A",
          zero: true,
          x: d => d.comparison.t_s,
          series: [
            { label: "Excel current", color: COLORS.orange, dash: [6, 4], get: d => d.comparison.excel.current_A },
            { label: "Simulink current", color: COLORS.teal, get: d => d.comparison.sim.current_A }
          ]
        },
        {
          title: "SOC: Excel vs model",
          sub: "Small SOC delta over the short comparison window",
          unit: "%",
          wide: true,
          x: d => d.comparison.t_s,
          series: [
            { label: "Excel SOC", color: COLORS.orange, dash: [6, 4], get: d => d.comparison.excel.soc_pct },
            { label: "Simulink SOC", color: COLORS.teal, get: d => d.comparison.sim.soc_pct }
          ]
        }
      ]
    }
  };

  function formatValue(value, unit, short = false) {
    if (!Number.isFinite(value)) return "—";
    if (unit === "%") return `${value.toFixed(short ? 1 : 2)}%`;
    if (unit === "V") return `${value.toFixed(short ? 0 : 1)} V`;
    if (unit === "A") return `${value.toFixed(short ? 0 : 1)} A`;
    if (unit === "rpm") return `${nf0.format(value)} rpm`;
    if (unit === "kW") return `${value.toFixed(1)} kW`;
    if (unit === "W") return `${nf0.format(value)} W`;
    if (unit === "°C") return `${value.toFixed(1)} °C`;
    if (unit === "N·m") return `${value.toFixed(1)} N·m`;
    return `${value.toFixed(2)} ${unit || ""}`.trim();
  }

  function formatAxis(value) {
    if (Math.abs(value) >= 1000) return nf0.format(value);
    if (Math.abs(value) >= 100) return value.toFixed(0);
    if (Math.abs(value) >= 10) return value.toFixed(1);
    return value.toFixed(2);
  }

  function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
  }

  function renderKpis(kpis) {
    const map = {
      distance_m: v => nf.format(v),
      energy_Wh: v => nf.format(v),
      final_soc_pct: v => v.toFixed(2),
      peak_torque_Nm: v => v.toFixed(1),
      peak_current_A: v => v.toFixed(1),
      max_motor_rpm: v => nf0.format(v)
    };
    $$("[data-kpi]").forEach(el => {
      const key = el.dataset.kpi;
      if (kpis[key] !== undefined && map[key]) {
        el.textContent = map[key](kpis[key]);
      }
    });
  }

  function createChartCard(config, data) {
    const card = document.createElement("article");
    card.className = "chart-card" + (config.wide ? " is-wide" : "");
    const header = document.createElement("div");
    header.className = "chart-card-header";
    header.innerHTML = `<div><h3>${config.title}</h3><p class="chart-card-sub">${config.sub}</p></div><span class="chart-unit">${config.unit}</span>`;
    const frame = document.createElement("div");
    frame.className = "chart-frame";
    const canvas = document.createElement("canvas");
    canvas.setAttribute("role", "img");
    canvas.setAttribute("aria-label", `${config.title}, ${config.unit}, recorded 0 to 24 seconds`);
    const tooltip = document.createElement("div");
    tooltip.className = "chart-tooltip";
    frame.append(canvas, tooltip);
    const legend = document.createElement("div");
    legend.className = "chart-legend";
    legend.innerHTML = config.series.map(s => {
      const swatchClass = s.dash ? "legend-swatch is-dashed" : "legend-swatch";
      const style = s.dash ? `color:${s.color}` : `background:${s.color}`;
      return `<span class="legend-item"><span class="${swatchClass}" style="${style}"></span>${s.label}</span>`;
    }).join("");
    card.append(header, frame, legend);

    const chart = { config, data, canvas, frame, tooltip, hover: null, draw: null };
    chart.draw = () => drawChart(chart);
    const ro = new ResizeObserver(() => chart.draw());
    ro.observe(frame);
    chart.ro = ro;

    canvas.addEventListener("pointermove", event => {
      const xs = config.x(data);
      const rect = canvas.getBoundingClientRect();
      const pad = getPad(rect.width);
      const px = event.clientX - rect.left;
      if (px < pad.l || px > rect.width - pad.r || xs.length === 0) {
        hideTooltip(chart);
        return;
      }
      const ratio = (px - pad.l) / (rect.width - pad.l - pad.r);
      const index = clamp(Math.round(ratio * (xs.length - 1)), 0, xs.length - 1);
      chart.hover = index;
      chart.draw();
      showTooltip(chart, index, px);
    });
    canvas.addEventListener("pointerleave", () => hideTooltip(chart));
    requestAnimationFrame(() => chart.draw());
    return chart;
  }

  function getPad(width) {
    return { l: width < 430 ? 42 : 50, r: 13, t: 16, b: 27 };
  }

  function drawChart(chart) {
    const { config, data, canvas, frame, hover } = chart;
    const rect = frame.getBoundingClientRect();
    if (rect.width < 20 || rect.height < 20) return;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(rect.width * dpr);
    canvas.height = Math.round(rect.height * dpr);
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, rect.width, rect.height);
    const pad = getPad(rect.width);
    const pw = rect.width - pad.l - pad.r;
    const ph = rect.height - pad.t - pad.b;
    const xs = config.x(data);
    if (!xs || xs.length === 0) return;
    const series = config.series.map(s => ({ ...s, ys: s.get(data) }));
    let yMin = Infinity;
    let yMax = -Infinity;
    series.forEach(s => s.ys.forEach(v => {
      if (Number.isFinite(v)) {
        yMin = Math.min(yMin, v);
        yMax = Math.max(yMax, v);
      }
    }));
    if (!Number.isFinite(yMin) || !Number.isFinite(yMax)) return;
    if (config.zero) {
      yMin = Math.min(0, yMin);
      yMax = Math.max(0, yMax);
    }
    if (yMin === yMax) {
      yMin -= Math.max(Math.abs(yMin) * .1, 1);
      yMax += Math.max(Math.abs(yMax) * .1, 1);
    }
    const yPad = (yMax - yMin) * .1;
    yMin -= yPad;
    yMax += yPad;
    const xMin = xs[0];
    const xMax = xs[xs.length - 1];
    const xSpan = xMax - xMin || 1;
    const xMap = x => pad.l + ((x - xMin) / xSpan) * pw;
    const yMap = y => pad.t + ((yMax - y) / (yMax - yMin)) * ph;

    ctx.font = "10px 'Cascadia Code', Consolas, monospace";
    ctx.textBaseline = "middle";
    ctx.lineWidth = 1;

    // Horizontal grid and labels.
    for (let i = 0; i <= 4; i += 1) {
      const y = pad.t + (ph / 4) * i;
      const value = yMax - ((yMax - yMin) / 4) * i;
      ctx.strokeStyle = COLORS.grid;
      ctx.beginPath();
      ctx.moveTo(pad.l, y);
      ctx.lineTo(pad.l + pw, y);
      ctx.stroke();
      ctx.fillStyle = COLORS.muted;
      ctx.textAlign = "right";
      ctx.fillText(formatAxis(value), pad.l - 9, y);
    }

    // Vertical grid and time labels.
    const ticks = 5;
    ctx.textAlign = "center";
    ctx.textBaseline = "top";
    for (let i = 0; i < ticks; i += 1) {
      const ratio = i / (ticks - 1);
      const x = pad.l + pw * ratio;
      ctx.strokeStyle = i === 0 || i === ticks - 1 ? COLORS.axis : COLORS.grid;
      ctx.beginPath();
      ctx.moveTo(x, pad.t);
      ctx.lineTo(x, pad.t + ph);
      ctx.stroke();
      const tValue = xMin + xSpan * ratio;
      ctx.fillStyle = COLORS.muted;
      ctx.fillText(`${tValue.toFixed(0)}s`, x, pad.t + ph + 9);
    }

    // Axis line.
    ctx.strokeStyle = COLORS.axis;
    ctx.beginPath();
    ctx.moveTo(pad.l, pad.t + ph);
    ctx.lineTo(pad.l + pw, pad.t + ph);
    ctx.stroke();

    // Series.
    series.forEach((s, index) => {
      ctx.save();
      ctx.beginPath();
      let started = false;
      for (let i = 0; i < xs.length; i += 1) {
        const value = s.ys[i];
        if (!Number.isFinite(value)) continue;
        const x = xMap(xs[i]);
        const y = yMap(value);
        if (!started) {
          ctx.moveTo(x, y);
          started = true;
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.strokeStyle = s.color;
      ctx.lineWidth = index === 0 ? 1.8 : 1.65;
      ctx.setLineDash(s.dash || []);
      ctx.lineJoin = "round";
      ctx.lineCap = "round";
      ctx.stroke();
      ctx.restore();
    });

    // Crosshair.
    if (Number.isInteger(hover)) {
      const hx = xMap(xs[hover]);
      ctx.save();
      ctx.strokeStyle = COLORS.ink;
      ctx.globalAlpha = .35;
      ctx.setLineDash([2, 4]);
      ctx.beginPath();
      ctx.moveTo(hx, pad.t);
      ctx.lineTo(hx, pad.t + ph);
      ctx.stroke();
      ctx.restore();
      series.forEach(s => {
        const value = s.ys[hover];
        if (!Number.isFinite(value)) return;
        ctx.beginPath();
        ctx.arc(hx, yMap(value), 3.1, 0, Math.PI * 2);
        ctx.fillStyle = COLORS.paper;
        ctx.fill();
        ctx.lineWidth = 2;
        ctx.strokeStyle = s.color;
        ctx.stroke();
      });
    }
  }

  function showTooltip(chart, index, px) {
    const { config, data, tooltip, frame } = chart;
    const xs = config.x(data);
    const time = xs[index];
    const rows = config.series.map(s => `${s.label}<i>${formatValue(s.get(data)[index], config.unit)}</i>`);
    tooltip.innerHTML = `<strong>t = ${time.toFixed(2)} s</strong>${rows.map(r => `<span>${r}</span>`).join("")}`;
    const width = Math.min(178, frame.clientWidth - 16);
    tooltip.style.display = "block";
    tooltip.style.width = `${width}px`;
    const desired = px + 14;
    tooltip.style.left = `${clamp(desired, 8, frame.clientWidth - width - 8)}px`;
    tooltip.style.top = "14px";
  }

  function hideTooltip(chart) {
    chart.hover = null;
    chart.tooltip.style.display = "none";
    chart.draw();
  }

  function renderTab(name) {
    const config = TAB_CONFIG[name];
    if (!config || !state.data) return;
    state.tab = name;
    $$("[data-tab]").forEach(button => {
      const active = button.dataset.tab === name;
      button.classList.toggle("is-active", active);
      button.setAttribute("aria-selected", active ? "true" : "false");
    });
    state.charts.forEach(chart => chart.ro.disconnect());
    const grid = $("#chartGrid");
    grid.innerHTML = "";
    state.charts = config.charts.map(c => createChartCard(c, state.data));
    state.charts.forEach(chart => grid.appendChild(chart.canvas.closest(".chart-card")));
    $("#chartHint").textContent = config.hint;
  }

  function setupTabs() {
    $$("[data-tab]").forEach(button => {
      button.addEventListener("click", () => renderTab(button.dataset.tab));
    });
  }

  function setupReveal() {
    const elements = $$(".reveal");
    if (!("IntersectionObserver" in window)) {
      elements.forEach(el => el.classList.add("is-visible"));
      return;
    }
    const io = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
          io.unobserve(entry.target);
        }
      });
    }, { threshold: 0.1, rootMargin: "0px 0px -30px 0px" });
    elements.forEach(el => io.observe(el));
  }

  function setupNav() {
    const toggle = $("#navToggle");
    const nav = $("#siteNav");
    if (!toggle || !nav) return;
    toggle.addEventListener("click", () => {
      const open = nav.classList.toggle("is-open");
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
      document.body.classList.toggle("nav-open", open);
    });
    $$("a", nav).forEach(link => link.addEventListener("click", () => {
      nav.classList.remove("is-open");
      toggle.setAttribute("aria-expanded", "false");
      document.body.classList.remove("nav-open");
    }));

    const sections = $$("main section[id]");
    const links = $$(".site-nav a");
    const updateActive = () => {
      const probe = window.innerHeight * 0.32;
      let current = "";
      for (const section of sections) {
        const rect = section.getBoundingClientRect();
        if (rect.top <= probe && rect.bottom > probe) current = section.id;
      }
      if (!current) {
        for (const section of sections) {
          if (section.getBoundingClientRect().top <= probe) current = section.id;
        }
      }
      links.forEach(link => link.classList.toggle("is-active", link.getAttribute("href") === `#${current}`));
    };
    window.addEventListener("scroll", updateActive, { passive: true });
    window.addEventListener("resize", updateActive);
    updateActive();
  }

  function setupCopy() {
    $$("[data-copy]").forEach(button => {
      button.addEventListener("click", async () => {
        const text = button.dataset.copy;
        try {
          await navigator.clipboard.writeText(text);
        } catch {
          const area = document.createElement("textarea");
          area.value = text;
          area.style.position = "fixed";
          area.style.opacity = "0";
          document.body.appendChild(area);
          area.select();
          document.execCommand("copy");
          area.remove();
        }
        toast("Copied to clipboard.");
      });
    });
  }

  function toast(message) {
    const el = $("#toast");
    if (!el) return;
    el.textContent = message;
    el.classList.add("is-visible");
    window.clearTimeout(toast.timer);
    toast.timer = window.setTimeout(() => el.classList.remove("is-visible"), 1800);
  }

  function setupLightbox() {
    const dialog = $("#lightbox");
    const image = $("#lightboxImage");
    const caption = $("#lightboxCaption");
    if (!dialog || !image || !caption) return;
    $$(".figure-button, .diagram-button").forEach(button => {
      button.addEventListener("click", () => {
        image.src = button.dataset.lightbox;
        image.alt = button.querySelector("img")?.alt || "";
        caption.textContent = button.dataset.caption || "";
        if (typeof dialog.showModal === "function") dialog.showModal();
        else dialog.setAttribute("open", "");
      });
    });
    $("#lightboxClose")?.addEventListener("click", () => dialog.close());
    dialog.addEventListener("click", event => {
      if (event.target === dialog) dialog.close();
    });
  }

  async function loadData() {
    const response = await fetch("data/run-24s.json", { cache: "no-cache" });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    return response.json();
  }

  async function init() {
    setupReveal();
    setupNav();
    setupTabs();
    setupCopy();
    setupLightbox();
    try {
      state.data = await loadData();
      renderKpis(state.data.kpis);
      renderTab(state.tab);
    } catch (error) {
      const grid = $("#chartGrid");
      if (grid) grid.innerHTML = `<div class="chart-empty">The recorded JSON could not be loaded. Serve this folder over HTTP or open it from GitHub Pages.</div>`;
      console.error("Could not load run-24s.json", error);
    }
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
