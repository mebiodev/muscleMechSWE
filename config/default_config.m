function cfg = default_config()
% Default settings for the experimental pipeline (processing/run_processing.m).
% These are the values used in the paper. Change them in your own script
% (cfg.field = value) and then call deriveConfig(cfg).
% Machine-specific paths go in config/local_paths.m (git-ignored); copy
% config/local_paths_template.m to start.

cfg = struct();

% --- paths ---------------------------------------------------------------
repoDir       = fileparts(fileparts(mfilename('fullpath')));
cfg.trialList = '';                                  % CSV list of trials (set in config/local_paths.m)
cfg.dataDir   = '';                                  % folder with the trial .mat files (set in config/local_paths.m)
cfg.outputDir = fullfile(repoDir, 'output');                              % tables and figures (git-ignored)

% --- acquisition ---------------------------------------------------------
cfg.prf            = 1e4;                 % tracking frame rate (pulse repetition frequency), Hz
cfg.rfFs           = 4*5.2083e6;          % RF sampling rate, Hz
cfg.c0             = 1540;                % sound speed, m/s
cfg.f0MHz          = 5.2083;              % centre frequency, MHz

% --- transducer / pixel grid (wavelengths unless stated) -----------------
% Used only when a trial file does not carry its own x_mm / z_mm grid.
% Must match acquisition/SetUpGE9LD_SWE.m: startDepth = P.startDepth,
% pdeltaX/pdeltaZ = PData(2).PDelta, focus = FocalPointDepth.
cfg.transSpacing   = 0.7779;              % element pitch (GE 9L-D)
cfg.transElements  = 192;
cfg.startDepth     = 20;
cfg.pdeltaX        = 0.5;
cfg.pdeltaZ        = 0.5;
cfg.focus          = 55;                  % push focal depth (55 wavelengths ~ 16.3 mm)

% --- push geometry (point excitation) ------------------------------------
cfg.pushRep        = 4;                   % push repetitions per trial
cfg.nTilt          = 15;                  % tilted ROIs after the point push
cfg.tiltAngles     = -35:5:35;            % ray angles of the ROIs, deg
cfg.activationOnly = '0';                 % keep only this activation level ('' = keep all)
cfg.probeAnglesKeep = {'0','90'};         % keep only these probe angles ({} = keep all)
cfg.stretchRange   = [90 180];            % keep only conditions in this range ([] = all)

% --- ROI -----------------------------------------------------------------
cfg.nRows          = 17;                  % ROI rows, averaged over depth (17 x 0.148 mm ~ 2.5 mm)
cfg.nCols          = 201;                 % ROI columns, lateral, odd (201 x 0.148 mm ~ 30 mm)
cfg.offsetRow      = 0.5;                 % row spacing, wavelengths
cfg.offsetCol      = 0.5;                 % column spacing, wavelengths

% --- velocity estimation -------------------------------------------------
cfg.algorithm      = 'Loupas';            % 'Loupas' | 'Kasai'
cfg.loupasM        = 2;                   % axial range-gate length
cfg.loupasN        = 5;                   % ensemble length
cfg.loupasFdem     = 0.25;                % normalised demodulation frequency
cfg.medianKernel   = [5 5];               % [] to skip
cfg.lowpassHz      = 1000;
cfg.lowpassOrder   = 10;
cfg.velocitySign   = -1;                  % axial-velocity sign convention (toward probe = +)
cfg.cacheVpixel    = false;               % write <trial>_vpixel.mat sidecars
cfg.keepIQ         = false;               % clear IQ data after the velocity step (saves RAM)

% --- time of flight ------------------------------------------------------
cfg.RelThresh       = 0.10;   % reject positions whose peak < this fraction of the global peak
cfg.Robust          = true;   % bisquare robust line fit (needs Statistics TB); false -> polyfit
cfg.rejectEdgePeaks = true;   % drop peaks on the first/last time sample
cfg.minPtsPerSide   = 20;     % res.ok requires at least this many points per side
cfg.r2Warn          = 0.90;   % res.ok requires each side's R^2 >= this

% --- trial selection -----------------------------------------------------
cfg.skipTrials        = [];   % trial numbers skipped at load

% --- material model ------------------------------------------------------
cfg.rho            = 1000;                % density, kg/m^3
cfg.zetaBounds     = [1 20];              % search range for zeta
cfg.fitProcedure   = 'sequential';        % 'sequential' (Sec. III.C: GT, Phi from SH, then zeta from SV) |
                                          % 'joint' (GT from SH90, then Phi and zeta together)
cfg.phiBounds      = [0 20];              % search range for Phi (joint fit only)
cfg.fitMode        = 'pooled';            % 'pooled' (paper): one fit per condition, jackknife SE -> material_properties.csv
                                          % 'perrep': one fit per repetition, mean and SD -> material_properties_per_rep.csv

% --- local overrides (config/local_paths.m, git-ignored) -----------------
if exist('local_paths', 'file') == 2
    L = local_paths();
    f = fieldnames(L);
    for k = 1:numel(f)
        if ~strcmp(f{k}, 'fe')            % FE settings are read by fe_config.m
            cfg.(f{k}) = L.(f{k});
        end
    end
end

cfg = deriveConfig(cfg);
end
