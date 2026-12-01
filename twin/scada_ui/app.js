/* Kia Syros EV SCADA Frontend (offline HTML5 Canvas + uihtml bridge) */
let driveSource = 'MIDC';
let latestData = null;
const chartRegistry = {};

function setup(htmlComponent) {
  window.htmlComponent = htmlComponent;

  htmlComponent.addEventListener('DataChanged', function () {
    if (htmlComponent.Data) applyInitPayload(htmlComponent.Data);
  });

  htmlComponent.addEventListener('InitPayload', function (ev) {
    applyInitPayload(ev.Data);
  });

  htmlComponent.addEventListener('StatusUpdate', function (ev) {
    const d = ev.Data || {};
    setStatus(d.state || 'running', d.label || 'RUNNING');
    if (d.message) appendLog(d.message);
  });

  htmlComponent.addEventListener('LiveTick', function (ev) {
    applyLiveTick(ev.Data);
  });

  htmlComponent.addEventListener('SimResult', function (ev) {
    setRunning(false);
    setStatus('ready', 'COMPLETE');
    applySimResult(ev.Data);
  });

  htmlComponent.addEventListener('ExportDone', function (ev) {
    const d = ev.Data || {};
    appendLog('Exported: ' + (d.summaryPath || '') + ' | Figs: ' + (d.figDir || ''));
  });

  htmlComponent.addEventListener('Error', function (ev) {
    setRunning(false);
    setStatus('error', 'ERROR');
    appendLog('ERROR: ' + ev.Data);
  });

  bindControls();
  window.addEventListener('resize', redrawAllCharts);
  htmlComponent.sendEventToMATLAB('InitReady', {});
}

function bindControls() {
  document.getElementById('presetSelect').addEventListener('change', function (e) {
    const p = e.target.value;
    if (p === 'reduced30') {
      setInputs(30, 1000, 100, 'accelerator', 'MIDC', 15);
    } else if (p === 'reduced120') {
      setInputs(120, 1000, 100, 'accelerator', 'MIDC', 15);
    } else if (p === 'full1180') {
      setInputs(1180, 10000, 5, 'accelerator', 'MIDC', 15);
    } else if (p === 'step15') {
      setInputs(5, 1000, 100, 'normal', 'Constant', 15);
    }
  });

  document.getElementById('btnModeMIDC').addEventListener('click', function () {
    setDriveSource('MIDC');
  });
  document.getElementById('btnModeConst').addEventListener('click', function () {
    setDriveSource('Constant');
  });

  document.getElementById('constSpeed').addEventListener('input', function (e) {
    const v = parseFloat(e.target.value);
    document.getElementById('constSpeedVal').textContent = v.toFixed(1) + ' m/s (' + (v * 3.6).toFixed(0) + ' km/h)';
  });
  document.getElementById('soc0').addEventListener('input', function (e) {
    document.getElementById('socVal').textContent = e.target.value + '%';
  });
  document.getElementById('ambientC').addEventListener('input', function (e) {
    document.getElementById('ambVal').textContent = e.target.value + ' °C';
  });

  document.getElementById('btnRun').addEventListener('click', function () {
    const payload = collectConfig();
    resetLiveBuffers(payload);
    setRunning(true);
    setStatus('running', '0.0 / ' + payload.stopTime_s + ' s');
    appendLog('Launching Simulink (' + payload.stopTime_s + ' s, fsw=' + payload.fsw_Hz + ' Hz, Ts=' + payload.ts_us + ' us, ' + payload.driveSource + ')...');
    window.htmlComponent.sendEventToMATLAB('RunSimulation', payload);
  });

  document.getElementById('btnStop').addEventListener('click', function () {
    setStatus('running', 'STOPPING...');
    appendLog('Stop requested by user.');
    window.htmlComponent.sendEventToMATLAB('StopSimulation', {});
  });

  document.getElementById('btnOpenModel').addEventListener('click', function () {
    window.htmlComponent.sendEventToMATLAB('OpenModel', { block: '' });
  });

  document.getElementById('btnExport').addEventListener('click', function () {
    window.htmlComponent.sendEventToMATLAB('ExportResults', {});
  });

  document.querySelectorAll('.mimic-node').forEach(function (node) {
    node.addEventListener('click', function () {
      const blk = node.getAttribute('data-block');
      window.htmlComponent.sendEventToMATLAB('OpenModel', { block: blk });
      appendLog('Opened Simulink block: ' + blk);
    });
  });

  document.querySelectorAll('.tab-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
      btn.classList.add('active');
      document.getElementById('tab-' + btn.getAttribute('data-tab')).classList.add('active');
      setTimeout(redrawAllCharts, 20);
    });
  });
}

