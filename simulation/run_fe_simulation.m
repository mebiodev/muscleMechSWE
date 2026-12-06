%% FE Modeling of Ultrasound-Induced Shear Wave Propagation (LS-DYNA)
% Paper: Sec. III.A and III.E (Figs. 3 and 7c). Run setup.m first.
% Requires LS-DYNA (and Field II for the Field II push). The source decks for
% each focal depth go in cfg.SourceKfiles/<depth>mm (see simulation/lsdyna).
% This script builds an anisotropic FE model of a shear-wave elastography (SWE) push-and-track simulation.
% Workflow
% Dynamic relaxation for pre-stress
% ARFI body-force calculation over a full 3D ROI (Field II or Gaussian), applied purely along the axial (z) direction at every node
% Explicit wave-propagation analysis (in the plane of symmetry)
% Inputs:
% material properties, uniaxial stress, steering angle, fiber angle
% Outputs:
% nodal motion (*nodout) for downstream shear-wave-speed extraction

%% Configuration and Output-Directory Check
%% Load configuration
cfg = fe_config();          % paths and solver settings (edit config/local_paths.m)
if ~isempty(cfg.FieldIIDir), addpath(cfg.FieldIIDir); end
if ~isfolder(cfg.ResultsDir), mkdir(cfg.ResultsDir); end
if ~isfolder(cfg.SimulationDir), mkdir(cfg.SimulationDir); end

%% Check output directory isn't already populated
d = dir(cfg.SimulationDir);
d = d(~ismember({d.name}, {'.','..'}));
if ~isempty(d)
    answer = questdlg('Results exist in output directory! Continue?', ...
                      'Warning...', 'Yes', 'No', 'No');
    if ~strcmp(answer, 'Yes')
        error('Execution aborted')
    end
end

%% Collect Material Properties and Loading Parameters
prompt = {"Young's Modulus in Fiber Direction (E\mid\mid) (Pa):", ...
    "Young's Modulus in Transverse Direction (E\perp) (Pa):", ...
    'Shear Modulus in Fiber Direction (\mu\mid\mid) (Pa):', ...
    "Shear Modulus in Transverse Direction (\mu\perp) (Pa):", ...
    "Poisson's Ratio (\nu\mid\mid\perp):", ...
    "Poisson's Ratio (\nu\perp\perp):", ...
    "Steering Angle (in YZ plane) (\circ):", ...
    "Uniaxial Stress (\sigma) (Pa):", ...
    "Fiber Angle (in XY plane) (degrees):", ...
    "Depth of Focal Point (mm):"};

dlgtitle = 'Material Properties and Stress';
fieldsize = repmat([1 55], 10, 1);

% definput={'1.6600e+05', '7.9048e+03','18000','2000','0.49','0.9762','0','0','0'}; %zeta=20, phi=8
% definput={'78000', '7800','18000','2000','0.49','0.95','0','0','0'}; %zeta=9, phi=8
definput={'70000', '7.7778e+03','18000','2000','0.49','0.9444','0','0','0', '15'}; %zeta=8, phi=8
% definput={'62000', '7750','18000','2000','0.49','0.9375','0','0','0'}; %zeta=7, phi=8
% definput={'22000', '7.3333e+03','18000','2000','0.49','0.8333','0','0','0'}; %zeta=2, phi=8

opts.Interpreter = 'tex';
answer = inputdlg(prompt, dlgtitle, fieldsize, definput, opts);

if isempty(answer)
    error('No Input ...');
else
    EL = str2double(answer{1});
    ET = str2double(answer{2});
    GL = str2double(answer{3});
    GT = str2double(answer{4});
    vLT = str2double(answer{5});
    vTL = vLT*ET/EL;
    vTT = str2double(answer{6});
    SteeringAngle = str2double(answer{7});
    sigma = str2double(answer{8});
    FiberAngle = str2double(answer{9});
    Focus = str2double(answer{10})*1e-3; % m
end

