%% live_simulink_test
% Short, non-destructive live test for a licensed MATLAB/Simulink install.
% Runs the saved model with a reduced 1 kHz / 100 us / 2 s configuration,
% using a 15 m/s constant-speed step so the test exercises the drive path.
% writes a MAT file, CSV summary and white-background figures.
%
% Run from the repository root:
%   matlab -batch "run('scripts/live_simulink_test.m')"

here = fileparts(mfilename('fullpath'));
if isempty(here)
    here = pwd;
end
root = fileparts(here);
cd(root);
addpath(fullfile(root,'twin'));

runInfo = struct();
runInfo.mode = 'live constant-speed test';
runInfo.stopTime_s = 2;
runInfo.fsw_Hz = 1000;
runInfo.Ts_s = 1e-4;
runInfo.simulationMode = 'accelerator';
runInfo.driveSource = 'Constant 15 m/s';
runInfo.note = '2 s constant-speed step; saved model is not modified.';
runInfo.started = datestr(now,30);

fprintf('Initialising Syros EV dependencies...\n');
run(fullfile(root,'twin','high_fidelity_init.m'));

model = 'SyrosEV_HighFidelity';
modelPath = fullfile(root,'twin',[model '.slx']);
if ~isfile(modelPath)
    error('Model not found: %s', modelPath);
end
load_system(modelPath);

% Keep the reduced test variables explicit. The saved model remains 10 kHz/5 us.
fsw = runInfo.fsw_Hz;
Ts = runInfo.Ts_s;
twin.inverter.fsw_Hz = fsw;
assignin('base','fsw',fsw);
assignin('base','Ts',Ts);

pwmPath = Simulink.ID.getFullName([model ':4330']);
zohPath = Simulink.ID.getFullName([model ':4043']);
solverPath = Simulink.ID.getFullName([model ':1045']);

in = Simulink.SimulationInput(model);
in = in.setModelParameter('StopTime',num2str(runInfo.stopTime_s));
in = in.setModelParameter('FixedStep',num2str(runInfo.Ts_s));
in = in.setModelParameter('SimulationMode',runInfo.simulationMode);
in = in.setBlockParameter(pwmPath,'fsw',num2str(runInfo.fsw_Hz));
in = in.setBlockParameter(pwmPath,'Ts',num2str(runInfo.Ts_s));
in = in.setBlockParameter(zohPath,'SampleTime',num2str(runInfo.Ts_s));
in = in.setBlockParameter(solverPath,'LocalSolverSampleTime',num2str(runInfo.Ts_s));
in = in.setBlockParameter([model '/SpeedControl/MIDC_Test'],'sw','0');
in = in.setBlockParameter([model '/SpeedControl/ZeroSpeed'],'Value','15');
in = in.setVariable('fsw',runInfo.fsw_Hz);
in = in.setVariable('Ts',runInfo.Ts_s);

fprintf('Running %.1f s live test at fsw = %.0f Hz, Ts = %.0f us...\n', ...
    runInfo.stopTime_s,runInfo.fsw_Hz,runInfo.Ts_s*1e6);
tic;
out = sim(in);
runInfo.wallTime_s = toc;
runInfo.finished = datestr(now,30);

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

summary = table( ...
    string(runInfo.mode), runInfo.stopTime_s, runInfo.fsw_Hz, runInfo.Ts_s, ...
    distance_km, energy_Wh, wh_per_km, final_soc, ...
    max_speed_mps, max_torque_Nm, max_motor_rpm, ...
    max_pack_current_A, min_pack_voltage_V, max_pack_voltage_V, ...
    max_pack_temp_K, runInfo.wallTime_s, ...
    'VariableNames', {'Mode','StopTime_s','Fsw_Hz','Ts_s', ...
    'Distance_km','Energy_Wh','Wh_per_km','FinalSOC', ...
    'MaxSpeed_mps','MaxTorque_Nm','MaxMotor_rpm', ...
    'MaxPackCurrent_A','MinPackVoltage_V','MaxPackVoltage_V', ...
    'MaxPackTemp_K','WallTime_s'});

outDir = fullfile(root,'live-results');
figDir = fullfile(outDir,'figures');
if ~exist(outDir,'dir'), mkdir(outDir); end
if ~exist(figDir,'dir'), mkdir(figDir); end
stamp = datestr(now,'yyyymmdd_HHMMSS');
matFile = fullfile(outDir,['live_test_' stamp '.mat']);
csvFile = fullfile(outDir,['live_test_' stamp '_summary.csv']);
save(matFile,'out','runInfo','summary','-v7.3');
writetable(summary,csvFile);

simOut = out;
run(fullfile(root,'twin','plot_high_fidelity_results.m'));

fprintf('\nLive test complete in %.1f s wall time.\n',runInfo.wallTime_s);
fprintf('  MAT: %s\n',matFile);
fprintf('  CSV: %s\n',csvFile);
fprintf('  Figures: %s\n',figDir);
disp(summary);
