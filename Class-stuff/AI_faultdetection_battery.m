%% BatteryFaultAI_RealData.m
% AI-driven EV battery fault diagnosis on the cell data in this repository.
%
% REAL DATA SOURCES
%   1. 23EEE361_Unit2_Team_Workbook.xlsx, sheet 8_Pulse_Data
%      Measured 58 Ah CALB NMC HPPC pulse (Zenodo 10.5281/zenodo.22301764),
%      25 C, about 80% SoC, 58 A discharge step then rest.
%   2. battery_model/results/EV_Battery_Pack_Simulation_Results.csv
%      Cell current, voltage and temperature from our 109S2P LG E66a pack
%      model on the Unit 2 MIDC cycle (1 s samples).
%
% DATA IMPROVEMENTS IN THIS VERSION
%   - Measurement noise is estimated from the HPPC rest segment and applied
%     to the model-derived MIDC voltage channel.
%   - Ohmic and recovery features are taken from the measured current steps.
%   - Windows are drawn inside 200 s blocks and split by block, so windows
%     from different blocks never share raw samples.
%   - Group, source, injection onset and severity are saved per episode.
%
% FAULT LABELS
%   The repository contains NO measured fault episodes. Fault labels are
%   created by physics-based perturbations of the real traces above. Labels
%   describe the injected perturbation, not a measured event in a vehicle.
%
% DATA STATUS: REAL_BASELINE_PHYSICS_INJECTED_FAULTS
%   This is a bridge dataset, not experimental validation. Accuracy on it
%   does not establish real-world EV battery diagnostic performance.
%
% Six classes:
%   Normal, CellImbalance, IncreasedResistance, ThermalAnomaly,
%   VoltageSensorBias, ShortCircuitLike

clear;
clc;
close all;

rng(42,'twister');

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

%% 1. Configuration

cfg.nEpisodesPerClass = 100;
cfg.windowSamples = 180;
cfg.groupSamples = 200;                 % windows stay inside a 200 s block
cfg.dt = 1.0;
cfg.ambientC = 25;                      % 8_Pulse_Data row 3: 25 C chamber
cfg.R0_measured_Ohm = 0.00121747;       % 8_Fit B15, fitted HPPC ohmic R
cfg.R0_datasheet_Ohm = 0.00137;         % 5_Cell B20, E66a DCIR at 50% SoC
cfg.ocvSlope_V_per_soc = 0.42;          % OCV proxy in battery_model/Batterymodel.m
cfg.tempCoeff_V_per_C = -0.00035;       % temperature term in the pack model
cfg.testFraction = 0.30;
cfg.makeFigures = true;
cfg.figDir = fullfile(scriptDir,'figures');
cfg.hppcFile = fullfile(scriptDir,'..','23EEE361_Unit2_Team_Workbook.xlsx');
cfg.midcFile = fullfile(scriptDir,'..','battery_model','results', ...
    'EV_Battery_Pack_Simulation_Results.csv');

classNames = { ...
    'Normal', ...
    'CellImbalance', ...
    'IncreasedResistance', ...
    'ThermalAnomaly', ...
    'VoltageSensorBias', ...
    'ShortCircuitLike'};

nClasses = numel(classNames);

fprintf('\nAI-driven EV battery fault diagnosis - REAL DATA BASELINE\n');
fprintf('Real sources: Unit 2 HPPC pulse + MIDC pack-model cell response\n');
fprintf('Fault labels: physics injected on real traces (NOT measured faults)\n');
fprintf('Experimental validation: NOT PERFORMED\n');
fprintf('Episodes per class: %d\n',cfg.nEpisodesPerClass);
fprintf('Total episodes: %d\n',cfg.nEpisodesPerClass*nClasses);

%% 2. Load the real traces

[sources,noiseStd] = loadRealSources(cfg);
cfg.measuredNoiseStd_V = noiseStd;

for s = 1:numel(sources)
    fprintf('Source %d: %s, %d samples, %.1f-%.1f s, I %.2f to %.2f A, V %.4f to %.4f V\n', ...
        s,sources{s}.name,numel(sources{s}.t),sources{s}.t(1),sources{s}.t(end), ...
        min(sources{s}.I),max(sources{s}.I), ...
        min(sources{s}.V),max(sources{s}.V));
end
fprintf('Measured HPPC rest noise (high-pass): %.3f mV rms\n', ...
    1000*cfg.measuredNoiseStd_V);