% Load calculation algorithm -- selectable from a dropdown-style list
% dialog rather than hardcoded, so it doesn't require editing code to
% switch between the Field II and analytic-Gaussian workflows.
loadOptions = {'FieldII', 'GaussianFunction'};
[selIdx, tf] = listdlg('PromptString', 'Select Load Calculation Algorithm:', ...
    'SelectionMode', 'single', ...
    'ListString', loadOptions, ...
    'InitialValue', 2, ...
    'Name', 'Load Algorithm', ...
    'ListSize', [220, 80]);

if ~tf
    error('No load algorithm selected ...');
end
LoadAlgorithm = loadOptions{selIdx};

%% Write Material Properties into the LS-DYNA Deck

%% Reset output directory and copy source K-files
delete(fullfile(cfg.SimulationDir, '*'));      % clear previous results
copyfile(fullfile(cfg.SourceKfiles, sprintf('%.0fmm', Focus*1000)), cfg.SimulationDir);

%% Read the LS-DYNA keyword file
FilePath = fullfile(cfg.SimulationDir, '3D-DR.k');
fid = fopen(FilePath, 'r');
Source = {};
while ~feof(fid)
    Source{end+1, 1} = fgets(fid, 1000);
end
fclose(fid);

%% Patch material / load-curve cards
for i = 1:size(Source, 1)
    if contains(Source{i,1}, '$#     mid        ro        ea        eb        ec      prba      prca      prcb')
        Source{i+1,1} = sprintf('2, 1000, %0.4e, %0.4e, %0.4e, %0.4e, %0.4e, %0.4e \n', ...
                                EL, ET, ET, vTL, vTL, vTT);
    end
    if contains(Source{i,1}, '$#     gab       gbc       gca      aopt         g      sigf')
        Source{i+1,1} = sprintf('%0.4e, %0.4e, %0.4e, 2.0, 0.0, 0.0 \n', GL, GT, GL);
    end
    if contains(Source{i,1}, '$#      xp        yp        zp        a1        a2        a3      macf      ihis')
        Source{i+1,1} = sprintf('0.0, 0.0, 0.0, %0.3e, %0.3e, 0.0, 1,0 \n', ...
                                -sind(FiberAngle), cosd(FiberAngle));
    end
    if contains(Source{i,1}, 'PressureCurveDR')
        Source{i+5,1} = sprintf('0.03, %0.2e \n', sigma);
        Source{i+6,1} = sprintf('10.0, %0.2e \n', sigma);
    end
    if contains(Source{i,1}, 'PressureCurveWaveProp')
        Source{i+4,1} = sprintf('0.0, %0.2e \n', sigma);
        Source{i+5,1} = sprintf('10.0, %0.2e \n', sigma);
    end
    if sigma == 0
        if contains(Source{i,1}, '*CONTROL_DYNAMIC_RELAXATION')
            Source{i+2,1} = sprintf('250, 0.001, 0.995, 1.0, 0.0, 0, 0.04, 0 \n');
        end
        if contains(Source{i,1}, 'PressureCurveDR')
            Source{i+2,1} = sprintf('2000000, 0, 1.0, 1.0, 0.0, 0.0, 0, 0 \n');
        end
    end
end

%% Write the modified file back
fid = fopen(FilePath, 'w');
fprintf(fid, '%s', Source{:,1});
fclose(fid);


%% Run LS-DYNA -- Dynamic Relaxation (Pre-Stress) Step
InputFile = fullfile(cfg.SimulationDir, '3D-DR.k');

% Windows command line, as used for the paper; adapt for Linux/macOS.
cmd = sprintf(['cd /d "%s" && ' ...
               '"%s" && ' ...
               '"%s" i="%s" ncpu=%d memory=%s'], ...
              cfg.SimulationDir, cfg.LSDynaEnvBat, cfg.LSDynaExe, ...
              InputFile, cfg.NCPU, cfg.Memory);

[status, ~] = system(cmd, '-echo');
if status ~= 0
    error('Dynamic Relaxation solution did not converge')
end


%% Define the 3D Region of Loading

% Focal point (single source of truth -- do NOT redefine this later)
if SteeringAngle ~= 0
    FP = [0, Focus*sind(SteeringAngle), -Focus*cosd(SteeringAngle)];
else
    FP = [0, 0, -Focus];
