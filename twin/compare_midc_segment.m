%% compare_midc_segment
% Compare the Unit 2 0_MIDC reference with the reduced Simulink twin over
% the first 24 s of the MIDC cycle.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
root = fileparts(here);
u2 = fullfile(root,'23EEE361_Unit2_Team_Workbook.xlsx');
matFile = fullfile(here,'twin_reduced_0_24.mat');
figDir = fullfile(here,'figures_reduced');
if ~exist(figDir,'dir'), mkdir(figDir); end

% Excel reference: t, v_kmh, v_mps, a, F, Pwheel, Pbatt, Ipack, Icell, SOC
ref = readmatrix(u2,'Sheet','0_MIDC','Range','A5:J29');
tRef = ref(:,1);

S = load(matFile);
L = S.out.twin_log;
tSim = L.time;
Y = L.signals.values;

% Align both to the 0-24 s window
kRef = tRef >= 0 & tRef <= 24;
kSim = tSim >= 0 & tSim <= 24;
vRef = ref(kRef,3);
iRef = ref(kRef,8);
socRef = ref(kRef,10);
vSim = Y(kSim,2);
iSim = Y(kSim,5);
socSim = Y(kSim,6);
vPack = Y(kSim,4);
Rpack = 0.066352;
vIR = 398.613 - iSim*Rpack;

fig = figure('Color','w','Position',[100 100 1000 850]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');

nexttile;
plot(tRef(kRef),vRef,'LineWidth',1.6); hold on;
plot(tSim(kSim),vSim,'LineWidth',1.6);
grid on; ylabel('Speed (m/s)'); legend('Excel 0\_MIDC','Simulink reduced','Location','best');
title('MIDC 0-24 s: Excel reference vs reduced Simulink');

nexttile;
plot(tRef(kRef),iRef,'LineWidth',1.6); hold on;
plot(tSim(kSim),iSim,'LineWidth',1.6);
grid on; ylabel('Pack current (A)'); legend('Excel 0\_MIDC','Simulink reduced','Location','best');

nexttile;
plot(tRef(kRef),socRef,'LineWidth',1.6); hold on;
plot(tSim(kSim),socSim,'LineWidth',1.6);
grid on; ylabel('SOC'); legend('Excel 0\_MIDC','Simulink reduced','Location','best');

nexttile;
plot(tSim(kSim),vPack,'LineWidth',1.6); hold on;
plot(tSim(kSim),vIR,'--','LineWidth',1.4);
grid on; ylabel('Pack voltage (V)'); xlabel('Time (s)');
legend('Simulink terminal voltage','R_{pack}=0.0664 \Omega estimate','Location','best');

exportgraphics(fig,fullfile(figDir,'midc_reference_comparison.png'),'Resolution',180);

T = table(tRef(kRef),vRef,iRef,socRef, ...
    tSim(kSim),vSim,iSim,socSim,vPack,vIR, ...
    'VariableNames',{'Excel_t_s','Excel_Speed_mps','Excel_PackCurrent_A','Excel_SOC', ...
    'Sim_t_s','Sim_Speed_mps','Sim_PackCurrent_A','Sim_SOC','Sim_PackVoltage_V','IR_Estimate_V'});
writetable(T,fullfile(here,'midc_reference_comparison.csv'));

fprintf('Comparison saved. Excel max current %.1f A; Simulink max current %.1f A; Sim Vmin %.1f V\n', ...
    max(abs(iRef)),max(abs(iSim)),min(vPack));