%% 3. Build episodes from real windows with injected fault physics

[X,Y,episodeID,rawEpisodes,provenance] = ...
    makeRealDataDataset(cfg,classNames,sources);

featureNames = featureNamesLocal();
assert(size(X,1)==numel(Y),'Feature and label counts differ.');
assert(size(X,2)==numel(featureNames),'Feature-name count mismatch.');
X(~isfinite(X)) = 0;
Y = categorical(Y,classNames,classNames);

fprintf('Real window sources used: ');
fprintf('%s ',string(unique(string(provenance.Source))));
fprintf('\n');

%% 4. Group-aware train/test split

% Windows in one 200 s block can overlap, but no window crosses a block.
% Whole blocks go to one side of the split, preventing overlap leakage.
groups = string(provenance.Group);
uniqueGroups = unique(groups);
uniqueGroups = uniqueGroups(randperm(numel(uniqueGroups)));
nTestGroups = max(1,round(cfg.testFraction*numel(uniqueGroups)));
testGroups = uniqueGroups(1:nTestGroups);

testMask = ismember(groups,testGroups);
trainMask = ~testMask;

XTrain = X(trainMask,:);
YTrain = Y(trainMask);
XTest = X(testMask,:);
YTest = Y(testMask);

mu = mean(XTrain,1);
sigma = std(XTrain,0,1);
sigma(~isfinite(sigma) | sigma<1e-10) = 1;
XTrainZ = (XTrain-mu)./sigma;
XTestZ = (XTest-mu)./sigma;

fprintf('Train groups: %d, test groups: %d\n', ...
    numel(uniqueGroups)-nTestGroups,nTestGroups);
fprintf('Training episodes: %d\n',sum(trainMask));
fprintf('Testing episodes: %d\n',sum(testMask));
fprintf('Class order:\n');
disp(classNames(:));

%% 5. Train classifiers

modelNames = {};
predictions = {};
modelObjects = {};

%% 5A. Nearest Centroid

centroids = zeros(nClasses,size(XTrainZ,2));
for c = 1:nClasses
    idx = YTrain==classNames{c};
    centroids(c,:) = mean(XTrainZ(idx,:),1);
end

D = zeros(size(XTestZ,1),nClasses);
for c = 1:nClasses
    D(:,c) = sum((XTestZ-centroids(c,:)).^2,2);
end
[~,p] = min(D,[],2);

modelNames{end+1} = 'Nearest Centroid';
predictions{end+1} = categorical(classNames(p),classNames,classNames);
modelObjects{end+1} = struct('type','centroid','mu',mu, ...
    'sigma',sigma,'centroids',centroids);

%% 5B. Bagged Trees

if exist('fitcensemble','file')==2
    try
        treeTemplate = templateTree('MaxNumSplits',20);
        mdl = fitcensemble(XTrainZ,YTrain,'Method','Bag', ...
            'NumLearningCycles',100,'Learners',treeTemplate);
        modelNames{end+1} = 'Bagged Trees';
        predictions{end+1} = predict(mdl,XTestZ);
        modelObjects{end+1} = mdl;
    catch ME
        warning('BatteryFaultAI:ModelUnavailable','Bagged Trees unavailable: %s',ME.message);
    end
end

%% 5C. RBF SVM ECOC

if exist('fitcecoc','file')==2 && exist('fitcsvm','file')==2
    try
        svmTemplate = templateSVM('KernelFunction','rbf', ...
            'KernelScale','auto','Standardize',false);
        mdl = fitcecoc(XTrainZ,YTrain,'Learners',svmTemplate, ...
            'Coding','onevsone');
        modelNames{end+1} = 'RBF SVM ECOC';
        predictions{end+1} = predict(mdl,XTestZ);
        modelObjects{end+1} = mdl;
    catch ME
        warning('BatteryFaultAI:ModelUnavailable','RBF SVM unavailable: %s',ME.message);
    end
end

%% 5D. K-nearest neighbours

if exist('fitcknn','file')==2
    try
        mdl = fitcknn(XTrainZ,YTrain,'NumNeighbors',7, ...
            'Distance','euclidean','Standardize',false, ...
            'DistanceWeight','squaredinverse');
        modelNames{end+1} = 'KNN (k=7)';
        predictions{end+1} = predict(mdl,XTestZ);
        modelObjects{end+1} = mdl;
    catch ME
        warning('BatteryFaultAI:ModelUnavailable','KNN unavailable: %s',ME.message);
    end
