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
% FAULT LABELS
%   The repository contains NO measured fault episodes. Fault labels are
%   created by physics-based perturbations of the real traces above: extra
%   resistance, capacity/OCV loss, thermal rise, sensor bias and a bounded
%   current/voltage transient. Labels describe the injected perturbation,
%   not a diagnosed event in a real vehicle.
%
% DATA STATUS: REAL_BASELINE_PHYSICS_INJECTED_FAULTS
%   This is a bridge dataset, not experimental validation. Accuracy on it
%   does not establish real-world EV battery diagnostic performance.
%   Windows are drawn with replacement from two short traces, so overlapping
%   windows can occur on both sides of the split. Reported accuracy may
%   therefore be optimistic.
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
cfg.dt = 1.0;
cfg.ambientC = 25;                      % 8_Pulse_Data row 3: 25 C chamber
cfg.R0_measured_Ohm = 0.00121747;       % 8_Fit B15, fitted HPPC ohmic R
cfg.R0_datasheet_Ohm = 0.00137;         % 5_Cell B20, E66a DCIR at 50% SoC
cfg.ocvSlope_V_per_soc = 0.42;          % OCV proxy in battery_model/Batterymodel.m
cfg.tempCoeff_V_per_C = -0.00035;       % temperature term in the pack model
cfg.trainFraction = 0.70;
cfg.makeFigures = true;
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

sources = loadRealSources(cfg);

for s = 1:numel(sources)
    fprintf('Source %d: %s, %d samples, %.1f-%.1f s, I %.2f to %.2f A, V %.4f to %.4f V\n', ...
        s,sources{s}.name,numel(sources{s}.t),sources{s}.t(1),sources{s}.t(end), ...
        min(sources{s}.I),max(sources{s}.I), ...
        min(sources{s}.V),max(sources{s}.V));
end

%% 3. Build episodes from real windows with injected fault physics

[X,Y,episodeID,rawEpisodes,provenance] = ...
    makeRealDataDataset(cfg,classNames,sources);

featureNames = { ...
    'VoltageSag_V', ...
    'PersistentOffset_V', ...
    'ResidualRMS_V', ...
    'ApparentResistance_mOhm', ...
    'VoltageSlope_mV_s', ...
    'VoltageRange_V', ...
    'CurrentRMS_A', ...
    'CurrentPeakFactor', ...
    'TemperatureMax_C', ...
    'TemperatureRise_C', ...
    'HeatProxy_W', ...
    'CurrentStepCount'};

assert(size(X,1)==numel(Y),'Feature and label counts differ.');
assert(size(X,2)==numel(featureNames),'Feature-name count mismatch.');
X(~isfinite(X)) = 0;
Y = categorical(Y,classNames,classNames);

fprintf('Real window sources used: ');
fprintf('%s ',string(unique(string(provenance.Source))));
fprintf('\n');

%% 4. Episode-level stratified train/test split

% A whole 180 s window belongs to one side of the split. Windows are drawn
% with replacement from the two real traces; overlapping windows can appear
% in both the training and test sets.
trainMask = false(size(Y));
testMask = false(size(Y));

for c = 1:nClasses
    idx = find(Y==classNames{c});
    idx = idx(randperm(numel(idx)));
    nTrain = round(cfg.trainFraction*numel(idx));
    nTrain = max(1,min(numel(idx)-1,nTrain));
    trainMask(idx(1:nTrain)) = true;
    testMask(idx(nTrain+1:end)) = true;
end

XTrain = X(trainMask,:);
YTrain = Y(trainMask);
XTest = X(testMask,:);
YTest = Y(testMask);

mu = mean(XTrain,1);
sigma = std(XTrain,0,1);
sigma(~isfinite(sigma) | sigma<1e-10) = 1;
XTrainZ = (XTrain-mu)./sigma;
XTestZ = (XTest-mu)./sigma;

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

fprintf('\nHELD-OUT TEST RESULTS - REAL BASELINE, PHYSICS-INJECTED FAULTS\n');
disp(results);

[~,bestIdx] = max(accuracy);
fprintf('Best classifier: %s\n',modelNames{bestIdx});
fprintf('Held-out accuracy: %.2f%%\n',100*accuracy(bestIdx));
fprintf(['Fault labels are injected, not measured. These metrics do not ' ...
    'establish real-world EV battery diagnostic performance.\n']);

%% 7. Figures