end

% --- Loading geometry: 3D box ROI, or the 1D push line ---------------------
geomOptions = {'3D', 'PushLine'};
[gIdx, gOK] = listdlg('PromptString', 'Select Loading Geometry:', ...
                      'SelectionMode', 'single', ...
                      'ListString', {'3D ROL', ...
                                     'Push line (1D beam axis)'}, ...
                      'InitialValue', 1, ...
                      'Name', 'Load Geometry', 'ListSize', [260, 80]);
if ~gOK, error('No loading geometry selected ...'); end
LoadGeometry = geomOptions{gIdx};

% Undeformed *NODE positions from the k-file
AllNodes = getElemNodes(fullfile(cfg.SimulationDir, '3D-DR'));
AllNodes = AllNodes(:, 1:4);            % [nodeID, x, y, z]

switch LoadGeometry

    case '3D'
        % x = elevation, y = lateral, z = axial
        ROL.dx = 0.006;   % elevation half-width (m)
        ROL.dy = 0.006;   % lateral   half-width (m)
        ROL.dz = 0.006;   % axial     half-width (m)

        ROLNodes = FindROLNodes3D(AllNodes, FP, ROL);
        fprintf('3D ROI: selected %d nodes.\n', size(ROLNodes,1));

    case 'PushLine'
        % Nodes on the beam axis (origin -> focus). Tol should be under half
        % the mesh spacing so only true on-axis nodes are caught.
        PushLineTol = 1e-5;           

        ROLNodes = FindPushLineNodes(AllNodes, FP, SteeringAngle, PushLineTol);
        fprintf('Push line: selected %d nodes along the beam axis.\n', size(ROLNodes,1));
end

%% Compute and Apply ARFI Body-Force Loads

% Force is applied purely along the axial (z) direction at every node, 
% decomposed into z/y components for a steered push. 

switch LoadAlgorithm
    case 'FieldII'
        FIELD_PARAMS = read_json(cfg.FieldParams);
        intensity = CalculateARFIFieldII3D(FIELD_PARAMS, FP, ROLNodes, cfg.SimulationDir);
        Isppa = 1; % calibration Isppa (W/cm^2)
        % Isppa = 1;
        makeLoads3D(intensity, ROLNodes, Isppa, FIELD_PARAMS, cfg.SimulationDir);

     case 'GaussianFunction'
        Alpha = 0.4;    % dB/cm/MHz
        C     = 1540;   % m/s
        Imax  = 1500;
        Sxy   = 0.002;  % Gaussian width perpendicular to the beam (m)
        Sz    = 0.002;  % Gaussian width along the beam (m)

        % Beam-aligned coordinates: decompose each node's offset from the focus
        % into along-beam and perpendicular components. Correct for a steered
        % push (where the beam axis is not the z-axis) and for both the 3D box
        % and push-line geometries.
        u = FP(:).' / norm(FP);                       % beam unit vector (origin -> focus)
        d = ROLNodes(:,2:4) - FP;                     % offset from the focus (N x 3)

        dAlong  = d * u.';                            % signed along-beam distance
        dAlong2 = dAlong.^2;
        dPerp2  = sum(d.^2, 2) - dAlong2;             % perpendicular distance^2

        F = (2*Alpha*Imax/C) .* exp(-dPerp2/Sxy^2) .* exp(-dAlong2/Sz^2).*0.00001;

        makeLoadsGaussian3D(F, ROLNodes, SteeringAngle, cfg.SimulationDir);

    otherwise
        error('Unknown LoadAlgorithm: %s', LoadAlgorithm);
end

%% Visualize the Applied Load Field