end

%% 5E. Neural network

if exist('fitcnet','file')==2
    try
        mdl = fitcnet(XTrainZ,YTrain,'LayerSizes',[32 16], ...
            'Activations','relu','Standardize',false, ...
            'IterationLimit',250);
        modelNames{end+1} = 'Neural Network (32-16)';
        predictions{end+1} = predict(mdl,XTestZ);
        modelObjects{end+1} = mdl;
    catch ME
        warning('BatteryFaultAI:ModelUnavailable','Neural network unavailable: %s',ME.message);
    end
end

%% 6. Performance metrics

nModels = numel(modelNames);
accuracy = zeros(nModels,1);
macroF1 = zeros(nModels,1);
weightedF1 = zeros(nModels,1);
confusions = cell(nModels,1);

for m = 1:nModels
    [accuracy(m),macroF1(m),weightedF1(m),C] = ...
        classificationMetrics(YTest,predictions{m},classNames);
    confusions{m} = C;
end

results = table(string(modelNames(:)),100*accuracy,100*macroF1, ...
    100*weightedF1,'VariableNames',{ ...
    'Classifier','Accuracy_percent','MacroF1_percent','WeightedF1_percent'});
results.DataStatus = repmat("REAL_BASELINE_PHYSICS_INJECTED_FAULTS_NOT_VALIDATED", ...
    height(results),1);
results.SplitProtocol = repmat("GROUP_CONTAINED_200S_NO_CROSS_OVERLAP",height(results),1);

fprintf('\nHELD-OUT TEST RESULTS - REAL BASELINE, PHYSICS-INJECTED FAULTS\n');
disp(results);

[~,bestIdx] = max(accuracy);
fprintf('Best classifier: %s\n',modelNames{bestIdx});
fprintf('Held-out accuracy: %.2f%%\n',100*accuracy(bestIdx));
fprintf(['Fault labels are injected, not measured. These metrics do not ' ...
    'establish real-world EV battery diagnostic performance.\n']);

%% 7. Figures (saved only, never displayed)