function setInputs(stopTime, fsw, tsUs, simMode, src, spd) {
  document.getElementById('stopTime').value = stopTime;
  document.getElementById('fswHz').value = fsw;
  document.getElementById('tsUs').value = tsUs;
  document.getElementById('simMode').value = simMode;
  setDriveSource(src);
  document.getElementById('constSpeed').value = spd;
  document.getElementById('constSpeedVal').textContent = Number(spd).toFixed(1) + ' m/s (' + (spd * 3.6).toFixed(0) + ' km/h)';
}

function setDriveSource(src) {
  driveSource = src;
  document.getElementById('btnModeMIDC').classList.toggle('active', src === 'MIDC');
  document.getElementById('btnModeConst').classList.toggle('active', src === 'Constant');
  document.getElementById('constSpeed').disabled = (src === 'MIDC');
}

function collectConfig() {
  return {
    stopTime_s: parseFloat(document.getElementById('stopTime').value) || 30,
    fsw_Hz: parseFloat(document.getElementById('fswHz').value) || 1000,
    ts_us: parseFloat(document.getElementById('tsUs').value) || 100,
    simMode: document.getElementById('simMode').value,
    driveSource: driveSource,
    constSpeed_mps: parseFloat(document.getElementById('constSpeed').value) || 15,
    soc0_pct: parseFloat(document.getElementById('soc0').value) || 90,
    mass_kg: parseFloat(document.getElementById('massKg').value) || 1600,
    Cd: parseFloat(document.getElementById('cdVal').value) || 0.34,
    ambient_C: parseFloat(document.getElementById('ambientC').value) || 25
  };
}

function applyInitPayload(data) {
  if (!data) return;
  if (data.params) renderParamTable(data.params);
  if (data.cachedResult) {
    applySimResult(data.cachedResult);
    setStatus('ready', 'CACHED RUN');
    appendLog('Loaded cached simulation data (' + data.cachedResult.kpis.stopTime_s + ' s).');
  } else {
    setStatus('idle', 'READY');
    appendLog('SCADA connected to SyrosEV_HighFidelity.slx.');
  }
}

function applySimResult(res) {
  if (!res || !res.series || !res.kpis) return;
  latestData = res;
  const k = res.kpis;
  document.getElementById('kpiDist').textContent = fmt(k.distance_km, 3);
  document.getElementById('kpiWhKm').textContent = fmt(k.wh_per_km, 1);
  document.getElementById('kpiSoc').textContent = fmt(k.final_soc * 100, 2);
  document.getElementById('kpiVolt').textContent = fmt(k.min_pack_voltage_V, 1) + ' / ' + fmt(k.max_pack_voltage_V, 1);
  document.getElementById('kpiCurr').textContent = fmt(k.max_pack_current_A, 1);
  document.getElementById('kpiTrq').textContent = fmt(k.max_torque_Nm, 1);
  document.getElementById('kpiRpm').textContent = fmt(k.max_motor_rpm, 0);
  document.getElementById('kpiTemp').textContent = fmt(k.max_pack_temp_K - 273.15, 1) + ' °C';
  document.getElementById('kpiWall').textContent = fmt(k.wallTime_s, 1) + ' s wall';

  document.getElementById('mimicBatt').textContent = fmt(k.min_pack_voltage_V, 0) + '-' + fmt(k.max_pack_voltage_V, 0) + ' V · ' + fmt(k.final_soc * 100, 1) + '%';
  document.getElementById('mimicInv').textContent = fmt(k.fsw_Hz, 0) + ' Hz · ' + fmt(k.ts_us, 0) + ' µs';
  document.getElementById('mimicMot').textContent = fmt(k.max_torque_Nm, 1) + ' N·m · ' + fmt(k.max_motor_rpm, 0) + ' rpm';
  document.getElementById('mimicCtrl').textContent = k.driveSource || 'MIDC';
  document.getElementById('mimicVeh').textContent = fmt(k.distance_km, 3) + ' km';
  document.getElementById('mimicSummary').textContent = 'Run: ' + k.stopTime_s + ' s | ' + fmt(k.wh_per_km, 1) + ' Wh/km | Wall ' + fmt(k.wallTime_s, 1) + ' s';

  if (res.params) renderParamTable(res.params);
  appendLog('Simulation complete: ' + k.stopTime_s + ' s, ' + fmt(k.distance_km, 3) + ' km, ' + fmt(k.wh_per_km, 1) + ' Wh/km, wall ' + fmt(k.wallTime_s, 1) + ' s.');
  redrawAllCharts();
}

