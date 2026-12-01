# Syros EV SCADA App Implementation Plan

- **Architecture**: Standalone programmatic MATLAB `uifigure` + `uihtml` (`twin/SyrosEV_SCADA_App.m`) hosting an offline HTML5/CSS3/JS SCADA frontend (`twin/scada_ui/index.html`, `styles.css`, `app.js`).
- **Archetype**: SCADA Dashboard (Left parameter/simulation control sidebar, top status & KPI strip, tabbed interactive Canvas/SVG telemetry & powertrain mimic workspace).
- **Simulink Integration**: Drives `twin/SyrosEV_HighFidelity.slx` via `high_fidelity_init.m` and `Simulink.SimulationInput` overrides (`StopTime`, `FixedStep`, `SimulationMode`, `fsw`, `Ts`, `MIDC_Test`, `ZeroSpeed`, `twin.vehicle.m`, `twin.vehicle.Cd`, `twin.battery.SOC0`, `twin.thermal.ambientK`) without mutating the saved `.slx` file.
- **Verification**: Launch `SyrosEV_SCADA_App` in MATLAB R2025a, verify `uihtml` loads cleanly without console/bridge errors, run a 5 s reduced MIDC simulation from the app backend, and confirm telemetry & KPIs populate.
