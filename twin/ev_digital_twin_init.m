%% ev_digital_twin_init
% Initialises SyrosEV_DigitalTwin.slx from the three Unit workbooks.
% The workbooks are read directly; no duplicate parameter table is kept here.

here = fileparts(mfilename('fullpath'));
if isempty(here)
    here = pwd;
end
root = fullfile(here,'..');
u1 = fullfile(root,'23EEE361_Unit1_Team_Workbook_FILLED.xlsx');
u2 = fullfile(root,'23EEE361_Unit2_Team_Workbook.xlsx');
u3 = fullfile(root,'23EEE361_Unit3_Team_Workbook.xlsx');

% ---------- Unit 1: vehicle, motor ratings, MIDC cycle ----------
twin.vehicle.m = readmatrix(u1,'Sheet','3_Dynamics','Range','C7:C7');
twin.vehicle.Cd = readmatrix(u1,'Sheet','3_Dynamics','Range','C8:C8');
twin.vehicle.A = readmatrix(u1,'Sheet','3_Dynamics','Range','C10:C10');
twin.vehicle.mu = readmatrix(u1,'Sheet','3_Dynamics','Range','C11:C11');
twin.vehicle.rho = readmatrix(u1,'Sheet','3_Dynamics','Range','C12:C12');
twin.vehicle.g = readmatrix(u1,'Sheet','3_Dynamics','Range','C13:C13');
twin.vehicle.r = readmatrix(u1,'Sheet','3_Dynamics','Range','C15:C15');
twin.vehicle.G = readmatrix(u1,'Sheet','3_Dynamics','Range','C16:C16');
twin.drivetrain.etaT = readmatrix(u1,'Sheet','3_Dynamics','Range','C17:C17');
twin.drivetrain.etaM = readmatrix(u1,'Sheet','3_Dynamics','Range','C18:C18');
twin.drivetrain.etaPC = readmatrix(u1,'Sheet','3_Dynamics','Range','C19:C19');
twin.drivetrain.regen = readmatrix(u1,'Sheet','3_Dynamics','Range','C20:C20');
twin.vehicle.etaChain = readmatrix(u1,'Sheet','3_Dynamics','Range','C24:C24');
twin.battery.energyUsable_kWh = readmatrix(u1,'Sheet','3_Dynamics','Range','C23:C23');

twin.motor.Pmax_W = 1000*readmatrix(u1,'Sheet','1_Specs','Range','D13:D13');
twin.motor.Tmax_Nm = readmatrix(u1,'Sheet','1_Specs','Range','D14:D14');
twin.motor.rpmMax = readmatrix(u1,'Sheet','1_Specs','Range','D15:D15');
twin.motor.inertia_kgm2 = 0.05;   % assumption: rotor + reducer reflected inertia
twin.charger.Pac_kW = readmatrix(u1,'Sheet','1_Specs','Range','D16:D16');
twin.charger.Pdc_kW = readmatrix(u1,'Sheet','1_Specs','Range','D17:D17');
twin.charger.tDC_min = readmatrix(u1,'Sheet','1_Specs','Range','D18:D18');

% ---------- Unit 2: cell, pack, thermal ----------
twin.cell.Vnom = readmatrix(u2,'Sheet','5_Cell','Range','B9:B9');
twin.cell.Vmax = readmatrix(u2,'Sheet','5_Cell','Range','B10:B10');
twin.cell.Vmin = readmatrix(u2,'Sheet','5_Cell','Range','B11:B11');
twin.cell.Ah = readmatrix(u2,'Sheet','5_Cell','Range','B12:B12');
twin.cell.mass_kg = readmatrix(u2,'Sheet','5_Cell','Range','B13:B13')/1000;
twin.cell.Icont_A = readmatrix(u2,'Sheet','5_Cell','Range','B18:B18');
twin.cell.Ichg_A = readmatrix(u2,'Sheet','5_Cell','Range','B19:B19');
twin.cell.R0_Ohm = readmatrix(u2,'Sheet','5_Cell','Range','B20:B20');