function redrawAllCharts() {
  if (!latestData) return;
  const s = latestData.series;
  const t = s.t;
  const speedRefKmh = s.vRef.map(v => v * 3.6);
  const speedVehKmh = s.vVeh.map(v => v * 3.6);
  const socPct = s.soc.map(v => v * 100);
  const tempC = s.tempK.map(v => v - 273.15);
  const rpm = s.omegaM.map(w => Math.abs(w) * 60 / (2 * Math.PI));
  const pDcKw = s.pDcW.map(w => w / 1000);

  drawChart('chOvSpeed', t, [
    { name: 'MIDC Ref', y: speedRefKmh, color: '#00d4ff' },
    { name: 'Vehicle', y: speedVehKmh, color: '#22c55e' }
  ], 'km/h');
  drawChart('chOvTorque', t, [{ name: 'Torque', y: s.torque, color: '#f59e0b' }], 'N·m');
  drawChart('chOvBatt', t, [
    { name: 'Voltage (V)', y: s.vPack, color: '#38bdf8' },
    { name: 'Current (A)', y: s.iPack, color: '#ef4444' }
  ], 'V / A');
  drawChart('chOvThermal', t, [
    { name: 'SOC (%)', y: socPct, color: '#22c55e' },
    { name: 'Temp (°C)', y: tempC, color: '#a78bfa' }
  ], '% / °C');

  drawChart('chDrvSpeed', t, [
    { name: 'Ref', y: speedRefKmh, color: '#00d4ff' },
    { name: 'Vehicle', y: speedVehKmh, color: '#22c55e' }
  ], 'km/h');
  drawChart('chDrvRpm', t, [{ name: 'Motor rpm', y: rpm, color: '#38bdf8' }], 'rpm');
  drawChart('chDrvTorque', t, [{ name: 'Torque', y: s.torque, color: '#f59e0b' }], 'N·m');
  drawChart('chDrvDist', t, [{ name: 'Distance', y: s.distKm, color: '#22c55e' }], 'km');

  drawChart('chBatVolt', t, [{ name: 'Pack V', y: s.vPack, color: '#38bdf8' }], 'V');
  drawChart('chBatCurr', t, [{ name: 'Pack I', y: s.iPack, color: '#ef4444' }], 'A');
  drawChart('chBatPower', t, [
    { name: 'DC Power (kW)', y: pDcKw, color: '#f59e0b' },
    { name: 'Heat (W/100)', y: s.heatW.map(h => h / 100), color: '#a78bfa' }
  ], 'kW');
  drawChart('chBatTemp', t, [{ name: 'Temp (°C)', y: tempC, color: '#a78bfa' }], '°C');
}