% (Field II push only: shows the computed intensity at the loaded nodes)
if strcmp(LoadAlgorithm, 'FieldII')

    % he 3D shape/symmetry of the computed intensity/force
    figure('Name', '3D intensity distribution');
    scatter3(ROLNodes(:,2)*1000, ROLNodes(:,3)*1000, ROLNodes(:,4)*1000, ...
        30, intensity, 'filled');
    xlabel('x - elevation (mm)'); ylabel('y - lateral (mm)'); zlabel('z - axial (mm)');
    colorbar; colormap(jet); title('Field II intensity at ROL nodes');
    axis equal; view(3);
    set(gca,'XDir','reverse');

    tol = 1e-4; % slice thickness (m)

    % Lateral-axial slice at x ~ 0 (on-axis)
    sliceYZ = abs(ROLNodes(:,2) - FP(1)+0.003) < tol;
    figure('Name', 'Lateral-axial slice');
    scatter(ROLNodes(sliceYZ,3)*1000, ROLNodes(sliceYZ,4)*1000, 40, intensity(sliceYZ), 'filled');
    xlabel('y - lateral (mm)'); ylabel('z - axial (mm)'); colorbar;
    title('Intensity: lateral-axial slice (x=0)'); axis equal;
    % exportgraphics(gcf, sprintf('lateralAxialIntensities%.0fmm.png', Focus*1000), 'Resolution', 300)

    % Elevation-lateral slice at the focal depth
    sliceXY = abs(ROLNodes(:,4) - FP(3)) < tol;
    figure('Name', 'Elevation-lateral slice at focus');
    scatter(ROLNodes(sliceXY,2)*1000, ROLNodes(sliceXY,3)*1000, 40, intensity(sliceXY), 'filled');
    xlabel('x - elevation (mm)'); ylabel('y - lateral (mm)'); colorbar;
    title('Intensity: elevation-lateral slice at focus'); axis equal;
end

%% Run LS-DYNA -- Explicit Wave-Propagation Step

%% Run LS-DYNA explicit solution (restart from DR dump)
InputFile = fullfile(cfg.SimulationDir, '3D-ARFI.k');

cmd = sprintf(['cd /d "%s" && ' ...
               '"%s" && ' ...
               '"%s" i="%s" ncpu=%d memory=%s r=d3dump01 long=s'], ...
              cfg.SimulationDir, cfg.LSDynaEnvBat, cfg.LSDynaExe, ...
              InputFile, cfg.NCPU, cfg.Memory);

[status, cmdout] = system(cmd, '-echo');
if status ~= 0
    error('Explicit solution did not converge')
end

%% Post-Processing: Configuration

% Extracts nodal data at the YZ plane from |nodout| and, for each
% propagation direction, builds a velocity-time map and extracts the shear
% wave velocity automatically (angular sweep below).

if ~exist('SteeringAngle', 'var')
    SteeringAngle = 0;
end

% Frame rate used both for the lowpass filter design and the time axis
FrameRate = 4e4; % Hz


%% Post-Processing (Angular sweep)

%  SWV vs propagation direction
%
%  Sweeps PropAngle from -35 to +35 deg in 5 deg steps, builds the
%  velocity-time map for each, extracts the shear wave velocity automatically
%  (feDetectToF + robust feFitSWV -- no clicking), and stores the result.

% --- Load nodout once (reused for every angle) -----------------------------
if ~exist('Nodeout', 'var')
    fid = fopen(fullfile(cfg.SimulationDir, 'nodout'), 'r');
    disp('Extracting Nodeout data ...')
    Nodeout = ReadNodeout(fid);
end

% --- Focal point (also set when the loads are defined; repeated here so
%     this section can be run on its own)
if SteeringAngle ~= 0
    FP = [0, Focus*sind(SteeringAngle), -Focus*cosd(SteeringAngle)];
else
    FP = [0, 0, -Focus];
end

% --- Sweep settings
PropAngles = -35 : 5 : 35; % deg

% ROI: same size as the experiments (cfg.nRows, cfg.nCols, cfg.offsetRow/Col):
% 201 x 17 points at 0.5 wavelength (0.148 mm), about 30 x 2.5 mm
P = struct( ...
    'NumRows',           17, ...
    'NumColumns',        201, ...
    'OffsetRow',         0.5*1540/5.2083e6, ...    % m
    'OffsetColumn',      0.5*1540/5.2083e6, ...    % m
    'FrameRate',         FrameRate, ...  % Hz
    'FilteringFlag',     true, ...
    'NormalizationFlag', false, ...
    'fcutoff',           1500, ...       % Hz
    'filterorder',       3);

