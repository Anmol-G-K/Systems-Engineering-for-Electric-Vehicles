%% plot_high_fidelity_results
% White-background, single-magnitude subplots for the switched twin.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
if ~exist('simOut','var')
    run(fullfile(here,'high_fidelity_init.m'));
    simOut = sim('SyrosEV_HighFidelity','StopTime','0.2', ...
        'ReturnWorkspaceOutputs','on');
end
L = simOut.twin_log;
t = L.time;
Y = L.signals.values;
if ~exist('figDir','var') || isempty(figDir)
    figDir = fullfile(here,'figures_high_fidelity');
end
if ~exist(figDir,'dir'), mkdir(figDir); end

colors = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.47 0.67 0.19; ...
          0.49 0.18 0.56; 0.30 0.75 0.93; 0.64 0.08 0.18];
labels = {'MIDC reference speed (m/s)','Vehicle speed (m/s)', ...
    'Motor torque command (N m)','Distance (km)'};
data = [Y(:,1),Y(:,2),Y(:,3),Y(:,10)];
fig = figure('Visible','off','Color','w','Position',[50 50 1100 900]);
for k=1:4
    subplot(4,1,k);
    plot(t,data(:,k),'Color',colors(k,:),'LineWidth',1.4);
    grid on; ylabel(labels{k}); legend(labels{k},'Location','best');
    title(labels{k});
end
xlabel('Time (s)');
sgtitle('Kia Syros EV — MIDC vehicle');
exportgraphics(fig,fullfile(figDir,'vehicle_tracking.png'),'Resolution',180);
close(fig);

blabels = {'Pack voltage (V)','Discharge current (A)', ...
    'State of charge','Pack temperature (K)'};
bdata = [Y(:,4),Y(:,5),Y(:,6),Y(:,7)];
fig = figure('Visible','off','Color','w','Position',[70 70 1100 900]);
for k=1:4
    subplot(4,1,k);
    plot(t,bdata(:,k),'Color',colors(k,:),'LineWidth',1.4);
    grid on; ylabel(blabels{k}); legend(blabels{k},'Location','best');
    title(blabels{k});
end
xlabel('Time (s)');
sgtitle('Kia Syros EV — Battery');
exportgraphics(fig,fullfile(figDir,'battery_state.png'),'Resolution',180);
close(fig);

dlabels = {'Motor speed (rad/s)','Motor torque command (N m)', ...
    'DC power (W)','Pack heat (W)'};
ddata = [Y(:,8),Y(:,3),Y(:,9),Y(:,10)*0];
% Replace the placeholder heat column with the actual heat input if present.
if size(Y,2) >= 11
    ddata(:,4) = Y(:,11);
end
fig = figure('Visible','off','Color','w','Position',[90 90 1100 900]);
for k=1:4
    subplot(4,1,k);
    plot(t,ddata(:,k),'Color',colors(k,:),'LineWidth',1.4);
    grid on; ylabel(dlabels{k}); legend(dlabels{k},'Location','best');
    title(dlabels{k});
end
xlabel('Time (s)');
sgtitle('Kia Syros EV — Motor and power');
exportgraphics(fig,fullfile(figDir,'motor_drive.png'),'Resolution',180);
close(fig);

fprintf('Saved white-background subplot figures to %s\n',figDir);
