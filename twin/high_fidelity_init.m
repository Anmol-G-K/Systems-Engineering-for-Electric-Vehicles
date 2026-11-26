%% high_fidelity_init
% Initialises SyrosEV_HighFidelity.slx from the three Unit workbooks.

here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
root = fullfile(here,'..');
u1 = fullfile(root,'23EEE361_Unit1_Team_Workbook_FILLED.xlsx');
u2 = fullfile(root,'23EEE361_Unit2_Team_Workbook.xlsx');
u3 = fullfile(root,'23EEE361_Unit3_Team_Workbook.xlsx');

% Unit 1 vehicle and cycle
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
twin.drivetrain.etaChain = readmatrix(u1,'Sheet','3_Dynamics','Range','C24:C24');

twin.motor.Pmax_W = 1000*readmatrix(u1,'Sheet','1_Specs','Range','D13:D13');
twin.motor.Tmax_Nm = readmatrix(u1,'Sheet','1_Specs','Range','D14:D14');
twin.motor.rpmMax = readmatrix(u1,'Sheet','1_Specs','Range','D15:D15');
twin.motor.inertia_kgm2 = 5e-6;
twin.motor.eff_percent = 100*twin.drivetrain.etaM*twin.drivetrain.etaPC;
twin.motor.thermalMass_JK = 50000;

% Unit 3 PMSM parameters (14_dq_Model; calibrated to Kia nameplate)
twin.motor.polePairs = readmatrix(u3,'Sheet','14_dq_Model','Range','B6:B6');
twin.motor.flux_Wb = readmatrix(u3,'Sheet','14_dq_Model','Range','B7:B7');
twin.motor.Ld_H = readmatrix(u3,'Sheet','14_dq_Model','Range','B8:B8');
twin.motor.Lq_H = readmatrix(u3,'Sheet','14_dq_Model','Range','B9:B9');
twin.motor.Rs_Ohm = readmatrix(u3,'Sheet','14_dq_Model','Range','B10:B10');
twin.motor.Ipeak_A = readmatrix(u3,'Sheet','14_dq_Model','Range','B11:B11');

% Unit 2 battery and thermal
twin.pack.Ns = readmatrix(u2,'Sheet','6_Pack','Range','B5:B5');
twin.pack.Np = readmatrix(u2,'Sheet','6_Pack','Range','B6:B6');
twin.pack.Ah = readmatrix(u2,'Sheet','6_Pack','Range','B11:B11');
twin.pack.Vnom = twin.pack.Ns*readmatrix(u2,'Sheet','5_Cell','Range','B9:B9');
twin.pack.Rpack_Ohm = readmatrix(u2,'Sheet','9_Thermal','Range','B7:B7');
twin.pack.massCells_kg = readmatrix(u2,'Sheet','6_Pack','Range','B14:B14');
twin.thermal.cp_JkgK = readmatrix(u2,'Sheet','9_Thermal','Range','B14:B14');
twin.thermal.ambientK = 298.15;
twin.thermal.area_m2 = 2.0;
twin.thermal.h_Wm2K = 10.0;
twin.pack.thermalCap_JK = twin.pack.massCells_kg*twin.thermal.cp_JkgK;
twin.battery.SOC0 = 0.90;
twin.battery.dcLink_F = 1000e-6;

% Unit 3 inverter and device data
twin.inverter.Vdc = readmatrix(u3,'Sheet','12_PWM','Range','B5:B5');
twin.inverter.fsw_Hz = readmatrix(u3,'Sheet','11_Inverter','Range','B8:B8');
twin.inverter.Irated_A = readmatrix(u3,'Sheet','11_Inverter','Range','B19:B19');
twin.inverter.Ipeak_A = twin.motor.Ipeak_A;
twin.inverter.Vlimit = twin.inverter.Vdc/sqrt(3);
twin.converter.Vce0 = readmatrix(u3,'Sheet','13_Losses','Range','B6:B6');
twin.converter.Rc = readmatrix(u3,'Sheet','13_Losses','Range','B7:B7');
twin.converter.Vd0 = readmatrix(u3,'Sheet','13_Losses','Range','B8:B8');
twin.converter.Rd = readmatrix(u3,'Sheet','13_Losses','Range','B9:B9');
twin.converter.EonPlusEoff_J = readmatrix(u3,'Sheet','13_Losses','Range','B10:B10');
twin.converter.Eon_J = 17.5e-3;   % Unit 3 13_Losses D10: Eon at 450 A, 400 V
twin.converter.Eoff_J = 29.0e-3;  % Unit 3 13_Losses D10: Eoff at 450 A, 400 V
twin.converter.Erec_J = readmatrix(u3,'Sheet','13_Losses','Range','B11:B11');
twin.converter.Iref_A = readmatrix(u3,'Sheet','13_Losses','Range','B12:B12');
twin.converter.Vref_V = readmatrix(u3,'Sheet','13_Losses','Range','B13:B13');

% Variables required by the copied native PWM Generator block.
fsw = twin.inverter.fsw_Hz;
Ts = 5e-6;   % must be <= 1/(10*fsw) for the native PWM generator

% MIDC
twin.cycle.time_s = readmatrix(u1,'Sheet','3_MIDC','Range','A5:A1185');
v_kmh = readmatrix(u1,'Sheet','3_MIDC','Range','B5:B1185');
twin.cycle.speed_mps = v_kmh/3.6;
twin.cycle.accel_mps2 = gradient(twin.cycle.speed_mps,1);
twin.cycle.stopTime_s = twin.cycle.time_s(end);

driveCycleSpeed = timeseries(twin.cycle.speed_mps,twin.cycle.time_s);
driveCycleAccel = timeseries(twin.cycle.accel_mps2,twin.cycle.time_s);

twin.vehicle.aeroConst = 0.5*twin.vehicle.rho*twin.vehicle.Cd*twin.vehicle.A;
twin.vehicle.rollConst_N = twin.vehicle.mu*twin.vehicle.m*twin.vehicle.g;
twin.vehicle.torquePerForce = twin.vehicle.r/twin.vehicle.G;
twin.vehicle.forcePerTorque = twin.vehicle.G/twin.vehicle.r;

fprintf('High-fidelity twin initialised: %.1f s, %.1f V, %.1f Ah, eff %.1f%%\n', ...
    twin.cycle.stopTime_s,twin.pack.Vnom,twin.pack.Ah,twin.motor.eff_percent);
