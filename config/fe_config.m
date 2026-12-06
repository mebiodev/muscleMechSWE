function cfg = fe_config()
% Paths and solver settings for the FE simulations. Set your own values in
% config/local_paths.m (field L.fe), not here.

simDir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'simulation');

cfg.BaseDir       = fullfile(simDir, 'work');                 % working folder for the runs
cfg.FieldIIDir    = '';                                       % folder containing Field II (field_init.m)
cfg.FieldParams   = fullfile(simDir, 'fieldii', 'field_params.json');
cfg.LoadAlgorithm = 'GaussianFunction';                       % 'FieldII' or 'GaussianFunction'

% LS-DYNA solver (the paper used Ansys 2024 R1 on Windows; see local_paths_template.m)
cfg.LSDynaEnvBat  = '';
cfg.LSDynaExe     = '';
cfg.NCPU          = 16;
cfg.Memory        = '2000m';

% --- local overrides ----------------------------------------------------
if exist('local_paths', 'file') == 2
    L = local_paths();
    if isfield(L, 'fe')
        f = fieldnames(L.fe);
        for k = 1:numel(f)
            cfg.(f{k}) = L.fe.(f{k});
        end
    end
end

% folders under BaseDir (set after the overrides)
if ~isfield(cfg, 'SourceKfiles'),  cfg.SourceKfiles  = fullfile(cfg.BaseDir, 'LSDynaFiles'); end         % one subfolder per depth, e.g. 15mm
if ~isfield(cfg, 'SimulationDir'), cfg.SimulationDir = fullfile(cfg.BaseDir, 'SimulationDirectory'); end
if ~isfield(cfg, 'ResultsDir'),    cfg.ResultsDir    = fullfile(cfg.BaseDir, 'results'); end
end
