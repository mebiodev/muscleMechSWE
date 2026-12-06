function L = local_paths()
% Machine-specific settings. Copy this file to config/local_paths.m and edit
% it there. local_paths.m is git-ignored, so your paths never get uploaded.
% Any field set here overrides the same field in default_config.m.

% --- experimental data ----------------------------------------------------
L.trialList = '/path/to/session/trials.csv';   % CSV list of trials (see README)
L.dataDir   = '/path/to/session';              % folder with the trial .mat files
L.outputDir = '/path/to/results/P1';           % tables and figures for this dataset
L.focus     = 55;                              % push focal depth of this session, wavelengths

% --- finite element simulations (read by config/fe_config.m) ---------------
L.fe.BaseDir      = '/path/to/fe_work';         % working folder for the FE runs
L.fe.FieldIIDir   = '/path/to/Field_II';        % folder containing field_init.m
% Solver used for the paper (Windows, Ansys 2024 R1):
% L.fe.LSDynaEnvBat = 'C:\Program Files\ANSYS Inc\v241\ansys\bin\winx64\lsprepost410\LS-Run\lsdynamsvar.bat';
% L.fe.LSDynaExe    = 'C:\Program Files\ANSYS Inc\v241\ansys\bin\winx64\lsdyna_sp.exe';
% L.fe.NCPU         = 16;
% L.fe.Memory       = '2000m';
end
