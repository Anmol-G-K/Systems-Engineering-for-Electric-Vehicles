(() => {
  "use strict";

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));
  const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
  const nf = new Intl.NumberFormat("en-US", { maximumFractionDigits: 1 });
  const nf0 = new Intl.NumberFormat("en-US", { maximumFractionDigits: 0 });

  const P = {
    mass: 1600,
    Cd: 0.34,
    area: 2.56,
    rho: 1.2,
    mu: 0.01,
    g: 9.81,
    wheelR: 0.33415,
    gear: 10,
    eta: 0.93,
    Pmax: 126000,
    Tmax: 255,
    rpmMax: 14290,
    Vnom: 398.613,
    Ah: 129.2,
    Rpack: 0.066352,
    packKWh: 51.4
  };

  const MODES = {
    eco: { label: "Eco", power: 0.55, torque: 0.75 },
    normal: { label: "Normal", power: 0.85, torque: 0.95 },
    sport: { label: "Sport", power: 1.0, torque: 1.0 }
  };
  const REGEN = { 0: 0, 1: 55, 2: 85, 3: 120, 4: 180 };
  const SCENARIO_LABEL = { launch: "LAUNCH", cruise: "CRUISE", grade: "GRADE", range: "RANGE" };
  const SCENARIO_STATUS = {
    launch: "LAUNCH · 0–100 TEST",
    cruise: "CRUISE · 80 km/h STEP",
    grade: "GRADE · 6% CLIMB",
    range: "RANGE · 526 km ESTIMATE"
  };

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

  const state = {
    scenario: "launch",
    mode: "normal",
    sim: null,
    cursor: 0,
    raf: 0,
    playing: false
  };

  const dom = {
    scenarios: $$("[data-scenario]"),
    target: $("#targetSpeed"),
    grade: $("#grade"),
    soc: $("#soc"),
    mass: $("#mass"),
    cd: $("#cd"),
    targetOut: $("#targetSpeedOut"),
    gradeOut: $("#gradeOut"),
    socOut: $("#socOut"),
    massOut: $("#massOut"),
    cdOut: $("#cdOut"),
    modeButtons: $$("[data-mode]"),
    regen: $("#regenLevel"),
    v2l: $("#v2lLoad"),
    hint: $("#scenarioHint"),
    run: $("#runSim"),
    reset: $("#resetSim"),
    status: $("#simStatus"),
    scenarioChip: $("#scenarioChip"),
    road: $("#simRoad"),
    car: $("#twinCar"),
    liveSpeed: $("#liveSpeed"),
    liveSoc: $("#liveSoc"),
    liveTorque: $("#liveTorque"),
    liveVoltage: $("#liveVoltage"),
    roadStripes: $("#roadStripes"),
    kpis: {
      distance: $("#kpiDistance"),
      energy: $("#kpiEnergy"),
      consumption: $("#kpiConsumption"),
      current: $("#kpiCurrent"),
      torque: $("#kpiTorque"),
      soc: $("#kpiSoc")
    },
    features: {
      launch: $("#featureLaunch"),
      cruise: $("#featureCruise"),
      grade: $("#featureGrade"),
      range: $("#featureRange")
    }
  };

  const chartSpecs = [
    { id: "speedChart", key: "speed", color: COLORS.blue, unit: "km/h", zero: true },
    { id: "torqueChart", key: "torque", color: COLORS.orange, unit: "N·m", zero: true },
    { id: "currentChart", key: "current", color: COLORS.plum, unit: "A", zero: true },
    { id: "socChart", key: "soc", color: COLORS.teal, unit: "%", zero: false }
  ];

  function setScenario(name) {
    state.scenario = name;
    dom.scenarios.forEach(button => button.classList.toggle("is-active", button.dataset.scenario === name));
    if (dom.road) dom.road.dataset.scenario = name;
    if (dom.scenarioChip) {
      dom.scenarioChip.textContent = SCENARIO_LABEL[name] || "RUN";
      dom.scenarioChip.className = `scenario-chip scenario-${name}`;
    }
    if (name === "grade") {
      dom.target.value = "40";
      dom.grade.value = "6";
    }
    if (name === "cruise" || name === "range") {
      dom.target.value = "80";
      dom.grade.value = "0";
    }
    if (name === "launch") { dom.target.value = "100"; dom.grade.value = "0"; }
    const hints = {
      launch: "Drag-strip scene with checkered start and finish lines; full throttle to 100 km/h.",
      cruise: "Highway scene with mile markers and an 80 km/h sign; speed steps 65% → 80 → 65%.",
      grade: "Mountain scene with a 6% grade sign; 40 km/h climb with higher torque and current.",
      range: "Long-range scene with distance markers and a charge station; 80 km/h steady for 60 s."
    };
    if (dom.hint) dom.hint.textContent = hints[name] || "";
    const featureMap = {
      launch: dom.features.launch,
      cruise: dom.features.cruise,
      grade: dom.features.grade,
      range: dom.features.range
    };
    Object.values(dom.features).forEach(el => el?.closest(".sim-feature").classList.remove("is-active"));
    featureMap[name]?.closest(".sim-feature").classList.add("is-active");
    if (dom.status) dom.status.innerHTML = `<span class="status-dot"></span> ${SCENARIO_STATUS[name] || "READY"}`;
    updateControls();
  }

  function updateControls() {
    const launch = state.scenario === "launch";
    const range = state.scenario === "range";
    const grade = state.scenario === "grade";
    dom.target.disabled = launch || range;
    dom.grade.disabled = !grade;
    if (range) dom.target.value = "80";
    if (launch) dom.grade.value = "0";
    dom.targetOut.textContent = launch ? "100 km/h · launch" : `${dom.target.value} km/h`;
    dom.gradeOut.textContent = `${dom.grade.value}%`;
    dom.socOut.textContent = `${dom.soc.value}%`;
    dom.massOut.textContent = `${nf0.format(Number(dom.mass.value))} kg`;
    dom.cdOut.textContent = Number(dom.cd.value).toFixed(2);
    dom.modeButtons.forEach(button => button.classList.toggle("is-active", button.dataset.mode === state.mode));
  }

  function readParams() {
    const mode = MODES[state.mode] || MODES.normal;
    return {
      ...P,
      mass: Number(dom.mass.value),
      Cd: Number(dom.cd.value),
      soc0: Number(dom.soc.value) / 100,
      targetKmh: state.scenario === "launch" ? 100 : state.scenario === "range" ? 80 : Number(dom.target.value),
      gradePct: state.scenario === "grade" ? Number(dom.grade.value) : 0,
      mode: mode.label,
      powerScale: mode.power,
      torqueScale: mode.torque,
      Pmax: P.Pmax * mode.power,
      Tmax: P.Tmax * mode.torque,
      regenMax: REGEN[Number(dom.regen.value)] ?? REGEN[2],
      v2lW: Number(dom.v2l.value) || 0
    };
  }

  function targetSpeedAt(t, p) {
    if (state.scenario === "launch") return 100;
    if (state.scenario === "cruise") {
      const peak = p.targetKmh;
      if (t < 6) return peak * 0.65;
      if (t < 16) return peak;
      return peak * 0.65;
    }
    if (state.scenario === "grade") return p.targetKmh;
    return 80;
  }

  function estimateTopSpeed(p) {
    let low = 0;
    let high = 90;
    for (let i = 0; i < 35; i += 1) {
      const v = (low + high) / 2;
      const resistance = 0.5 * p.rho * p.Cd * p.area * v * v + p.mu * p.mass * p.g;
      const wheelPower = resistance * v;
      if (wheelPower <= p.Pmax * p.eta) low = v;
      else high = v;
    }
    return Math.min(low * 3.6, ((p.rpmMax / p.gear) * (2 * Math.PI / 60) * p.wheelR) * 3.6);
  }

  function simulate(p) {
    const dt = 0.01;
    const maxT = state.scenario === "range" ? 60 : state.scenario === "cruise" ? 24 : state.scenario === "grade" ? 20 : 28;
    let t = 0;
    let v = 0;
    let distance = 0;
    let soc = p.soc0;
    let tempC = 25;
    let integral = 0;
    let energyWh = 0;
    let peakTorque = 0;
    let peakCurrent = 0;
    let maxSpeed = 0;
    let maxTemp = tempC;
    let zeroTo100 = null;
    let nextSample = 0;
    const samples = { t: [], speed: [], torque: [], current: [], soc: [], voltage: [], power: [], temp: [], distance: [] };

    function pushSample() {
      samples.t.push(round(t));
      samples.speed.push(round(v * 3.6));
      samples.torque.push(round(lastTorque));
      samples.current.push(round(current));
      samples.soc.push(round(soc * 100));
      samples.voltage.push(round(voltage));
      samples.power.push(round(powerW / 1000));
      samples.temp.push(round(tempC));
      samples.distance.push(round(distance));
      nextSample += 0.1;
    }

    let lastTorque = 0;
    let current = 0;
    let voltage = p.Vnom;
    let powerW = 0;
    pushSample();

    while (t < maxT) {
      const target = targetSpeedAt(t, p) / 3.6;
      const err = target - v;
      if (state.scenario === "launch") {
        lastTorque = err > 0 ? p.Tmax : 0;
      } else {
        integral = clamp(integral + err * dt, -50, 50);
        lastTorque = clamp(80 * err + 18 * integral, -p.Tmax, p.Tmax);
      }

      const omega = v > 0.01 ? (v / p.wheelR) * p.gear : 0;
      const socScale = clamp((soc - 0.1) / 0.25, 0.35, 1);
      const available = (v < 0.5 ? p.Tmax : Math.min(p.Tmax, p.Pmax / Math.max(omega, 1))) * socScale;
      const torque = clamp(lastTorque, -Math.min(p.Tmax, p.regenMax), available);
      lastTorque = torque;

      const resistance = 0.5 * p.rho * p.Cd * p.area * v * v +
        p.mu * p.mass * p.g +
        p.mass * p.g * (p.gradePct / 100);
      const drive = (torque * p.gear) / p.wheelR;
      let accel = (drive - resistance) / p.mass;
      if (v <= 0.01 && accel < 0) {
        v = 0;
        accel = 0;
      } else {
        v = Math.max(0, v + accel * dt);
      }
      distance += v * dt;

      const pMech = torque * omega;
      const pElec = pMech >= 0 ? pMech / p.eta : pMech * p.eta;
      const netPower = pElec + p.v2lW;
      voltage = Math.max(250, p.Vnom - (netPower / Math.max(p.Vnom, 1)) * p.Rpack);
      current = netPower / Math.max(voltage, 1);
      powerW = netPower;
      soc = clamp(soc - (current * dt) / (p.Ah * 3600), 0.1, 1);
      energyWh += (powerW * dt) / 3600;
      const heat = current * current * p.Rpack;
      tempC += (heat - 15 * (tempC - 25)) * dt / (500 * 1040);

      peakTorque = Math.max(peakTorque, Math.abs(torque));
      peakCurrent = Math.max(peakCurrent, Math.abs(current));
      maxSpeed = Math.max(maxSpeed, v);
      maxTemp = Math.max(maxTemp, tempC);
      if (zeroTo100 === null && state.scenario === "launch" && v * 3.6 >= 100) zeroTo100 = t;

      t += dt;
      if (t >= nextSample) pushSample();

      if (state.scenario === "launch" && v * 3.6 >= 100) break;
      if (soc <= 0.1) break;
    }

    if (samples.t[samples.t.length - 1] < round(t)) pushSample();
    const distanceKm = distance / 1000;
    const consumption = distanceKm > 0.01 ? energyWh / distanceKm : null;
    const rangeKm = consumption && consumption > 0 ? ((p.soc0 - 0.1) * p.packKWh * 1000) / consumption : null;

    return {
      scenario: state.scenario,
      params: p,
      samples,
      metrics: {
        duration: t,
        distanceKm,
        energyWh,
        consumption,
        rangeKm,
        finalSoc: soc,
        peakTorque,
        peakCurrent,
        maxSpeedKmh: maxSpeed * 3.6,
        maxTempC: maxTemp,
        zeroTo100,
        topSpeedKmh: estimateTopSpeed(p),
        climbSpeedKmh: state.scenario === "grade" ? v * 3.6 : null
      }
    };
  }

  function round(value) {
    return Math.round(value * 100) / 100;
  }

  function updateMetrics(sim) {
    const m = sim.metrics;
    dom.kpis.distance.textContent = m.distanceKm.toFixed(2);
    dom.kpis.energy.textContent = m.energyWh.toFixed(0);
    dom.kpis.consumption.textContent = (m.consumption && state.scenario !== "launch") ? m.consumption.toFixed(0) : "—";
    dom.kpis.current.textContent = m.peakCurrent.toFixed(0);
    dom.kpis.torque.textContent = m.peakTorque.toFixed(0);
    dom.kpis.soc.textContent = (m.finalSoc * 100).toFixed(2);
    dom.features.launch.textContent = m.zeroTo100 !== null ? `${m.zeroTo100.toFixed(1)} s` : "—";
    dom.features.cruise.textContent = state.scenario === "cruise" && m.consumption ? `${m.consumption.toFixed(0)} Wh/km` : "—";
    dom.features.grade.textContent = m.climbSpeedKmh !== null ? `${m.climbSpeedKmh.toFixed(0)} km/h` : "—";
    dom.features.range.textContent = state.scenario === "range" && m.rangeKm ? `${m.rangeKm.toFixed(0)} km` : "—";
  }

  function renderFrame(index) {
    if (!state.sim) return;
    const samples = state.sim.samples;
    const i = clamp(Math.round(index), 0, samples.t.length - 1);
    state.cursor = i;
    const speed = samples.speed[i];
    const soc = samples.soc[i];
    const torque = samples.torque[i];
    dom.liveSpeed.textContent = Math.round(speed);
    dom.liveSoc.textContent = soc.toFixed(1);
    dom.liveTorque.textContent = Math.round(torque);
    const label = SCENARIO_STATUS[state.scenario] || "RUN";
    dom.status.innerHTML = `<span class="status-dot is-live"></span> ${state.playing ? `${label} · RUNNING` : `${label} · COMPLETE`}`;
    if (dom.liveVoltage) dom.liveVoltage.textContent = samples.voltage[i].toFixed(0);
    const progress = samples.t.length > 1 ? i / (samples.t.length - 1) : 0;
    const carWidth = dom.car.getBoundingClientRect().width;
    const maxX = Math.max(0, dom.road.clientWidth - carWidth - 100);
    dom.car.style.transform = `translateX(${progress * maxX}px)`;
    if (dom.roadStripes) dom.roadStripes.style.backgroundPositionX = `${-samples.distance[i] * 12}px`;
    drawCharts();
  }

  function drawCharts() {
    if (!state.sim) return;
    chartSpecs.forEach(spec => drawChart(spec));
  }

  function drawChart(spec) {
    const canvas = document.getElementById(spec.id);
    if (!canvas) return;
    const rect = canvas.parentElement.getBoundingClientRect();
    if (rect.width < 20 || rect.height < 20) return;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(rect.width * dpr);
    canvas.height = Math.round(rect.height * dpr);
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, rect.width, rect.height);

    const pad = { l: 36, r: 10, t: 10, b: 19 };
    const pw = rect.width - pad.l - pad.r;
    const ph = rect.height - pad.t - pad.b;
    const xs = state.sim.samples.t;
    const ys = state.sim.samples[spec.key];
    if (!xs.length) return;

    let min = Infinity;
    let max = -Infinity;
    ys.forEach(value => {
      if (Number.isFinite(value)) {
        min = Math.min(min, value);
        max = Math.max(max, value);
      }
    });
    if (spec.zero) {
      min = Math.min(0, min);
      max = Math.max(0, max);
    }
    if (min === max) {
      min -= 1;
      max += 1;
    }
    const yPad = (max - min) * 0.1;
    min -= yPad;
    max += yPad;
    const xMax = xs[xs.length - 1] || 1;
    const xMap = value => pad.l + (value / xMax) * pw;
    const yMap = value => pad.t + ((max - value) / (max - min)) * ph;

    ctx.font = "9px 'Cascadia Code', Consolas, monospace";
    ctx.textBaseline = "middle";
    ctx.lineWidth = 1;
    for (let i = 0; i <= 3; i += 1) {
      const y = pad.t + (ph / 3) * i;
      ctx.strokeStyle = COLORS.grid;
      ctx.beginPath();
      ctx.moveTo(pad.l, y);
      ctx.lineTo(pad.l + pw, y);
      ctx.stroke();
      ctx.fillStyle = COLORS.muted;
      ctx.textAlign = "right";
      ctx.fillText(short(max - ((max - min) / 3) * i), pad.l - 6, y);
    }
    ctx.textAlign = "center";
    ctx.textBaseline = "top";
    for (let i = 0; i < 5; i += 1) {
      const x = pad.l + (pw / 4) * i;
      ctx.strokeStyle = i === 0 || i === 4 ? COLORS.axis : COLORS.grid;
      ctx.beginPath();
      ctx.moveTo(x, pad.t);
      ctx.lineTo(x, pad.t + ph);
      ctx.stroke();
      ctx.fillStyle = COLORS.muted;
      ctx.fillText(`${(xMax / 4 * i).toFixed(0)}s`, x, pad.t + ph + 6);
    }

    ctx.beginPath();
    xs.forEach((value, index) => {
      const x = xMap(value);
      const y = yMap(ys[index]);
      if (index === 0) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    });
    ctx.strokeStyle = spec.color;
    ctx.lineWidth = 1.7;
    ctx.lineJoin = "round";
    ctx.lineCap = "round";
    ctx.stroke();

    const cursorX = xMap(xs[clamp(state.cursor, 0, xs.length - 1)]);
    const cursorY = yMap(ys[clamp(state.cursor, 0, ys.length - 1)]);
    ctx.save();
    ctx.strokeStyle = COLORS.ink;
    ctx.globalAlpha = .35;
    ctx.setLineDash([2, 4]);
    ctx.beginPath();
    ctx.moveTo(cursorX, pad.t);
    ctx.lineTo(cursorX, pad.t + ph);
    ctx.stroke();
    ctx.restore();
    ctx.beginPath();
    ctx.arc(cursorX, cursorY, 3, 0, Math.PI * 2);
    ctx.fillStyle = COLORS.paper;
    ctx.fill();
    ctx.lineWidth = 2;
    ctx.strokeStyle = spec.color;
    ctx.stroke();
  }

  function short(value) {
    if (Math.abs(value) >= 1000) return nf0.format(value);
    if (Math.abs(value) >= 100) return value.toFixed(0);
    return value.toFixed(1);
  }

  function play(sim) {
    cancelAnimationFrame(state.raf);
    state.playing = true;
    const durations = { launch: 2600, cruise: 3600, grade: 4600, range: 6200 };
    const duration = durations[state.scenario] || 3200;
    const start = performance.now();
    renderFrame(0);
    const tick = now => {
      const progress = clamp((now - start) / duration, 0, 1);
      renderFrame(progress * (sim.samples.t.length - 1));
      if (progress < 1) {
        state.raf = requestAnimationFrame(tick);
      } else {
        state.playing = false;
        renderFrame(sim.samples.t.length - 1);
      }
    };
    state.raf = requestAnimationFrame(tick);
  }

  function runScenario() {
    cancelAnimationFrame(state.raf);
    state.playing = false;
    const label = SCENARIO_STATUS[state.scenario] || "RUN";
    dom.status.innerHTML = `<span class="status-dot is-live"></span> ${label} · RUNNING`;
    const sim = simulate(readParams());
    state.sim = sim;
    updateMetrics(sim);
    play(sim);
  }

  function resetScenario() {
    cancelAnimationFrame(state.raf);
    state.playing = false;
    state.sim = null;
    state.cursor = 0;
    const label = SCENARIO_STATUS[state.scenario] || "READY";
    dom.status.innerHTML = `<span class="status-dot"></span> ${label}`;
    dom.liveSpeed.textContent = "0";
    dom.liveSoc.textContent = dom.soc.value;
    dom.liveTorque.textContent = "0";
    if (dom.liveVoltage) dom.liveVoltage.textContent = "399";
    if (dom.roadStripes) dom.roadStripes.style.backgroundPositionX = "0px";
    dom.car.style.transform = "translateX(0)";
    Object.values(dom.kpis).forEach(el => { el.textContent = "—"; });
    Object.values(dom.features).forEach(el => { el.textContent = "—"; });
    $$(".sim-chart-frame canvas").forEach(canvas => {
      const ctx = canvas.getContext("2d");
      ctx.clearRect(0, 0, canvas.width, canvas.height);
    });
  }

  dom.scenarios.forEach(button => {
    button.addEventListener("click", () => {
      setScenario(button.dataset.scenario);
      runScenario();
    });
  });
  [dom.target, dom.grade, dom.soc, dom.mass, dom.cd].forEach(input => {
    input.addEventListener("input", updateControls);
  });
  dom.modeButtons.forEach(button => {
    button.addEventListener("click", () => {
      state.mode = button.dataset.mode;
      updateControls();
      runScenario();
    });
  });
  [dom.regen, dom.v2l].forEach(control => {
    control.addEventListener("change", () => {
      runScenario();
    });
  });
  dom.run.addEventListener("click", runScenario);
  dom.reset.addEventListener("click", resetScenario);
  window.addEventListener("resize", drawCharts);

  setScenario("launch");
  updateControls();
  window.setTimeout(runScenario, 250);
})();
