function setup()
% Add the muscleMechSWE folders to the MATLAB path (run once per session).
% Field II is not included: add it yourself, or set L.fe.FieldIIDir in
% config/local_paths.m for the simulation scripts.

root = fileparts(mfilename('fullpath'));
dirs = {'config', 'processing', fullfile('processing','gui'), ...
        fullfile('processing','converters'), 'inversion', ...
        'simulation', fullfile('simulation','fieldii'), fullfile('simulation','lsdyna'), ...
        fullfile('simulation','lsdyna','generators'), fullfile('simulation','analysis'), ...
        'tests', 'examples'};
for k = 1:numel(dirs)
    addpath(fullfile(root, dirs{k}));
end

% toolbox check
need = {'Statistics and Machine Learning Toolbox', 'Signal Processing Toolbox', ...
        'Image Processing Toolbox'};
v = ver;
have = {v.Name};
missing = need(~ismember(need, have));
if ~isempty(missing)
    warning('muscleMechSWE: missing toolbox(es): %s', strjoin(missing, ', '));
end
if ~isfile(fullfile(root, 'config', 'local_paths.m'))
    fprintf(['muscleMechSWE: to use your own data, copy config/local_paths_template.m ' ...
             'to config/local_paths.m and edit it.\n']);
end
fprintf('muscleMechSWE: path set (%s)\n', root);
end