if cfg.makeFigures
    if ~exist(cfg.figDir,'dir')
        mkdir(cfg.figDir);
    end

    % 01 - classifier comparison
    fig = figure('Name','Real-baseline classifier comparison','Color','w', ...
        'Visible','off','Position',[40 40 900 520]);
    metricMatrix = [100*accuracy,100*macroF1,100*weightedF1];
    bar(metricMatrix,'grouped');
    grid on;
    ylim([0 100]);
    ylabel('Score (%)');
    title('Classifier comparison: real traces + injected fault physics');
    set(gca,'XTick',1:nModels,'XTickLabel',modelNames, ...
        'XTickLabelRotation',22);
    legend({'Accuracy','Macro-F1','Weighted F1'},'Location','best');
    saveFigure(fig,'01_classifier_comparison',cfg);

    % 02 - confusion matrix, counts (explicit class order)
    [fig,Cbest] = confusionFigure(confusions{bestIdx},classNames,false, ...
        modelNames{bestIdx},accuracy(bestIdx));
    saveFigure(fig,'02_confusion_counts',cfg);

    % 03 - confusion matrix, row-normalised percentages
    fig = confusionFigure(Cbest,classNames,true,modelNames{bestIdx}, ...
        accuracy(bestIdx));
    saveFigure(fig,'03_confusion_percent',cfg);

    % 04 - held-out feature distributions
    fig = figure('Name','Real-baseline feature distributions','Color','w', ...
        'Visible','off','Position',[50 50 1050 760]);
    featToPlot = [1 4 5 13];
    for k = 1:numel(featToPlot)
        subplot(2,2,k);
        hold on;
        f = featToPlot(k);
        for c = 1:nClasses
            ii = testMask & (Y==classNames{c});
            vals = X(ii,f);
            jitter = (rand(size(vals))-0.5)*0.18;
            scatter(c+jitter,vals,18,'o','DisplayName',classNames{c});
        end
        xlim([0.5 nClasses+0.5]);
        grid on;
        set(gca,'XTick',1:nClasses,'XTickLabel',classNames, ...
            'XTickLabelRotation',35);
        ylabel(featureNames{f},'Interpreter','none');
    end
    sgtitle('Held-out features: real traces + injected fault physics');
    saveFigure(fig,'04_feature_distributions',cfg);

    % 05 - representative signatures: measured + physical voltage, current,
    % temperature. The old measured/temperature view is retained.
    fig = figure('Name','Representative real-trace fault signatures','Color','w', ...
        'Visible','off','Position',[60 60 1250 1450]);
    tiledlayout(nClasses,3,'TileSpacing','compact','Padding','compact');
    for c = 1:nClasses
        idx = find(strcmp({rawEpisodes.className},classNames{c}),1,'first');
        ep = rawEpisodes(idx);

        nexttile;
        plot(ep.t,ep.cellVoltage,'b','LineWidth',1);
        hold on;
        plot(ep.t,ep.trueCellVoltage,'r:','LineWidth',1);
        grid on;
        ylabel('Cell voltage (V)');
        title([classNames{c} ' - voltage'],'Interpreter','none');
        if c==nClasses, xlabel('Time (s)'); end

        nexttile;
        plot(ep.t,ep.current,'LineWidth',1);
        grid on;
        ylabel('Cell current (A)');
        title([classNames{c} ' - current'],'Interpreter','none');
        if c==nClasses, xlabel('Time (s)'); end

        nexttile;
        plot(ep.t,ep.cellTemp,'Color',[0.2 0.5 0.2],'LineWidth',1);
        grid on;
        ylabel('Temperature (degC)');
        title([classNames{c} ' - temperature'],'Interpreter','none');
        if c==nClasses, xlabel('Time (s)'); end
    end
    sgtitle('Real cell traces; fault physics injected where labelled');
    saveFigure(fig,'05_fault_signatures',cfg);

    % 06 - voltage residuals (old plot)
    fig = figure('Name','Voltage residuals on real traces','Color','w', ...
        'Visible','off','Position',[70 70 1000 1250]);
    tiledlayout(nClasses,1,'TileSpacing','compact','Padding','compact');
    for c = 1:nClasses
        idx = find(strcmp({rawEpisodes.className},classNames{c}),1,'first');
        ep = rawEpisodes(idx);
        baseline = movmedian(ep.cellVoltage,31);
        nexttile;
        plot(ep.t,ep.cellVoltage-baseline,'LineWidth',0.6);
        hold on;
        yline(0,'k--');
        grid on;
        ylabel('Residual (V)');
        title([classNames{c} ' - residual'],'Interpreter','none');
        if c==nClasses, xlabel('Time (s)'); end
    end
    sgtitle('Voltage residuals relative to a robust real-trace baseline');
    saveFigure(fig,'06_voltage_residuals',cfg);

    % 07 - measured HPPC pulse with fit points
    fig = figure('Name','Measured HPPC pulse','Color','w', ...
        'Visible','off','Position',[80 80 1000 620]);
    subplot(2,1,1);
    plot(sources{1}.t,sources{1}.I,'LineWidth',1);
    grid on;
    xline(119.56,'--r','pulse on');
    xline(149.551,'--r','pulse off');
    ylabel('Current (A)');
    title('Unit 2 sheet 8_Pulse_Data: measured CALB 58 Ah HPPC pulse');
    subplot(2,1,2);
    plot(sources{1}.t,sources{1}.V,'LineWidth',1);
    grid on;
    xline(119.56,'--r','pulse on');
    xline(149.551,'--r','pulse off');
    ylabel('Voltage (V)');
    xlabel('Time (s)');
    title(['R_0 = ' sprintf('%.3f',1000*cfg.R0_measured_Ohm) ...
        ' mohm from the fitted step; rest noise = ' ...
        sprintf('%.3f',1000*cfg.measuredNoiseStd_V) ' mV rms']);
    saveFigure(fig,'07_measured_hppc_pulse',cfg);

    % 08 - real MIDC pack-model trace
    fig = figure('Name','MIDC pack-model cell trace','Color','w', ...
        'Visible','off','Position',[90 90 1000 760]);
    subplot(3,1,1);
    plot(sources{2}.t,sources{2}.I,'LineWidth',0.8);
    grid on;
    ylabel('Cell current (A)');
    title('Battery-model MIDC response used as the second real baseline');
    subplot(3,1,2);
    plot(sources{2}.t,sources{2}.V,'LineWidth',0.8);
    grid on;
    ylabel('Cell voltage (V)');
    subplot(3,1,3);
    plot(sources{2}.t,sources{2}.T,'LineWidth',0.8);
    grid on;
    ylabel('Temperature (degC)');
    xlabel('Time (s)');
    sgtitle('MIDC trace from battery_model/results (noise added from HPPC rest)');
    saveFigure(fig,'08_midc_real_trace',cfg);

    % 09 - per-class precision, recall and F1 for the best model
    precision = zeros(nClasses,1);
    recall = zeros(nClasses,1);
    f1 = zeros(nClasses,1);
    for c = 1:nClasses
        tp = Cbest(c,c);
        fp = sum(Cbest(:,c))-tp;
        fn = sum(Cbest(c,:))-tp;
        precision(c) = tp/max(tp+fp,eps);
        recall(c) = tp/max(tp+fn,eps);
        f1(c) = 2*precision(c)*recall(c)/max(precision(c)+recall(c),eps);
    end
    fig = figure('Name','Per-class metrics','Color','w', ...
        'Visible','off','Position',[100 100 1000 520]);
    bar(100*[precision,recall,f1],'grouped');
    grid on;
    ylim([0 100]);
    ylabel('Score (%)');
    set(gca,'XTick',1:nClasses,'XTickLabel',classNames,'XTickLabelRotation',25);
    legend({'Precision','Recall','F1'},'Location','best');
    title(sprintf('Per-class scores: %s (held-out)',modelNames{bestIdx}), ...
        'Interpreter','none');
    saveFigure(fig,'09_per_class_metrics',cfg);

    % 10 - class-mean standardized feature map
    classMeans = zeros(nClasses,numel(featureNames));
    for c = 1:nClasses
        ii = YTest==classNames{c};
        classMeans(c,:) = mean(XTestZ(ii,:),1);
    end
    fig = figure('Name','Feature map by class','Color','w', ...
        'Visible','off','Position',[110 110 1200 560]);
    imagesc(classMeans);
    colorbar;
    colormap turbo;
    set(gca,'XTick',1:numel(featureNames),'XTickLabel',featureNames, ...
        'XTickLabelRotation',55,'YTick',1:nClasses,'YTickLabel',classNames, ...
        'TickLabelInterpreter','none','FontSize',9);
    xlabel('Feature (training-standardised)');
    title('Held-out class means: which features separate the injected faults');
    saveFigure(fig,'10_feature_map',cfg);

    fprintf('Saved %d figures to %s\n',10,cfg.figDir);