RelThresh = 0.010;                        % peak-rejection threshold
Robust    = true;                        % bisquare robust fit

% --- Preallocate
nA = numel(PropAngles);
SWV = struct( ...
    'angle',  PropAngles(:), ...
    'vUp',    nan(nA,1), ...
    'vDown',  nan(nA,1), ...
    'vMean',  nan(nA,1), ...
    'R2Up',   nan(nA,1), ...
    'R2Down', nan(nA,1), ...
    'nUp',    nan(nA,1), ...
    'nDown',  nan(nA,1));

Maps = cell(nA, 1);                      % keep each map for later inspection

% --- Sweep -----------------------------------------------------------------


for k = 1:nA
    ang = PropAngles(k);

    [map_k, xRange_k, tRange_k] = buildVelocityMap(Nodeout, FP, ang, P);
    xRangemm_k = xRange_k * 1000;                                   % mm

    [vUp, vDown, sUp, sDown] = extractSWV(map_k, tRange_k, xRangemm_k, ...
                                          RelThresh, Robust);

    SWV.vUp(k)    = vUp;
    SWV.vDown(k)  = vDown;
    SWV.vMean(k)  = mean([abs(vUp), abs(vDown)], 'omitnan');
    % SWV.vMean(k)  = min(abs(vUp), abs(vDown));
    SWV.R2Up(k)   = sUp.R2;
    SWV.R2Down(k) = sDown.R2;
    SWV.nUp(k)    = sUp.n;
    SWV.nDown(k)  = sDown.n;

    Maps{k} = struct('angle', ang, 'map', map_k, ...
                     'xRangemm', xRangemm_k, 'tRange', tRange_k);
end
T = table(PropAngles(:), SWV.vUp(:), SWV.vDown(:), SWV.vMean(:), ...
          SWV.R2Up(:), SWV.R2Down(:), ...
          'VariableNames', {'Angle','SWV_Up','SWV_Down','Mean','R2_Up','R2_Down'});
disp(T)
% --- Save
% outMat = fullfile(cfg.SimulationDir, ...
%     sprintf('SWV_vs_angle_fib%.0f_steer%.0f_sig%.0f.mat', ...
%             FiberAngle, SteeringAngle, sigma));
% save(outMat, 'SWV', 'PropAngles', 'P', 'FiberAngle', 'SteeringAngle', 'sigma', 'FP');
% fprintf('\nSaved: %s\n', outMat);

% --- Plot
figure('Name', 'SWV vs propagation angle', 'NumberTitle', 'off');
hold on
plot(SWV.angle, abs(SWV.vUp),   '-o', 'LineWidth', 1.5, 'DisplayName', 'Up');
plot(SWV.angle, abs(SWV.vDown), '-s', 'LineWidth', 1.5, 'DisplayName', 'Down');
plot(SWV.angle,  SWV.vMean,     '-k', 'LineWidth', 2,   'DisplayName', 'Mean');
xlabel('Propagation angle (deg)', 'FontWeight', 'bold');
ylabel('Shear wave velocity (m/s)', 'FontWeight', 'bold');
title(sprintf('SWV vs propagation angle  (fibre = %.0f\\circ)', FiberAngle));
legend('Location', 'best'); grid on; set(gca, 'FontWeight', 'bold');

