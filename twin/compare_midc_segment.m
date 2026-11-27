%% compare_midc_segment
% Compare the Unit 2 0_MIDC reference with the resolved Simulink simulation.
% Simulink is logged at 1 ms and averaged into 1 s bins, matching the Excel
% sheet's 1 s reference data.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
root = fileparts(here);
u2 = fullfile(root,'23EEE361_Unit2_Team_Workbook.xlsx');
matFile = fullfile(here,'twin_simulation_0_24.mat');
figDir = fullfile(here,'figures_reduced');
if ~exist(figDir,'dir'), mkdir(figDir); end

% Excel: t, v_kmh, v_mps, a, F, Pwheel, Pbatt, Ipack, Icell, SOC
ref = readmatrix(u2,'Sheet','0_MIDC','Range','A5:J29');
tRef = ref(:,1);

S = load(matFile);
L = S.out.twin_log;
tSim = L.time;
Y = L.signals.values;

% 1 s averages of the 1 ms simulation log
tAvg = (1:24)';
M = zeros(numel(tAvg),10);
for j = 1:numel(tAvg)
    k = tSim >= (j-1) & tSim < j;
    M(j,:) = mean(Y(k,1:10),1);
end

kRef = tRef >= 1 & tRef <= 24;
vRef = ref(kRef,3);
iRef = ref(kRef,8);
socRef = ref(kRef,10);
vSim = M(:,2);
iSim = M(:,5);
socSim = M(:,6);
vPack = M(:,4);
Rpack = 0.066352;
vIR = 398.613 - iSim*Rpack;

fig = figure('Color','w','Position',[100 100 1000 850]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');

nexttile;
plot(tRef(kRef),vRef,'LineWidth',1.6); hold on;
plot(tAvg,vSim,'LineWidth',1.6);
grid on; ylabel('Speed (m/s)'); legend('Excel 0\_MIDC','Simulation','Location','best');
title('MIDC 0-24 s: Excel reference vs simulation (1 s averages)');

nexttile;
plot(tRef(kRef),iRef,'LineWidth',1.6); hold on;
plot(tAvg,iSim,'LineWidth',1.6);
grid on; ylabel('Pack current (A)'); legend('Excel 0\_MIDC','Simulation','Location','best');

nexttile;
plot(tRef(kRef),socRef,'LineWidth',1.6); hold on;
plot(tAvg,socSim,'LineWidth',1.6);
grid on; ylabel('SOC'); legend('Excel 0\_MIDC','Simulation','Location','best');

nexttile;
plot(tAvg,vPack,'LineWidth',1.6); hold on;
plot(tAvg,vIR,'--','LineWidth',1.4);
grid on; ylabel('Pack voltage (V)'); xlabel('Time (s)');
legend('Simulation terminal voltage','R_{pack}=0.0664 \Omega estimate','Location','best');

exportgraphics(fig,fullfile(figDir,'midc_reference_comparison.png'),'Resolution',180);

T = table(tRef(kRef),vRef,iRef,socRef, ...
    tAvg,vSim,iSim,socSim,vPack,vIR, ...
    'VariableNames',{'Excel_t_s','Excel_Speed_mps','Excel_PackCurrent_A','Excel_SOC', ...
    'Sim_t_s','Sim_Speed_mps','Sim_PackCurrent_A','Sim_SOC','Sim_PackVoltage_V','IR_Estimate_V'});
writetable(T,fullfile(here,'midc_reference_comparison.csv'));

fprintf('Averaged comparison saved. Excel max current %.1f A; Simulation max current %.1f A; Sim Vmin %.1f V\n', ...
    max(abs(iRef)),max(abs(iSim)),min(vPack));