end

%% 8. Save results

matPath = fullfile(scriptDir,'BatteryFaultAI_RealData_Results.mat');
csvPath = fullfile(scriptDir,'BatteryFaultAI_RealData_Metrics.csv');
provPath = fullfile(scriptDir,'BatteryFaultAI_RealData_Provenance.csv');

save(matPath,'cfg','classNames','featureNames','X','Y','episodeID', ...
    'trainMask','testMask','results','modelNames','predictions', ...
    'confusions','modelObjects','rawEpisodes','provenance','sources');
writetable(results,csvPath);
writetable(provenance,provPath);

fprintf('\nSaved output files:\n%s\n%s\n%s\n',matPath,csvPath,provPath);
fprintf(['Reminder: baseline traces are real; fault labels are injected ' ...
    'physics, not measured fault events.\n']);

%% LOCAL FUNCTION 1: load the repository traces

function [sources,noiseStd] = loadRealSources(cfg)
    raw = readmatrix(cfg.hppcFile,'Sheet','8_Pulse_Data','NumHeaderLines',4);
    ok = isfinite(raw(:,1)) & isfinite(raw(:,2)) & isfinite(raw(:,3));
    raw = raw(ok,1:3);

    % Rest segments carry no load. Their high-frequency voltage variation is
    % a measured noise estimate, not a Gaussian assumption.
    rest = raw(abs(raw(:,2))<0.1 & raw(:,1)<110,3);
    noiseStd = std(diff(rest))/sqrt(2);

    hppc = struct( ...
        'name','HPPC_CALB58Ah_measured', ...
        't',raw(:,1), ...
        'I',raw(:,2), ...
        'V',raw(:,3), ...
        'T',cfg.ambientC*ones(size(raw(:,1))));

    tbl = readtable(cfg.midcFile);
    % The MIDC response is model-derived: add the noise measured in the HPPC
    % rest segment so both sources have a measurement channel.
    midcNoise = noiseStd*randn(numel(tbl.Time_s),1);
    midc = struct( ...
        'name','MIDC_E66a_pack_model_cell', ...
        't',tbl.Time_s, ...
        'I',tbl.CellCurrent_A, ...
        'V',tbl.CellVoltage_V+midcNoise, ...
        'T',tbl.CellTemperature_C);

    sources = {hppc,midc};