% Flag angles where the fit is poor -- those velocities are not trustworthy
bad = SWV.R2Up < 0.9 | SWV.R2Down < 0.9;
if any(bad)
    fprintf('\nWarning: poor fit (R2 < 0.9) at angles: %s\n', ...
            mat2str(SWV.angle(bad).'));
end

%% Compare with analytical solutions

GTtrue = GT;                     % ground-truth GT of this run
rho = 1000;                      % kg/m^3
Phi  = GL/GT - 1;                % shear anisotropy   (Phi  = GL/GT - 1)
zeta = EL/ET - 1;                % normal anisotropy  (zeta = EL/ET - 1)

fprintf('GT = %.0f Pa | Phi = %.2f | zeta = %.2f | sigma = %.0f Pa\n', ...
        GT, Phi, zeta, sigma);

% --- Simulated velocities --------------------------------------------------
% SWV.angle are RAY (group) angles. The analytical psi is measured from the
% FIBRE axis, so if FiberAngle ~= 0 the two conventions differ -- set the
% offset accordingly. This is the most common source of a spurious NRMSE.
AngleOffset = 0;                                     % deg  <-- CHECK THIS

psiMeas = SWV.angle(:) - AngleOffset;                % deg
vMeas   = SWV.vMean(:);                              % m/s (up/down averaged)

good = isfinite(vMeas) & SWV.R2Up(:) > 0.9 & SWV.R2Down(:) > 0.9;
if ~all(good)
    fprintf('Excluding %d angle(s) with poor ToF fits: %s\n', ...
            sum(~good), mat2str(SWV.angle(~good).'));
end

% --- Analytical SV group-velocity profile ---------------------------------
A = analyticalGroupVelocity(GT, Phi, zeta, rho, sigma, psiMeas);

vAna    = A.vSV_q;               % interpolated at the measured ray angles
psiFull = A.psiSV;               % full swept profile, for plotting
VFull   = A.VSV;

if A.multivalued
    warning(['SV wavefront is multi-valued (cusps / triplication) at these ' ...
             'anisotropy ratios. The fastest (first-arriving) branch is used, ' ...
             'which is what a time-of-flight peak tracker measures.']);
end

% --- NRMSE (Eq. 11: RMSE normalized by the RMS of the measured velocities) --
valid = good & isfinite(vAna);
resid = vMeas(valid) - vAna(valid);

RMSE  = sqrt(mean(resid.^2));
NRMSE = RMSE / sqrt(mean(vMeas(valid).^2));
kk = find(valid(:));
T = table(reshape(SWV.angle(kk),[],1), reshape(vMeas(kk),[],1), ...
          reshape(vAna(kk),[],1), reshape(vMeas(kk)-vAna(kk),[],1), ...
          'VariableNames', {'Angle','Simulated','Analytical','Error'});
disp(T)

fprintf('RMSE  = %.4f m/s\nNRMSE = %.4f   (n = %d angles)\n', RMSE, NRMSE, sum(valid));
% --- Plot 2: Polar wavefront ---------------------------
fig = figure('Name', 'SV wavefront (polar)', 'NumberTitle', 'off', 'Color', 'w');
pax = polaraxes; hold(pax, 'on');
pax.Color = 'w';

polarplot(pax, deg2rad(psiFull), VFull, 'b--', 'LineWidth', 2, ...
    'DisplayName', 'SV analytical wavefront (Groud truth)');
polarplot(pax, deg2rad(psiMeas(valid)), vMeas(valid), 'bo', ...
    'MarkerSize', 8, 'LineWidth', 2, 'DisplayName', 'FE SV points');

pax.ThetaZeroLocation = 'right';
pax.ThetaDir = 'clockwise';
pax.ThetaLim = [-60 60];
pax.FontWeight = 'bold';
pax.FontSize = 12;
title(pax, sprintf('Focal depth: %.0f mm (NRMSE = %.3f)', Focus*1000, NRMSE));
legend(pax, 'Location', 'southoutside');

% text(pax, deg2rad(235), 4, ...
%     sprintf('Focal depth:\n%.0f mm', ...
%             Focus*1000), ...
%     'FontWeight','bold', 'FontSize', 12, ...
%     'HorizontalAlignment','left', 'VerticalAlignment','top', 'FontName', 'times');

% --- Save ------------------------------------------------------------------
Comparison = struct('psi', psiMeas, 'vSim', vMeas, 'vAna', vAna, ...
                    'valid', valid, 'RMSE', RMSE, 'NRMSE', NRMSE, ...
                    'GT', GT, 'Phi', Phi, 'zeta', zeta, ...
                    'sigma', sigma, 'rho', rho, 'AngleOffset', AngleOffset);

outMat = fullfile(cfg.SimulationDir, ...
    sprintf('fe_results_fiber%g_focus%.0fmm_phi%g_zeta%g.mat', ...
            FiberAngle, Focus*1000, round(Phi, 2), round(zeta, 2)));
save(outMat, 'Comparison', 'SWV', 'A');
fprintf('\nSaved: %s\n', outMat);

%% Parameter recovery (inversion, Sec. III.C)
% The group speeds of the sweep go through the same inversion as the
% experiments (inversion/fitGTphi.m and inversion/fitZeta.m):
%   - SH along the fibers: the 0 deg speeds (both sides);
%   - SV: the +/-5 to +/-35 deg speeds (both sides), pooled per ray angle.
%     With the fibers along y, the speeds at +psi and -psi are equal by
%     symmetry, so the absolute ray angle is used;
%   - GT: from the SH speed across the fibers. Run this script once with
%     FiberAngle = 90 (the probe-90 view); this section then prints the
%     speeds to copy into sh90 below for the FiberAngle = 0 run. With sh90
%     empty, GT is held at GTfixed.
% Only angles with good time-of-flight fits (R^2 > 0.9 on both sides) are
% used. The recovered values are compared with the ground truth of the run.

sh90       = [];          % m/s, SH speeds across the fibers from the FiberAngle = 90 run
GTfixed    = GTtrue;      % Pa, used only when sh90 is empty
zetaBounds = [1 20];      % zeta search range (same as cfg.zetaBounds for the experiments)
fitProcedure = 'sequential';  % 'sequential' (Sec. III.C) | 'joint' (Phi and zeta together, GT fixed)
phiBounds  = [0 20];      % Phi search range (joint fit only)

okFit = isfinite(SWV.vUp(:)) & isfinite(SWV.vDown(:)) & ...
        SWV.R2Up(:) > 0.9 & SWV.R2Down(:) > 0.9;
bothSides = @(k) abs([SWV.vUp(k); SWV.vDown(k)]);
i0 = find(SWV.angle(:) == 0 & okFit);

if FiberAngle == 90
    % probe-90 view: report the SH speeds across the fibers
    fprintf('\nProbe-90 view: SH speeds across the fibers = %s m/s.\n', ...
            mat2str(bothSides(i0)', 4));
    fprintf('Copy them into sh90 for the FiberAngle = 0 run.\n');
else
    if FiberAngle ~= 0
        warning('Parameter recovery expects FiberAngle = 0 (probe-0 view); this run has %g deg.', FiberAngle);
    end

    sh0 = bothSides(i0);                         % SH along the fibers
    if isempty(sh0)
        warning('No good 0 deg fit: Phi cannot be recovered.');
    end
    rayDeg = 5:5:35;
    sv = cell(1, numel(rayDeg));
    for k = 1:numel(rayDeg)
        sv{k} = bothSides(abs(SWV.angle(:)) == rayDeg(k) & okFit);
    end

    if isempty(sh90)
        preGT = GTfixed;  GTsource = sprintf('held at %.0f Pa', GTfixed);
    else
        preGT = [];       GTsource = 'from the SH speed across the fibers';
    end
    [GTrec, PhiRec] = fitGTphi(sh0, sh90, rho, preGT);
    [zetaRec, ~, nrmseSV, nSV] = fitZeta(GTrec, PhiRec, rayDeg, sv, rho, zetaBounds);
    if strcmpi(fitProcedure, 'joint')
        [PhiRec, zetaRec, ~, nrmseSV, nSV] = fitPhiZeta(GTrec, sh0, rayDeg, sv, rho, ...
                                                    phiBounds, zetaBounds, PhiRec, zetaRec);
    end

    Recovery = table({'GT (Pa)'; 'Phi'; 'zeta'}, [GTtrue; Phi; zeta], ...
                     [GTrec; PhiRec; zetaRec], ...
                     'VariableNames', {'Parameter', 'True', 'Recovered'});
    Recovery.ErrorPct = 100 * (Recovery.Recovered - Recovery.True) ./ Recovery.True;
    disp(Recovery)
    fprintf('GT %s | %s fit | NRMSE = %.4f (n = %d speeds)\n', GTsource, fitProcedure, nrmseSV, nSV);

    save(outMat, 'Recovery', 'sh90', '-append');
    fprintf('Recovery appended to: %s\n', outMat);
end
