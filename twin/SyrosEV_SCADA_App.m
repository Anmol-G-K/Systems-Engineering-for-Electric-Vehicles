classdef SyrosEV_SCADA_App < handle
    % SyrosEV_SCADA_App Interactive live SCADA UIHTML dashboard for SyrosEV_HighFidelity.slx

    properties (Access = public)
        UIFigure matlab.ui.Figure
        GridLayout matlab.ui.container.GridLayout
        HTMLComponent matlab.ui.control.HTML
    end

    properties (Access = private)
        TwinDir char
        ModelName char = 'SyrosEV_HighFidelity'
        LastSimOut = []
        LastSummary = table()
        LastConfig struct = struct()
        PollTimer timer = timer.empty
        RunTic uint64 = 0
        LogBlockPath char = ''
        OrigStopTime char = ''
        OrigFixedStep char = ''
        OrigSimMode char = ''
        OrigInitFcn char = ''
    end

    methods (Access = public)
        function app = SyrosEV_SCADA_App()
            app.TwinDir = fileparts(mfilename('fullpath'));
            if isempty(app.TwinDir), app.TwinDir = pwd; end

            evalin('base', sprintf('run(''%s'');', fullfile(app.TwinDir, 'high_fidelity_init.m')));

            app.createComponents();
            if nargout == 0
                clear app;
            end
        end

        function delete(app)
            app.stopAndDeleteTimer();
            if bdIsLoaded(app.ModelName)
                st = get_param(app.ModelName, 'SimulationStatus');
                if ~strcmp(st, 'stopped')
                    try set_param(app.ModelName, 'SimulationCommand', 'stop'); catch, end
                end
            end
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end
    end

    methods (Access = private)
        function createComponents(app)
            app.UIFigure = uifigure('Name', 'Kia Syros EV — SCADA Digital Twin', ...
                'Position', [60 60 1400 840], 'Color', [0.043 0.067 0.102], ...
                'CloseRequestFcn', @(~,~) delete(app));
            app.GridLayout = uigridlayout(app.UIFigure, [1 1]);
            app.GridLayout.Padding = [0 0 0 0];

            app.HTMLComponent = uihtml(app.GridLayout);
            app.HTMLComponent.HTMLSource = fullfile(app.TwinDir, 'scada_ui', 'index.html');
            app.HTMLComponent.HTMLEventReceivedFcn = @(src, event) app.handleHTMLEvent(src, event);
        end

        function handleHTMLEvent(app, src, event)
            try
                switch event.HTMLEventName
                    case 'InitReady'
                        app.sendInitialPayload(src);
                    case 'RunSimulation'
                        app.startLiveSimulation(src, event.HTMLEventData);
                    case 'StopSimulation'
                        app.stopLiveSimulation(src);
                    case 'OpenModel'
                        app.openSimulinkBlock(event.HTMLEventData);
                    case 'ExportResults'
                        app.exportCurrentResults(src);
                end
            catch ME
                sendEventToHTMLSource(src, 'Error', ME.message);
            end
        end

        function sendInitialPayload(app, src)
            payload = struct();
            payload.params = app.getActiveParamsStruct(struct());

            cachedMat = fullfile(app.TwinDir, 'twin_reduced_results.mat');
            if isfile(cachedMat)
                S = load(cachedMat, 'out', 'runInfo');
                if isfield(S, 'out')
                    app.LastSimOut = S.out;
                    cfg = struct('stopTime_s', S.runInfo.stopTime_s, ...
                                 'fsw_Hz', S.runInfo.fsw_Hz, ...
                                 'ts_us', S.runInfo.Ts_s * 1e6, ...
                                 'driveSource', 'MIDC');
                    payload.cachedResult = app.buildResultPayload(S.out.twin_log, cfg, S.runInfo.wallTime_s);
                end
            end
            sendEventToHTMLSource(src, 'InitPayload', payload);
        end

        function startLiveSimulation(app, src, cfg)
            if bdIsLoaded(app.ModelName) && ~strcmp(get_param(app.ModelName, 'SimulationStatus'), 'stopped')
                error('Simulation is already running. Click Stop first.');
            end

            stopTime_s = max(0.1, min(1180, double(cfg.stopTime_s)));
            fsw_Hz = max(500, min(20000, double(cfg.fsw_Hz)));
            ts_s = max(2e-6, min(5e-4, double(cfg.ts_us) * 1e-6));
            simMode = 'normal';
            if isfield(cfg, 'simMode') && strcmpi(string(cfg.simMode), 'accelerator')
                simMode = 'accelerator';
            end
            driveSource = 'MIDC';
            if isfield(cfg, 'driveSource') && strcmpi(string(cfg.driveSource), 'Constant')
                driveSource = 'Constant';
            end
            constSpeed_mps = max(0, min(60, double(cfg.constSpeed_mps)));
            soc0 = max(0.10, min(1.00, double(cfg.soc0_pct) / 100));
            mass_kg = max(900, min(3000, double(cfg.mass_kg)));
            cd_val = max(0.15, min(0.70, double(cfg.Cd)));
            ambient_K = double(cfg.ambient_C) + 273.15;

            sendEventToHTMLSource(src, 'StatusUpdate', struct('state', 'running', 'label', 'INITIALIZING'));
            drawnow;

            modelPath = fullfile(app.TwinDir, [app.ModelName '.slx']);
            if ~bdIsLoaded(app.ModelName)
                load_system(modelPath);
            end

            % Update base workspace parameters
            twin = evalin('base', 'twin');
            twin.vehicle.m = mass_kg;
            twin.vehicle.Cd = cd_val;
            twin.vehicle.aeroConst = 0.5 * twin.vehicle.rho * twin.vehicle.Cd * twin.vehicle.A;
            twin.vehicle.rollConst_N = twin.vehicle.mu * twin.vehicle.m * twin.vehicle.g;
            twin.battery.SOC0 = soc0;
            twin.thermal.ambientK = ambient_K;
            twin.inverter.fsw_Hz = fsw_Hz;
            assignin('base', 'twin', twin);
            assignin('base', 'fsw', fsw_Hz);
            assignin('base', 'Ts', ts_s);

            pwmPath = Simulink.ID.getFullName([app.ModelName ':4330']);
            zohPath = Simulink.ID.getFullName([app.ModelName ':4043']);
            solverPath = Simulink.ID.getFullName([app.ModelName ':1045']);
            switchPath = [app.ModelName '/SpeedControl/MIDC_Test'];
            constPath = [app.ModelName '/SpeedControl/ZeroSpeed'];

            % Locate twin_log ToWorkspace block inside Telemetry
            twBlks = find_system([app.ModelName '/Telemetry'], 'SearchDepth', 1, 'BlockType', 'ToWorkspace');
            app.LogBlockPath = '';
            for k = 1:numel(twBlks)
                if strcmp(get_param(twBlks{k}, 'VariableName'), 'twin_log')
                    app.LogBlockPath = twBlks{k};
                    break;
                end
            end

            % Apply in-memory parameters (model is never saved to disk)
            app.OrigInitFcn = get_param(app.ModelName, 'InitFcn');
            app.OrigStopTime = get_param(app.ModelName, 'StopTime');
            app.OrigFixedStep = get_param(app.ModelName, 'FixedStep');
            app.OrigSimMode = get_param(app.ModelName, 'SimulationMode');

            set_param(app.ModelName, 'InitFcn', '', ...
                'StopTime', num2str(stopTime_s), ...
                'FixedStep', num2str(ts_s), ...
                'SimulationMode', simMode);
            set_param(pwmPath, 'fsw', num2str(fsw_Hz), 'Ts', num2str(ts_s));
            set_param(zohPath, 'SampleTime', num2str(ts_s));
            set_param(solverPath, 'LocalSolverSampleTime', num2str(ts_s));
            if strcmp(driveSource, 'MIDC')
                set_param(switchPath, 'sw', '1');
            else
                set_param(switchPath, 'sw', '0');
                set_param(constPath, 'Value', num2str(constSpeed_mps));
            end

            app.LastConfig = cfg;
            app.LastConfig.stopTime_s = stopTime_s;
            app.LastConfig.fsw_Hz = fsw_Hz;
            app.LastConfig.ts_us = ts_s * 1e6;
            app.LastConfig.driveSource = driveSource;
            app.RunTic = tic;

            set_param(app.ModelName, 'SimulationCommand', 'start');

            app.stopAndDeleteTimer();
            app.PollTimer = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.25, ...
                'TimerFcn', @(~,~) app.onPollTimer());
            start(app.PollTimer);
        end

        function onPollTimer(app)
            if ~isvalid(app) || ~isvalid(app.HTMLComponent)
                app.stopAndDeleteTimer();
                return;
            end
            try
                st = get_param(app.ModelName, 'SimulationStatus');
                tSim = get_param(app.ModelName, 'SimulationTime');
                wall_s = toc(app.RunTic);

                if strcmp(st, 'stopped')
                    app.stopAndDeleteTimer();
                    app.restoreModelParams();
                    if evalin('base', 'exist(''twin_log'',''var'')')
                        twinLog = evalin('base', 'twin_log');
                        app.LastSimOut = struct('twin_log', twinLog);
                        res = app.buildResultPayload(twinLog, app.LastConfig, wall_s);
                        app.LastSummary = struct2table(res.kpis);
                        sendEventToHTMLSource(app.HTMLComponent, 'SimResult', res);
                    else
                        sendEventToHTMLSource(app.HTMLComponent, 'StatusUpdate', struct('state', 'idle', 'label', 'STOPPED'));
                    end
                    return;
                end

                hasSample = false;
                sampleVec = app.readLiveSample();
                if numel(sampleVec) == 11
                    hasSample = true;
                end

                tick = struct('tSim', tSim, ...
                              'stopTime_s', app.LastConfig.stopTime_s, ...
                              'wallTime_s', wall_s, ...
                              'hasSample', hasSample, ...
                              'sample', sampleVec);
                sendEventToHTMLSource(app.HTMLComponent, 'LiveTick', tick);
            catch ME
                app.stopAndDeleteTimer();
                app.restoreModelParams();
                sendEventToHTMLSource(app.HTMLComponent, 'Error', ME.message);
            end
        end

        function vec = readLiveSample(app)
            m = app.ModelName;
            vec = zeros(1, 11);
            try
                rRef  = get_param([m '/SpeedControl/MIDC_Test'], 'RuntimeObject');
                rErr  = get_param([m '/SpeedControl/SpeedErr'], 'RuntimeObject');
                rTrq  = get_param([m '/SpeedControl/TorqueLimit'], 'RuntimeObject');
                rPdc  = get_param([m '/Telemetry/Pdc'], 'RuntimeObject');
                rSoc  = get_param([m '/Telemetry/SOC'], 'RuntimeObject');
                rTemp = get_param([m '/Telemetry/Tbatt'], 'RuntimeObject');
                rDist = get_param([m '/SpeedControl/DistanceKm'], 'RuntimeObject');
                rHeat = get_param([m '/Telemetry/HeatGain'], 'RuntimeObject');

                if isempty(rRef) || isempty(rErr) || isempty(rTrq) || isempty(rPdc) || ...
                   isempty(rSoc) || isempty(rTemp) || isempty(rDist) || isempty(rHeat)
                    vec = [];
                    return;
                end

                vVeh = double(rErr.InputPort(2).Data(1));
                twin = evalin('base', 'twin');
                omegaM = -vVeh * twin.vehicle.G / twin.vehicle.r;

                vec(1)  = double(rRef.OutputPort(1).Data(1));
                vec(2)  = vVeh;
                vec(3)  = double(rTrq.OutputPort(1).Data(1));
                vec(4)  = double(rPdc.InputPort(1).Data(1));
                vec(5)  = double(rPdc.InputPort(2).Data(1));
                vec(6)  = double(rSoc.OutputPort(1).Data(1));
                vec(7)  = double(rTemp.OutputPort(1).Data(1));
                vec(8)  = omegaM;
                vec(9)  = double(rPdc.OutputPort(1).Data(1));
                vec(10) = double(rDist.OutputPort(1).Data(1));
                vec(11) = double(rHeat.OutputPort(1).Data(1));
            catch
                vec = [];
            end
        end

        function stopLiveSimulation(app, src)
            if bdIsLoaded(app.ModelName) && ~strcmp(get_param(app.ModelName, 'SimulationStatus'), 'stopped')
                set_param(app.ModelName, 'SimulationCommand', 'stop');
            end
            sendEventToHTMLSource(src, 'StatusUpdate', struct('state', 'idle', 'label', 'STOPPING'));
        end

        function restoreModelParams(app)
            if bdIsLoaded(app.ModelName) && ~isempty(app.OrigStopTime)
                try
                    set_param(app.ModelName, 'InitFcn', app.OrigInitFcn, ...
                        'StopTime', app.OrigStopTime, ...
                        'FixedStep', app.OrigFixedStep, ...
                        'SimulationMode', app.OrigSimMode);
                catch
                end
            end
        end

        function stopAndDeleteTimer(app)
            if ~isempty(app.PollTimer) && isvalid(app.PollTimer)
                try stop(app.PollTimer); catch, end
                try delete(app.PollTimer); catch, end
            end
            app.PollTimer = timer.empty;
        end

        function res = buildResultPayload(app, L, cfg, wallTime_s)
            t = L.time(:);
            Y = L.signals.values;

            distance_km = Y(end, 10);
            energy_Wh = trapz(t, Y(:, 4) .* Y(:, 5)) / 3600;
            wh_per_km = energy_Wh / max(distance_km, eps);

            n = numel(t);
            step = max(1, ceil(n / 1000));
            idx = 1:step:n;
            if idx(end) ~= n, idx(end+1) = n; end

            res = struct();
            res.kpis = struct( ...
                'stopTime_s', t(end), ...
                'fsw_Hz', double(cfg.fsw_Hz), ...
                'ts_us', double(cfg.ts_us), ...
                'driveSource', char(string(cfg.driveSource)), ...
                'distance_km', distance_km, ...
                'energy_Wh', energy_Wh, ...
                'wh_per_km', wh_per_km, ...
                'final_soc', Y(end, 6), ...
                'max_speed_mps', max(Y(:, 2)), ...
                'max_torque_Nm', max(abs(Y(:, 3))), ...
                'max_motor_rpm', max(abs(Y(:, 8))) * 60 / (2 * pi), ...
                'max_pack_current_A', max(abs(Y(:, 5))), ...
                'min_pack_voltage_V', min(Y(:, 4)), ...
                'max_pack_voltage_V', max(Y(:, 4)), ...
                'max_pack_temp_K', max(Y(:, 7)), ...
                'wallTime_s', wallTime_s);

            heatCol = zeros(numel(idx), 1);
            if size(Y, 2) >= 11, heatCol = Y(idx, 11); end

            res.series = struct( ...
                't', t(idx), ...
                'vRef', Y(idx, 1), ...
                'vVeh', Y(idx, 2), ...
                'torque', Y(idx, 3), ...
                'vPack', Y(idx, 4), ...
                'iPack', Y(idx, 5), ...
                'soc', Y(idx, 6), ...
                'tempK', Y(idx, 7), ...
                'omegaM', Y(idx, 8), ...
                'pDcW', Y(idx, 9), ...
                'distKm', Y(idx, 10), ...
                'heatW', heatCol);

            res.params = app.getActiveParamsStruct(cfg);
        end

        function p = getActiveParamsStruct(~, cfg)
            twin = evalin('base', 'twin');
            p = struct();
            p.Vehicle_Mass_kg = twin.vehicle.m;
            p.Aero_Cd = twin.vehicle.Cd;
            p.Frontal_Area_m2 = twin.vehicle.A;
            p.Gear_Ratio = twin.vehicle.G;
            p.Wheel_Radius_m = twin.vehicle.r;
            p.Pack_Nom_V = round(twin.pack.Vnom, 2);
            p.Pack_Cap_Ah = twin.pack.Ah;
            p.Pack_R_Ohm = twin.pack.Rpack_Ohm;
            p.Init_SOC_pct = round(twin.battery.SOC0 * 100, 1);
            p.Motor_PolePairs = twin.motor.polePairs;
            p.Motor_Flux_Wb = twin.motor.flux_Wb;
            p.Motor_Ld_uH = round(twin.motor.Ld_H * 1e6, 1);
            p.Motor_Lq_uH = round(twin.motor.Lq_H * 1e6, 1);
            p.Inverter_fsw_Hz = twin.inverter.fsw_Hz;
            if isfield(cfg, 'ts_us'), p.Step_Ts_us = cfg.ts_us; end
        end

        function openSimulinkBlock(app, data)
            modelPath = fullfile(app.TwinDir, [app.ModelName '.slx']);
            open_system(modelPath);
            if isstruct(data) && isfield(data, 'block') && ~isempty(data.block)
                blk = char(string(data.block));
                if ismember(blk, {'BatteryPack','DCLink','Converter','PMSM','SpeedControl','FOC_Control','Telemetry'})
                    hilite_system([app.ModelName '/' blk], 'find');
                    if strcmp(get_param([app.ModelName '/' blk], 'BlockType'), 'SubSystem')
                        open_system([app.ModelName '/' blk]);
                    end
                end
            end
        end

        function exportCurrentResults(app, src)
            if isempty(app.LastSimOut)
                error('Run a simulation first before exporting.');
            end
            figDir = fullfile(app.TwinDir, 'figures_scada');
            if ~isfolder(figDir), mkdir(figDir); end

            summaryPath = fullfile(app.TwinDir, 'twin_scada_summary.csv');
            if ~isempty(app.LastSummary)
                writetable(app.LastSummary, summaryPath);
            end
            assignin('base', 'simOut', app.LastSimOut);
            assignin('base', 'figDir', figDir);
            evalin('base', sprintf('run(''%s'');', fullfile(app.TwinDir, 'plot_high_fidelity_results.m')));
            sendEventToHTMLSource(src, 'ExportDone', struct('summaryPath', summaryPath, 'figDir', figDir));
        end
    end
end