end

%% LOCAL FUNCTION 2: windows from real traces plus fault physics

function [X,Y,episodeID,raw,prov] = makeRealDataDataset(cfg,classNames,sources)
    nC = numel(classNames);
    nE = cfg.nEpisodesPerClass;
    nTotal = nC*nE;
    nWin = cfg.windowSamples;

    X = zeros(nTotal,numel(featureNamesLocal()));
    Y = cell(nTotal,1);
    episodeID = (1:nTotal)';
    raw = repmat(struct( ...
        'className','','t',[],'cellVoltage',[],'trueCellVoltage',[], ...
        'current',[],'cellTemp',[],'source','', ...
        'sourceStart_s',0,'faultParams',struct()),nTotal,1);

    src = cell(nTotal,1);
    start_s = zeros(nTotal,1);
    onset_s = zeros(nTotal,1);
    severity = nan(nTotal,1);
    groupOfRow = zeros(nTotal,1);

    % Blocks with a load transition are the only useful sources: a flat
    % rest block cannot show resistance or transient behaviour. Every window
    % is drawn inside one block, so windows from different blocks never
    % share raw samples.
    activeBlocks = cell(numel(sources),1);
    for s = 1:numel(sources)
        srcInfo = sources{s};
        nBlocks = floor(numel(srcInfo.t)/cfg.groupSamples);
        if numel(srcInfo.t)-nBlocks*cfg.groupSamples >= nWin
            nBlocks = nBlocks+1;
        end
        blocks = [];
        for b = 1:nBlocks
            lo = (b-1)*cfg.groupSamples+1;
            hi = min(numel(srcInfo.t),b*cfg.groupSamples);
            if hi-lo+1 < nWin, continue; end
            if max(srcInfo.I(lo:hi))-min(srcInfo.I(lo:hi)) > 3
                blocks(end+1) = b; %#ok<AGROW>
            end
        end
        activeBlocks{s} = blocks;
    end

    row = 0;
    for c = 1:nC
        for e = 1:nE
            row = row + 1;
            srcIdx = mod(e-1,numel(sources))+1;
            source = sources{srcIdx};
            blocks = activeBlocks{srcIdx};
            groupIdx = blocks(mod(e-1,numel(blocks))+1);
            blockStart = (groupIdx-1)*cfg.groupSamples+1;
            blockEnd = min(numel(source.t),groupIdx*cfg.groupSamples);
            maxStartLocal = blockEnd-blockStart-nWin+2;

            % Prefer a window containing a load transition.
            start = blockStart + randi(maxStartLocal) - 1;
            for tries = 1:20
                idx = start:start+nWin-1;
                if max(source.I(idx))-min(source.I(idx)) > 3
                    break;
                end
                start = blockStart + randi(maxStartLocal) - 1;
            end

            base = struct( ...
                't',source.t(idx)-source.t(idx(1)), ...
                'I',source.I(idx), ...
                'V',source.V(idx), ...
                'T',source.T(idx), ...
                'source',source.name, ...
                'start_s',source.t(idx(1)));

            ep = injectFaultOnRealTrace(base,classNames{c},cfg);
            X(row,:) = extractRealFeatures(ep,cfg);
            Y{row} = classNames{c};
            raw(row) = ep;
            src{row} = source.name;
            start_s(row) = base.start_s;
            onset_s(row) = ep.faultParams.onset_s;
            severity(row) = ep.faultParams.severity;
            groupOfRow(row) = groupIdx;
        end
    end

    prov = table(string(src),start_s,onset_s,severity,groupOfRow, ...
        'VariableNames',{'Source','WindowStart_s','InjectionOnset_s', ...
        'Severity','GroupIndex'});
    prov.Group = string(src) + "_g" + string(groupOfRow);
    prov.FaultClass = categorical(string(Y),classNames,classNames);
end

function names = featureNamesLocal()
    names = {'VoltageSag_V','PersistentOffset_V','ResidualRMS_V', ...
        'ApparentResistance_mOhm','StepSag_V','RecoveryRatio', ...
        'RestNoiseStd_V','VoltageSlope_mV_s','VoltageRange_V', ...
        'CurrentRMS_A','CurrentPeakFactor','TemperatureMax_C', ...
        'TemperatureRise_C','HeatProxy_W','CurrentStepCount'};
