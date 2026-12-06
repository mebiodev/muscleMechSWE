%% Shear Wave Elastography - Post Processing
% Experimental pipeline of the paper (Sec. III.B-D): IQ or particle velocity
% -> velocity-time maps -> SH/SV group speeds -> GT, Phi, zeta (pooled fit
% with leave-one-repetition-out jackknife SE) -> figures.
% Run setup.m once per MATLAB session first.

%% 1. Configuration
% All settings live in config/default_config.m; machine-specific paths go in
% config/local_paths.m (copy config/local_paths_template.m; it is git-ignored).
% Override any setting here, then call deriveConfig.

cfg = default_config();

% cfg.trialList = 'my_trials.csv';     % CSV list of trials (see README)
% cfg.dataDir   = 'path/to/trials';    % folder with the trial .mat files
% cfg.outputDir = 'path/to/results';   % where tables and figures are written

cfg = deriveConfig(cfg);
if ~isfolder(cfg.outputDir), mkdir(cfg.outputDir); end

%% 2. Load trials

Data = loadTrials(cfg);

% summarise Trials
for i = 1:numel(Data)
    fprintf('Data(%d):  %-10s  IQ %-22s  probe angle %-4s  activation %-4s  stretch %-4s\n', ...
        i, Data(i).name, mat2str(size(Data(i).iq)), ...
        Data(i).probeAngle, Data(i).activation, Data(i).stretch);
end
fprintf('\n%d trial(s)\n', numel(Data));

%% 3. Pixel velocity

for i = 1:numel(Data)
    Data(i) = computeVpixel(Data(i), cfg);
end

%% 4. Movie display (optional)

% Set |mp4Name| to also write a video.

% showMovie(Data(1), cfg, 3, '');     % (trial, cfg, pushFrame, mp4Name)

%% 5. ROI nodes and normalised maps

% Repetitions 2 to end are averaged and repetition 1 discarded.

for i = 1:numel(Data)
    Data(i) = buildMaps(Data(i), cfg);
end

%% 6. Automatic time of flight (probe angles 0 and 90)
% Arrival times and group speeds for every trial and ROI angle: SH and SV
% from the probe-0 trials, SH across the fibers from the probe-90 trials.
WV = containers.Map();
autoSweep(Data, cfg, WV);
saveStore(WV, cfg.outputDir);           % group_speeds.csv: speed per trial, angle and side

%% 7. Manual review (optional)
% Review and edit the automatic picks in the GUI, for either probe angle.
% Probe-90 trials show only the tilt-0 map (the SH speed across the fibers).
editProbe     = '';                       % '0' or '90'; '' skips this step
editCondition = '';                       % e.g. '180'; '' = all conditions
if ~isempty(editProbe)
    DataSub = Data(strcmp({Data.probeAngle}, editProbe));
    if ~isempty(editCondition)
        DataSub = DataSub(strcmp({DataSub.stretch}, editCondition));
    end
    manualPicker(DataSub, cfg, WV);
    saveStore(WV, cfg.outputDir);       % update group_speeds.csv with the edits
end

%% 8. Optional: fix GT per condition
% Leave preGTmap empty to measure GT from the probe-90 SH speeds.
% To hold GT fixed instead (e.g. at values from an earlier analysis of the
% same session), give one value in Pa per condition label:
%   preGTmap = containers.Map({'90','105','120'}, [1100 1200 1300]);
% Note: with GT fixed, its jackknife SE is zero.
preGTmap = [];


%% 9. Repetitions

% A *repetition* is one acquisition of a condition  -  one |Trialxx.mat|. For a
% given (activation, stretch) condition the r-th repetition needs both trials of
% that condition:
%
% * probe angle *0*  -  fibres in the imaging plane. Tilt 0 gives the along-fibre
% speed (SH and SV degenerate there); tilts +/-5 to +/-35 give the SV branch at ray
% angles 5 to 35 degrees.
% * probe angle *90*  -  across fibres. Tilt 0 gives the SH speed at 90 degrees.
%
% Both propagation directions of a repetition stay together as two samples of the
% same acquisition; set |splitDirections| true to treat them as separate
% repetitions instead.
%
splitDirections = false;
requireOK       = false;

Reps = buildRepetitions(Data, WV, cfg, splitDirections, requireOK);

% summariseReps
for i = 1:numel(Reps)
    nsvL = 0; nsvR = 0;
    for k = 1:numel(Reps(i).svL), nsvL = nsvL + numel(Reps(i).svL{k}); end
    for k = 1:numel(Reps(i).svR), nsvR = nsvR + numel(Reps(i).svR{k}); end
    fprintf('act %-4s stretch %-4s rep %d (%s) %s  nSH0(L/R)=%d/%d nSH90=%d nSV(L/R)=%d/%d\n', ...
        Reps(i).activation, Reps(i).stretch, Reps(i).rep, Reps(i).direction, ...
        Reps(i).trial0, ...
        numel(Reps(i).sh0L), numel(Reps(i).sh0R), numel(Reps(i).sh90), nsvL, nsvR);
end

%% 10. Three-parameter estimation

params = {'GT','phi','zeta','GL','ET','EL','nuTT'};

switch cfg.fitMode
% ---------------------------------------------------------------- per-rep
case 'perrep'
    perRepFits = fitRepetitions(Reps, cfg, true, preGTmap);
    disp(perRepFits)

    [g, act, str] = findgroups(perRepFits.activation, perRepFits.stretch);
    Cond = table(act, str, 'VariableNames', {'activation','stretch'});
    for p = 1:numel(params)
        v = perRepFits.(params{p});
        Cond.([params{p} '_mean']) = splitapply(@(x) mean(x(~isnan(x))), v, g);
        Cond.([params{p} '_std'])  = splitapply(@(x) std(x(~isnan(x))),  v, g);
        Cond.([params{p} '_n'])    = splitapply(@(x) sum(~isnan(x)),     v, g);
    end
    % writetable(perRepFits, fullfile(cfg.outputDir,'material_properties_each_rep.csv'));

% ----------------------------------------------------------------- pooled
case 'pooled'
    assert(~isempty(Reps), 'No reps built - check WV and probe-0/90 presence.');

    pooledFits = fitConditionsPooled(Reps, cfg, preGTmap);   % GT, GT_se, ..., nRep

    Cond = pooledFits(:, {'activation','stretch'});
    for p = 1:numel(params)
        Cond.([params{p} '_mean']) = pooledFits.(params{p});            % pooled point estimate
        Cond.([params{p} '_std'])  = pooledFits.([params{p} '_se']);   % jackknife SE
        Cond.([params{p} '_n'])    = pooledFits.nRep;
    end

otherwise
    error('cfg.fitMode must be ''perrep'' or ''pooled''');
end

% ---- sort by stretch, pretty-print, save (both modes) -------------------
[~, ord] = sort(str2double(Cond.stretch)); Cond = Cond(ord,:);

Pretty = Cond(:, {'activation','stretch'});
for p = 1:numel(params)
    Pretty.(params{p}) = compose('%.4g +/- %.3g', ...
        Cond.([params{p} '_mean']), Cond.([params{p} '_std']));
end
Pretty.n = Cond.([params{1} '_n']);
disp(Pretty)

if strcmp(cfg.fitMode,'pooled')
    writetable(Cond, fullfile(cfg.outputDir,'material_properties.csv'));
else
    writetable(Cond, fullfile(cfg.outputDir,'material_properties_per_rep.csv'));
end
