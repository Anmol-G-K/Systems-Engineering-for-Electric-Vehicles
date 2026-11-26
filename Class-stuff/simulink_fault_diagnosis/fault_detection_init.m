%% fault_detection_init
% Initialisation for FaultDiagnosis.slx.
% Pulls parameters and a real baseline window from the outputs of
% Class-stuff/AI_faultdetection_battery.m.

here = fileparts(mfilename('fullpath'));
if isempty(here)
    here = pwd;
end
addpath(here);

resultsFile = fullfile(here,'..','BatteryFaultAI_RealData_Results.mat');
S = load(resultsFile);

cfg = S.cfg;
classNames = S.classNames;

% Nearest-centroid model from the script (modelObjects{1}).
centroidModel = S.modelObjects{1};
mu = centroidModel.mu;
sigma = centroidModel.sigma;
centroids = centroidModel.centroids;

% Real MIDC cell window with strong current activity.
% Source 2 is the battery-model response used by the script.
source = S.sources{2};
windowStart = 964;
windowLength = cfg.windowSamples;
idx = windowStart:(windowStart+windowLength-1);

simTime = source.t(idx)' - source.t(idx(1));
simWindow = [simTime(:),source.I(idx),source.V(idx),source.T(idx)];

% Fault selection: 1=Normal, 2=CellImbalance, 3=IncreasedResistance,
% 4=ThermalAnomaly, 5=VoltageSensorBias, 6=ShortCircuitLike.
faultMode = 3;
injectionOnset_s = 40;
rampDuration_s = 20;
shortPulseWidth_s = 4;

% Mode-specific severity:
%   2: SoC loss, 3: extra ohms, 4: degC rise, 5: bias V, 6: extra A.
faultSeverity = 1.5*cfg.R0_datasheet_Ohm;

R0_measured_Ohm = cfg.R0_measured_Ohm;
tempCoeff_V_per_C = cfg.tempCoeff_V_per_C;
ocvSlope_V_per_soc = cfg.ocvSlope_V_per_soc;
ambientC = cfg.ambientC;
stopTime = 1;