end

%% LOCAL FUNCTION 3: physics-based fault injection on a real window

function ep = injectFaultOnRealTrace(base,faultName,cfg)
    t = base.t(:);
    Vphys = base.V(:);
    Vmeas = base.V(:);
    I = base.I(:);
    T = base.T(:);
    n = numel(t);

    onset = randi([max(2,round(0.15*n)),round(0.55*n)]);
    rampLen = randi([10,35]);
    ramp = max(0,min(1,(t-t(onset))/rampLen));
    p = struct('onset_s',t(onset),'severity',NaN);

    switch faultName
        case 'Normal'
            % Unmodified real window.

        case 'CellImbalance'
            % Effective capacity/SoC loss mapped through the repo OCV slope.
            p.severity = 0.02 + 0.06*rand;
            drop = cfg.ocvSlope_V_per_soc*p.severity*ramp;
            Vphys = Vphys - drop;
            Vmeas = Vmeas - drop;

        case 'IncreasedResistance'
            % Extra series resistance defined against the E66a datasheet DCIR.
            p.severity = cfg.R0_datasheet_Ohm*(0.5+2.0*rand);
            extraV = I*p.severity.*ramp;
            Vphys = Vphys - extraV;
            Vmeas = Vmeas - extraV;

        case 'ThermalAnomaly'
            % First-order local heating; temperature is a measured channel
            % on MIDC and a constant 25 C on the HPPC source.
            p.severity = 2 + 6*rand;
            tau = 20 + 30*rand;
            extraT = zeros(n,1);
            for j = 2:n
                extraT(j) = extraT(j-1) + (t(j)-t(j-1))/tau * ...
                    (p.severity-extraT(j-1));
            end
            T = T + extraT;
            dV = cfg.tempCoeff_V_per_C*extraT;
            Vphys = Vphys + dV;
            Vmeas = Vmeas + dV;

        case 'VoltageSensorBias'
            % Measurement-channel bias only; cell physics is unchanged.
            p.severity = (0.03+0.09*rand)*(2*(rand>0.5)-1);
            Vmeas = Vmeas + p.severity*(t>=t(onset));

        case 'ShortCircuitLike'
            % Bounded current and voltage transient; not a physical short.
            p.severity = 8 + 15*rand;
            width = randi([2 6]);
            pulseIdx = onset:min(n,onset+width-1);
            I(pulseIdx) = I(pulseIdx) + p.severity;
            sag = p.severity*cfg.R0_measured_Ohm*(2+3*rand);
            Vphys(pulseIdx) = Vphys(pulseIdx) - sag;
            Vmeas(pulseIdx) = Vmeas(pulseIdx) - sag;
            tailEnd = min(n,pulseIdx(end)+30);
            tail = pulseIdx(1):tailEnd;
            heat = exp(-(tail-pulseIdx(1))/12)';
            T(tail) = T(tail) + (1+2*rand)*heat;
    end

    ep = struct( ...
        'className',faultName, ...
        't',t, ...
        'cellVoltage',Vmeas, ...
        'trueCellVoltage',Vphys, ...
        'current',I, ...
        'cellTemp',T, ...
        'source',base.source, ...
        'sourceStart_s',base.start_s, ...
        'faultParams',p);
end

%% LOCAL FUNCTION 4: features from measured channels only

function f = extractRealFeatures(ep,cfg)
    V = ep.cellVoltage(:);
    I = ep.current(:);
    T = ep.cellTemp(:);
    t = ep.t(:);
    n = numel(V);

    w = min(31,max(7,2*floor(n/12)+1));
    if mod(w,2)==0, w = w+1; end
    baseline = movmedian(V,w);
    res = V-baseline;

    dV = diff(V);
    dI = diff(I);
    valid = abs(dI)>1;
    if sum(valid)>=3
        r = 1000*median(abs(dV(valid)./dI(valid)));
        stepSag = max(abs(dV(valid)));
    else
        r = 1000*cfg.R0_measured_Ohm;
        stepSag = 0;
    end
    r = min(max(r,0),200);

    % Ohmic drop versus relaxation after a current step (HPPC-style proxy).
    onIdx = find(dI>1,1,'first');
    offIdx = find(dI<-1,1,'first');
    if ~isempty(onIdx) && ~isempty(offIdx)
        drop = abs(V(onIdx+1)-V(onIdx));
        rise = V(offIdx+1)-V(offIdx);
        recovery = rise/max(drop,eps);
    else
        recovery = 0;
    end

    quiet = abs(dI)<0.05;
    if sum(quiet)>3
        noise = std(dV(quiet))/sqrt(2);
    else
        noise = 0;
    end

    polyCoef = polyfit(t,V,1);
    currentRMS = sqrt(mean(I.^2));

    f = [ ...
        max(abs(res)); ...
        median(res); ...
        sqrt(mean(res.^2)); ...
        r; ...
        stepSag; ...
        recovery; ...
        noise; ...
        1000*polyCoef(1); ...
        max(V)-min(V); ...
        currentRMS; ...
        max(abs(I))/(currentRMS+eps); ...
        max(T); ...
        max(T)-min(T); ...
        cfg.R0_measured_Ohm*mean(I.^2); ...
        sum(valid)];
    f(~isfinite(f)) = 0;
