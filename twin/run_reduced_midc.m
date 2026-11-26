%% run_reduced_midc
% Reduced switched run: 1 kHz PWM / 0.1 ms fixed step / 120 s MIDC segment.
% The saved model keeps the exact 10 kHz / 5 us configuration; this script
% overrides only the SimulationInput used for the reduced run.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
run(fullfile(here,'high_fidelity_init.m'));

model = 'SyrosEV_HighFidelity';
modelPath = fullfile(here,[model '.slx']);
open_system(modelPath);

if ~exist('stopTime_s','var'), stopTime_s = 30; end
if ~exist('fsw_reduced_Hz','var'), fsw_reduced_Hz = 1000; end
if ~exist('Ts_reduced_s','var'), Ts_reduced_s = 1e-4; end

pwmPath = Simulink.ID.getFullName([model ':4330']);
zohPath = Simulink.ID.getFullName([model ':4043']);
solverPath = Simulink.ID.getFullName([model ':1045']);

in = Simulink.SimulationInput(model);
in = in.setModelParameter('StopTime',num2str(stopTime_s));
in = in.setModelParameter('FixedStep',num2str(Ts_reduced_s));
in = in.setModelParameter('SimulationMode','accelerator');
in = in.setBlockParameter(pwmPath,'fsw',num2str(fsw_reduced_Hz));
in = in.setBlockParameter(pwmPath,'Ts',num2str(Ts_reduced_s));
in = in.setBlockParameter(zohPath,'SampleTime',num2str(Ts_reduced_s));
in = in.setBlockParameter(solverPath,'LocalSolverSampleTime',num2str(Ts_reduced_s));

tic;
out = sim(in);
wallTime_s = toc;

L = out.twin_log;
t = L.time;
Y = L.signals.values;
distance_km = Y(end,10);
energy_Wh = trapz(t,Y(:,4).*Y(:,5))/3600;
wh_per_km = energy_Wh/max(distance_km,eps);
max_speed_mps = max(Y(:,2));
max_torque_Nm = max(abs(Y(:,3)));
max_motor_rpm = max(abs(Y(:,8)))*60/(2*pi);
max_pack_current_A = max(abs(Y(:,5)));
max_pack_temp_K = max(Y(:,7));
min_pack_voltage_V = min(Y(:,4));
max_pack_voltage_V = max(Y(:,4));
final_soc = Y(end,6);

runInfo = struct();
runInfo.mode = 'reduced switched';
runInfo.stopTime_s = stopTime_s;
runInfo.fsw_Hz = fsw_reduced_Hz;
runInfo.Ts_s = Ts_reduced_s;
runInfo.simulationMode = 'accelerator';
runInfo.wallTime_s = wallTime_s;
runInfo.note = sprintf('%.0f s MIDC segment; saved model remains 10 kHz / 5 us.',stopTime_s);

summary = table( ...
    string(runInfo.mode), stopTime_s, fsw_reduced_Hz, Ts_reduced_s, ...
    distance_km, energy_Wh, wh_per_km, final_soc, ...
    max_speed_mps, max_torque_Nm, max_motor_rpm, ...
    max_pack_current_A, min_pack_voltage_V, max_pack_voltage_V, ...
    max_pack_temp_K, wallTime_s, ...
    'VariableNames', {'Mode','StopTime_s','Fsw_Hz','Ts_s', ...
    'Distance_km','Energy_Wh','Wh_per_km','FinalSOC', ...
    'MaxSpeed_mps','MaxTorque_Nm','MaxMotor_rpm', ...
    'MaxPackCurrent_A','MinPackVoltage_V','MaxPackVoltage_V', ...
    'MaxPackTemp_K','WallTime_s'});

writetable(summary,fullfile(here,'twin_reduced_summary.csv'));
save(fullfile(here,'twin_reduced_results.mat'),'out','runInfo','summary','-v7.3');

figDir = fullfile(here,'figures_reduced');
simOut = out;
run(fullfile(here,'plot_high_fidelity_results.m'));

fprintf('Reduced run complete: %.1f s MIDC, %.3f km, %.3f Wh/km, final SOC %.4f, wall %.1f s\n', ...
    stopTime_s,distance_km,wh_per_km,final_soc,wallTime_s);
disp(summary);
