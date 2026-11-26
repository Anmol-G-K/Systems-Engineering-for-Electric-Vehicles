%% extract_full_midc_plots
% Loads the exact 1,180 s result and regenerates the authoritative figures.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
S = load(fullfile(here,'twin_full_midc_results.mat'));
simOut = S.simOut;
run(fullfile(here,'plot_high_fidelity_results.m'));