function drawChart(canvasId, xArr, seriesList, yUnit) {
  const canvas = document.getElementById(canvasId);
  if (!canvas || !xArr || xArr.length === 0) return;
  const rect = canvas.parentElement.getBoundingClientRect();
  if (rect.width < 20 || rect.height < 20) return;

  const dpr = window.devicePixelRatio || 1;
  canvas.width = Math.floor(rect.width * dpr);
  canvas.height = Math.floor(rect.height * dpr);
  const ctx = canvas.getContext('2d');
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

  const W = rect.width, H = rect.height;
  const pad = { l: 48, r: 12, t: 10, b: 22 };
  const pw = W - pad.l - pad.r, ph = H - pad.t - pad.b;

  let yMin = Infinity, yMax = -Infinity;
  seriesList.forEach(s => {
    for (let i = 0; i < s.y.length; i++) {
      if (s.y[i] < yMin) yMin = s.y[i];
      if (s.y[i] > yMax) yMax = s.y[i];
    }
  });
  if (yMin === yMax) { yMin -= 1; yMax += 1; }
  const yPad = (yMax - yMin) * 0.08;
  yMin -= yPad; yMax += yPad;
  const xMin = xArr[0], xMax = xArr[xArr.length - 1] || 1;

  ctx.clearRect(0, 0, W, H);

  // Gridlines
  ctx.strokeStyle = 'rgba(255,255,255,0.07)';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#8ea4c0';
  ctx.font = '10px Consolas, monospace';
  for (let i = 0; i <= 4; i++) {
    const gy = pad.t + (ph * i) / 4;
    ctx.beginPath(); ctx.moveTo(pad.l, gy); ctx.lineTo(W - pad.r, gy); ctx.stroke();
    const val = yMax - ((yMax - yMin) * i) / 4;
    ctx.fillText(val.toFixed(Math.abs(val) >= 100 ? 0 : 1), 4, gy + 3);
  }
  for (let i = 0; i <= 4; i++) {
    const gx = pad.l + (pw * i) / 4;
    ctx.beginPath(); ctx.moveTo(gx, pad.t); ctx.lineTo(gx, H - pad.b); ctx.stroke();
    const tv = xMin + ((xMax - xMin) * i) / 4;
    ctx.fillText(tv.toFixed(1) + 's', gx - 10, H - 6);
  }

  // Series
  seriesList.forEach(s => {
    ctx.strokeStyle = s.color;
    ctx.lineWidth = 1.6;
    ctx.beginPath();
    for (let i = 0; i < xArr.length; i++) {
      const px = pad.l + ((xArr[i] - xMin) / (xMax - xMin)) * pw;
      const py = pad.t + ((yMax - s.y[i]) / (yMax - yMin)) * ph;
      if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.stroke();
  });

  chartRegistry[canvasId] = { xArr, seriesList, pad, pw, ph, xMin, xMax, yUnit };
  if (!canvas.dataset.bound) {
    canvas.dataset.bound = '1';
    canvas.addEventListener('mousemove', function (ev) {
      const reg = chartRegistry[canvasId];
      if (!reg) return;
      const r = canvas.getBoundingClientRect();
      const mx = ev.clientX - r.left;
      if (mx < reg.pad.l || mx > r.width - reg.pad.r) { hideTooltip(); return; }
      const tVal = reg.xMin + ((mx - reg.pad.l) / reg.pw) * (reg.xMax - reg.xMin);
      const idx = nearestIdx(reg.xArr, tVal);
      const lines = ['t = ' + reg.xArr[idx].toFixed(2) + ' s'];
      reg.seriesList.forEach(s => lines.push(s.name + ': ' + s.y[idx].toFixed(2)));
      showTooltip(ev.clientX + 12, ev.clientY - 12, lines.join('\n'));
    });
    canvas.addEventListener('mouseleave', hideTooltip);
  }
}

function nearestIdx(arr, target) {
  let lo = 0, hi = arr.length - 1;
  while (lo < hi) {
    const mid = (lo + hi) >> 1;
    if (arr[mid] < target) lo = mid + 1; else hi = mid;
  }
  return lo;
}

function showTooltip(x, y, text) {
  const tip = document.getElementById('chartTooltip');
  tip.textContent = text;
  tip.style.left = x + 'px';
  tip.style.top = y + 'px';
  tip.style.display = 'block';
}
function hideTooltip() { document.getElementById('chartTooltip').style.display = 'none'; }

function renderParamTable(params) {
  const tbody = document.querySelector('#paramTable tbody');
  tbody.innerHTML = '';
  Object.keys(params).forEach(k => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td>' + k + '</td><td>' + params[k] + '</td>';
    tbody.appendChild(tr);
  });
}

function resetLiveBuffers(cfg) {
  latestData = {
    kpis: {
      stopTime_s: cfg.stopTime_s, fsw_Hz: cfg.fsw_Hz, ts_us: cfg.ts_us,
      driveSource: cfg.driveSource, distance_km: 0, energy_Wh: 0, wh_per_km: 0,
      final_soc: cfg.soc0_pct / 100, max_speed_mps: 0, max_torque_Nm: 0,
      max_motor_rpm: 0, max_pack_current_A: 0, min_pack_voltage_V: 0,
      max_pack_voltage_V: 0, max_pack_temp_K: cfg.ambient_C + 273.15, wallTime_s: 0
    },
    series: { t: [], vRef: [], vVeh: [], torque: [], vPack: [], iPack: [], soc: [], tempK: [], omegaM: [], pDcW: [], distKm: [], heatW: [] }
  };
}