end

%% LOCAL FUNCTION 5: classification metrics

function [acc,macroF1,weightedF1,C] = ...
        classificationMetrics(yTrue,yPred,classNames)
    yTrue = cellstr(string(yTrue));
    yPred = cellstr(string(yPred));
    nC = numel(classNames);

    % Rows are true classes, columns predicted classes; explicit class order.
    C = zeros(nC,nC);
    for i = 1:numel(yTrue)
        a = find(strcmp(classNames,yTrue{i}),1);
        b = find(strcmp(classNames,yPred{i}),1);
        if ~isempty(a) && ~isempty(b)
            C(a,b) = C(a,b)+1;
        end
    end

    acc = sum(diag(C))/max(sum(C(:)),1);
    precision = zeros(nC,1);
    recall = zeros(nC,1);
    f1 = zeros(nC,1);
    support = sum(C,2);

    for c = 1:nC
        tp = C(c,c);
        fp = sum(C(:,c))-tp;
        fn = sum(C(c,:))-tp;
        precision(c) = tp/max(tp+fp,eps);
        recall(c) = tp/max(tp+fn,eps);
        f1(c) = 2*precision(c)*recall(c)/max(precision(c)+recall(c),eps);
    end

    macroF1 = mean(f1);
    weightedF1 = sum(f1.*support)/max(sum(support),1);
end

%% LOCAL FUNCTION 6: confusion matrix figure

function [fig,Cplot] = confusionFigure(C,classNames,asPercent,modelName,acc)
    Cplot = C;
    if asPercent
        rowSum = sum(C,2);
        Cplot = 100*C./max(rowSum,1);
    end

    fig = figure('Name','Held-out confusion matrix','Color','w', ...
        'Visible','off','Position',[120 120 900 760]);
    imagesc(Cplot);
    axis square;
    colorbar;
    colormap parula;
    set(gca,'XTick',1:numel(classNames),'XTickLabel',classNames, ...
        'XTickLabelRotation',35,'YTick',1:numel(classNames), ...
        'YTickLabel',classNames,'TickLabelInterpreter','none');
    xlabel('Predicted class');
    ylabel('Injected fault class');
    if asPercent
        title(sprintf('%s: row-normalised confusion (%%)',modelName), ...
            'Interpreter','none');
        textFormat = '%.0f';
    else
        title(sprintf('%s: held-out accuracy %.1f%% (real baseline)', ...
            modelName,100*acc),'Interpreter','none');
        textFormat = '%d';
    end
    set(gca,'FontSize',9);
    maxCount = max(Cplot(:));
    if maxCount==0, maxCount = 1; end
    for rr = 1:numel(classNames)
        for cc = 1:numel(classNames)
            if Cplot(rr,cc)>0
                if Cplot(rr,cc)>=0.55*maxCount
                    txtColor = 'k';
                else
                    txtColor = 'w';
                end
                text(cc,rr,sprintf(textFormat,Cplot(rr,cc)), ...
                    'HorizontalAlignment','center', ...
                    'VerticalAlignment','middle','Color',txtColor, ...
                    'FontWeight','bold','FontSize',10);
            end
        end
    end
end

%% LOCAL FUNCTION 7: save an invisible figure as PNG and FIG

function saveFigure(fig,name,cfg)
    base = fullfile(cfg.figDir,name);
    exportgraphics(fig,[base '.png'],'Resolution',180);
    saveas(fig,[base '.fig']);
    close(fig);
end