if cfg.makeFigures

    figure('Name','Real-baseline classifier comparison','Color','w');
    metricMatrix = [100*accuracy,100*macroF1,100*weightedF1];
    bar(metricMatrix,'grouped');
    grid on;
    ylim([0 100]);
    ylabel('Score (%)');
    title('Classifier comparison: real traces + injected fault physics');
    set(gca,'XTick',1:nModels,'XTickLabel',modelNames, ...
        'XTickLabelRotation',22);
    legend({'Accuracy','Macro-F1','Weighted F1'},'Location','best');

    % Explicit ordered confusion matrix; confusionchart can reorder labels.
    figure('Name','Held-out confusion matrix','Color','w');
    Cbest = confusions{bestIdx};
    imagesc(Cbest);
    axis square;
    colorbar;
    colormap parula;
    set(gca,'XTick',1:nClasses,'XTickLabel',classNames, ...
        'XTickLabelRotation',35,'YTick',1:nClasses, ...
        'YTickLabel',classNames,'TickLabelInterpreter','none');
    xlabel('Predicted class');
    ylabel('Injected fault class');
    title(sprintf('%s: held-out accuracy %.1f%% (real baseline)', ...
        modelNames{bestIdx},100*accuracy(bestIdx)),'Interpreter','none');
    set(gca,'FontSize',9);
    maxCount = max(Cbest(:));
    if maxCount==0, maxCount = 1; end
    for rr = 1:nClasses
        for cc = 1:nClasses
            if Cbest(rr,cc)>0
                if Cbest(rr,cc)>=0.55*maxCount
                    txtColor = 'k';
                else
                    txtColor = 'w';
                end
                text(cc,rr,sprintf('%d',Cbest(rr,cc)), ...
                    'HorizontalAlignment','center', ...
                    'VerticalAlignment','middle','Color',txtColor, ...
                    'FontWeight','bold','FontSize',10);
            end
        end
    end

    featToPlot = [1 4 9 12];
    figure('Name','Real-baseline feature distributions','Color','w');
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

    figure('Name','Representative real-trace fault signatures','Color','w');
    tiledlayout(nClasses,2,'TileSpacing','compact','Padding','compact');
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
    end
    sgtitle('Real cell traces; fault physics injected where labelled');

    figure('Name','Voltage residuals on real traces','Color','w');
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

function sources = loadRealSources(cfg)
    raw = readmatrix(cfg.hppcFile,'Sheet','8_Pulse_Data','NumHeaderLines',4);
    ok = isfinite(raw(:,1)) & isfinite(raw(:,2)) & isfinite(raw(:,3));
    raw = raw(ok,1:3);

    hppc = struct( ...
        'name','HPPC_CALB58Ah_measured', ...
        't',raw(:,1), ...
        'I',raw(:,2), ...
        'V',raw(:,3), ...
        'T',cfg.ambientC*ones(size(raw(:,1))));

    tbl = readtable(cfg.midcFile);
    midc = struct( ...
        'name','MIDC_E66a_pack_model_cell', ...
        't',tbl.Time_s, ...
        'I',tbl.CellCurrent_A, ...
        'V',tbl.CellVoltage_V, ...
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
    nRows = nTotal;
    raw = repmat(struct( ...
        'className','','t',[],'cellVoltage',[],'trueCellVoltage',[], ...
        'current',[],'cellTemp',[],'source','', ...
        'sourceStart_s',0,'faultParams',struct()),nRows,1);

    src = cell(nRows,1);
    start_s = zeros(nRows,1);
    onset_s = zeros(nRows,1);
    severity = nan(nRows,1);

    row = 0;
    for c = 1:nC
        for e = 1:nE
            row = row + 1;
            srcIdx = mod(e-1,numel(sources))+1;
            source = sources{srcIdx};
            maxStart = numel(source.t)-nWin+1;

            % Keep windows with a load transition: an all-rest pulse window
            % cannot show resistance or short-transient behaviour.
            start = randi(maxStart);
            for tries = 1:20
                idx = start:start+nWin-1;
                if max(source.I(idx))-min(source.I(idx)) > 3
                    break;
                end
                start = randi(maxStart);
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
        end
    end

    prov = table(string(src),start_s,onset_s,severity, ...
        'VariableNames',{'Source','WindowStart_s','InjectionOnset_s','Severity'});
    prov.FaultClass = categorical(string(Y),classNames,classNames);
end

function names = featureNamesLocal()
    names = {'VoltageSag_V','PersistentOffset_V','ResidualRMS_V', ...
        'ApparentResistance_mOhm','VoltageSlope_mV_s','VoltageRange_V', ...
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
            % Extra series resistance on the real measured current.
            p.severity = cfg.R0_measured_Ohm*(0.5+1.5*rand);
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
    else
        r = 1000*cfg.R0_measured_Ohm;
    end
    r = min(max(r,0),200);

    polyCoef = polyfit(t,V,1);
    currentRMS = sqrt(mean(I.^2));

    f = [ ...
        max(abs(res)); ...
        median(res); ...
        sqrt(mean(res.^2)); ...
        r; ...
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