function applyLiveTick(tick) {
  if (!tick) return;
  const pct = tick.stopTime_s > 0 ? Math.min(100, (tick.tSim / tick.stopTime_s) * 100) : 0;
  setStatus('running', tick.tSim.toFixed(1) + ' / ' + tick.stopTime_s.toFixed(0) + ' s (' + pct.toFixed(0) + '%)');
  if (!tick.hasSample || !latestData) return;

  const s = latestData.series;
  const v = tick.sample; // [vRef, vVeh, torque, vPack, iPack, soc, tempK, omegaM, pDcW, distKm, heatW]
  if (s.t.length === 0 || tick.tSim > s.t[s.t.length - 1]) {
    s.t.push(tick.tSim);
    s.vRef.push(v[0]); s.vVeh.push(v[1]); s.torque.push(v[2]);
    s.vPack.push(v[3]); s.iPack.push(v[4]); s.soc.push(v[5]);
    s.tempK.push(v[6]); s.omegaM.push(v[7]); s.pDcW.push(v[8]);
    s.distKm.push(v[9]); s.heatW.push(v.length > 10 ? v[10] : 0);
  }
  const k = latestData.kpis;
  k.distance_km = v[9];
  k.final_soc = v[5];
  k.max_torque_Nm = Math.max(k.max_torque_Nm, Math.abs(v[2]));
  k.max_motor_rpm = Math.max(k.max_motor_rpm, Math.abs(v[7]) * 60 / (2 * Math.PI));
  k.max_pack_current_A = Math.max(k.max_pack_current_A, Math.abs(v[4]));
  k.min_pack_voltage_V = k.min_pack_voltage_V === 0 ? v[3] : Math.min(k.min_pack_voltage_V, v[3]);
  k.max_pack_voltage_V = Math.max(k.max_pack_voltage_V, v[3]);
  k.max_pack_temp_K = Math.max(k.max_pack_temp_K, v[6]);
  k.wallTime_s = tick.wallTime_s;

  document.getElementById('kpiDist').textContent = fmt(k.distance_km, 3);
  document.getElementById('kpiSoc').textContent = fmt(k.final_soc * 100, 2);
  document.getElementById('kpiVolt').textContent = fmt(v[3], 1) + ' V';
  document.getElementById('kpiCurr').textContent = fmt(v[4], 1);
  document.getElementById('kpiTrq').textContent = fmt(v[2], 1);
  document.getElementById('kpiRpm').textContent = fmt(Math.abs(v[7]) * 60 / (2 * Math.PI), 0);
  document.getElementById('kpiTemp').textContent = fmt(v[6] - 273.15, 1) + ' °C';
  document.getElementById('kpiWall').textContent = fmt(tick.wallTime_s, 1) + ' s wall';

  document.getElementById('mimicBatt').textContent = fmt(v[3], 1) + ' V · ' + fmt(v[5] * 100, 1) + '%';
  document.getElementById('mimicMot').textContent = fmt(v[2], 1) + ' N·m · ' + fmt(Math.abs(v[7]) * 60 / (2 * Math.PI), 0) + ' rpm';
  document.getElementById('mimicVeh').textContent = fmt(v[9], 3) + ' km';
  document.getElementById('mimicSummary').textContent = 'LIVE t = ' + tick.tSim.toFixed(1) + ' s';

  redrawAllCharts();
}

function setRunning(flag) {
  document.getElementById('btnRun').disabled = flag;
  document.getElementById('btnStop').disabled = !flag;
  document.getElementById('btnRun').textContent = flag ? 'Running...' : '▶ Run Simulation';
}
function setStatus(cls, text) {
  const pill = document.getElementById('statusPill');
  pill.className = 'status-pill ' + cls;
  document.getElementById('statusText').textContent = text;
}
function appendLog(msg) {
  const box = document.getElementById('logBox');
  const ts = new Date().toLocaleTimeString();
  box.textContent = '[' + ts + '] ' + msg + '\n' + box.textContent;
}
function fmt(n, d) {
  if (n === undefined || n === null || isNaN(n)) return '—';
  return Number(n).toFixed(d);
}
