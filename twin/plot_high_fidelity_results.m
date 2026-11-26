%% plot_high_fidelity_results
% Runs the high-fidelity twin if needed, then writes legended PNGs.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
if ~exist('simOut','var')
    run(fullfile(here,'high_fidelity_init.m'));
    simOut = sim('SyrosEV_HighFidelity','StopTime','1180', ...
        'ReturnWorkspaceOutputs','on');
end
L = simOut.twin_log;
t = L.time;
Y = L.signals.values;
figDir = fullfile(here,'figures_high_fidelity');
if ~exist(figDir,'dir'), mkdir(figDir); end

c1 = [0.00 0.45 0.74];
c2 = [0.85 0.33 0.10];
c3 = [0.47 0.67 0.19];
c4 = [0.49 0.18 0.56];

f = figure('Visible','off','Color','w','Position',[60 60 1100 650]);
plot(t,Y(:,1),'Color',c1,'LineWidth',1.5); hold on;
plot(t,Y(:,2),'Color',c2,'LineWidth',1.2);
plot(t,Y(:,3),'Color',c3,'LineWidth',1.0);
grid on; xlabel('Time (s)'); ylabel('Speed / torque');
legend({'MIDC speed (m/s)','Vehicle speed (m/s)','Torque command (N m)'}, ...
    'Location','best');
title('High-fidelity twin: vehicle tracking');
exportgraphics(f,fullfile(figDir,'vehicle_tracking.png'),'Resolution',180);
close(f);

f = figure('Visible','off','Color','w','Position',[80 80 1100 650]);
subplot(3,1,1);
plot(t,Y(:,4),'Color',c1,'LineWidth',1.2); grid on;
ylabel('Pack voltage (V)');
legend('Pack voltage','Location','best');
subplot(3,1,2);
plot(t,Y(:,5),'Color',c2,'LineWidth',1.2); grid on;
ylabel('Pack current (A)');
legend('Discharge current','Location','best');
subplot(3,1,3);
plot(t,Y(:,6),'Color',c3,'LineWidth',1.2); hold on;
plot(t,Y(:,7),'Color',c4,'LineWidth',1.2); grid on;
ylabel('SOC / temperature');
legend({'SOC','Pack temperature (K)'},'Location','best');
xlabel('Time (s)');
sgtitle('High-fidelity twin: battery state');
exportgraphics(f,fullfile(figDir,'battery_state.png'),'Resolution',180);
close(f);

f = figure('Visible','off','Color','w','Position',[100 100 1100 600]);
plot(t,Y(:,9)/1000,'Color',c1,'LineWidth',1.2); hold on;
plot(t,Y(:,10),'Color',c2,'LineWidth',1.2);
grid on; xlabel('Time (s)');
ylabel('DC power / heat');
legend({'DC power (kW)','Pack heat (W)'},'Location','best');
title('High-fidelity twin: electrical power and loss');
exportgraphics(f,fullfile(figDir,'power_loss.png'),'Resolution',180);
close(f);

fprintf('Saved high-fidelity plots to %s\n',figDir);