twin.pack.Ns = readmatrix(u2,'Sheet','6_Pack','Range','B5:B5');
twin.pack.Np = readmatrix(u2,'Sheet','6_Pack','Range','B6:B6');
twin.pack.Ah = readmatrix(u2,'Sheet','6_Pack','Range','B11:B11');
twin.pack.Vmax = readmatrix(u2,'Sheet','6_Pack','Range','B12:B12');
twin.pack.Vmin = readmatrix(u2,'Sheet','6_Pack','Range','B13:B13');
twin.pack.massCells_kg = readmatrix(u2,'Sheet','6_Pack','Range','B14:B14');
twin.pack.mass_kg = readmatrix(u2,'Sheet','6_Pack','Range','B15:B15');
twin.pack.energy_kWh = readmatrix(u2,'Sheet','6_Pack','Range','B9:B9');

twin.thermal.Rpack_Ohm = readmatrix(u2,'Sheet','9_Thermal','Range','B7:B7');
twin.thermal.cp_JkgK = readmatrix(u2,'Sheet','9_Thermal','Range','B14:B14');
twin.thermal.heatMIDC_Wh = readmatrix(u2,'Sheet','9_Thermal','Range','B8:B8');
twin.thermal.ambientK = 298.15;
twin.thermal.hA_WK = 20;          % assumption: liquid-cooled pack sink

twin.pack.Vnom = twin.pack.Ns*twin.cell.Vnom;
twin.pack.thermalCap_JK = twin.pack.massCells_kg*twin.thermal.cp_JkgK;

% ---------- Unit 3: inverter limits and PWM data ----------
twin.inverter.Vdc = readmatrix(u3,'Sheet','12_PWM','Range','B5:B5');
twin.inverter.m = readmatrix(u3,'Sheet','12_PWM','Range','B6:B6');
twin.inverter.mf = readmatrix(u3,'Sheet','12_PWM','Range','B7:B7');
twin.inverter.fsw_Hz = readmatrix(u3,'Sheet','11_Inverter','Range','B8:B8');
twin.inverter.cosPhi = readmatrix(u3,'Sheet','11_Inverter','Range','B9:B9');
twin.inverter.Vclass = readmatrix(u3,'Sheet','11_Inverter','Range','B18:B18');
twin.inverter.Irated_A = readmatrix(u3,'Sheet','11_Inverter','Range','B19:B19');

% ---------- Unit 1 MIDC cycle ----------
twin.cycle.time_s = readmatrix(u1,'Sheet','3_MIDC','Range','A5:A1185');
v_kmh = readmatrix(u1,'Sheet','3_MIDC','Range','B5:B1185');
twin.cycle.speed_mps = v_kmh/3.6;
twin.cycle.accel_mps2 = gradient(twin.cycle.speed_mps,1);
twin.cycle.stopTime_s = twin.cycle.time_s(end);

driveCycleSpeed = timeseries(twin.cycle.speed_mps,twin.cycle.time_s);
driveCycleAccel = timeseries(twin.cycle.accel_mps2,twin.cycle.time_s);

% ---------- Derived lumped parameters ----------
twin.vehicle.mEquiv_kg = twin.vehicle.m + ...
    twin.motor.inertia_kgm2*(twin.vehicle.G/twin.vehicle.r)^2;
twin.vehicle.aeroConst = 0.5*twin.vehicle.rho*twin.vehicle.Cd*twin.vehicle.A;
twin.vehicle.rollConst_N = twin.vehicle.mu*twin.vehicle.m*twin.vehicle.g;
twin.vehicle.torquePerForce = twin.vehicle.r/twin.vehicle.G;
twin.vehicle.forcePerTorque = twin.vehicle.G/twin.vehicle.r;
twin.vehicle.motorRadPerMps = twin.vehicle.G/twin.vehicle.r;
twin.battery.SOC0 = 0.90;         % Unit 2 BMS starting SoC

fprintf('Digital twin initialised: %.1f s MIDC, pack %.1f V / %.1f Ah, m_eq %.1f kg\n', ...
    twin.cycle.stopTime_s,twin.pack.Vnom,twin.pack.Ah,twin.vehicle.mEquiv_kg);
