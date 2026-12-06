%% muscleMechSWE FE example: the FE route on two simulated runs
% Runs the post-processing of simulation/run_fe_simulation.m on compact
% copies of the nodal output (axial velocity in the imaging plane) in
% examples/example_data/, so LS-DYNA and the large nodout files are not needed:
%   fe_plane_fiber0.mat   fibers along the imaging plane (0 deg)
%   fe_plane_fiber90.mat  fibers across the imaging plane (90 deg), for GT
% Steps: automatic time-of-flight speeds along ray angles -35 to 35 deg
% (same ROI as the experiments), comparison with the analytical SV group
% speeds, and parameter recovery (GT and Phi from SH, then zeta from SV;
% Sec. III.C). Figure: the SV wavefront (polar) with the model at the true
% and recovered properties.
% For your own ultrasound data, see processing/run_processing.m
% and the README.

here = fileparts(mfilename('fullpath'));          % examples/
addpath(fileparts(here)); setup;                  % repository folders on the path
F0  = load(fullfile(here, 'example_data', 'fe_plane_fiber0.mat'));
F90 = load(fullfile(here, 'example_data', 'fe_plane_fiber90.mat'));
truth = F0.truth;
rho   = 1000;                                   % kg/m^3
FP    = [0, 0, -F0.focus_m];                    % focal point (m)

% Settings of the angular sweep in run_fe_simulation.m
P = struct( ...
    'NumRows',           17, ...                % same ROI as the experiments:
    'NumColumns',        201, ...               % 201 x 17 at 0.5 wavelength
    'OffsetRow',         0.5*1540/5.2083e6, ... % m
    'OffsetColumn',      0.5*1540/5.2083e6, ... % m
    'FrameRate',         4e4, ...               % Hz (FE output every 25 us)
    'FilteringFlag',     true, ...
    'NormalizationFlag', false, ...
    'fcutoff',           1500, ...              % Hz
    'filterorder',       3);
RelThresh  = 0.010;                             % peak-rejection threshold
Robust     = true;                              % bisquare robust line fit
PropAngles = -35:5:35;                          % ray angles, deg
fitProcedure = 'sequential';   % 'sequential' (Sec. III.C) | 'joint' (Phi and zeta together, GT fixed)

%% Group speeds (automatic time of flight)
SWV0  = feSweep(F0,  FP, PropAngles, P, RelThresh, Robust);
SWV90 = feSweep(F90, FP, 0,          P, RelThresh, Robust);   % SH across the fibers
disp(SWV0)

%% Comparison with the model at the true properties
good   = SWV0.R2Up > 0.9 & SWV0.R2Down > 0.9;
vMeas  = mean(abs([SWV0.vUp, SWV0.vDown]), 2);
vModel = svGroupAtRay(deg2rad(SWV0.angle), truth.GT, truth.Phi, truth.zeta, rho);
NRMSE  = sqrt(mean((vMeas(good) - vModel(good)).^2)) / sqrt(mean(vMeas(good).^2));
fprintf('NRMSE of the FE speeds against the model: %.3f (n = %d angles)\n', NRMSE, nnz(good));

%% Parameter recovery (Sec. III.C)
sh90 = abs([SWV90.vUp(1); SWV90.vDown(1)]);     % SH across the fibers
i0   = find(SWV0.angle == 0 & good);
sh0  = abs([SWV0.vUp(i0); SWV0.vDown(i0)]);     % SH along the fibers
rayDeg = 5:5:35;
sv = cell(1, numel(rayDeg));                    % SV, both sides, |ray angle|
for k = 1:numel(rayDeg)
    ik = abs(SWV0.angle) == rayDeg(k) & good;
    sv{k} = abs([SWV0.vUp(ik); SWV0.vDown(ik)]);
end
[GT, Phi] = fitGTphi(sh0, sh90, rho, []);
zeta      = fitZeta(GT, Phi, rayDeg, sv, rho, [1 20]);
if strcmpi(fitProcedure, 'joint')
    [Phi, zeta] = fitPhiZeta(GT, sh0, rayDeg, sv, rho, [0 20], [1 20], Phi, zeta);
end

fprintf('\n%s fit      recovered     truth\n', fitProcedure);
fprintf('GT (Pa)  %10.0f %9.0f\n', GT,   truth.GT);
fprintf('Phi      %10.2f %9.2f\n', Phi,  truth.Phi);
fprintf('zeta     %10.2f %9.2f\n', zeta, truth.zeta);

% SV wavefront: FE speeds against the model with the true and the recovered properties
Atrue = analyticalGroupVelocity(truth.GT, truth.Phi, truth.zeta, rho, 0);
Arec  = analyticalGroupVelocity(GT, Phi, zeta, rho, 0);
figure('Name', 'FE example: SV wavefront (polar)', 'NumberTitle', 'off', 'Color', 'w');
pax = polaraxes; hold(pax, 'on');
polarplot(pax, deg2rad(Atrue.psiSV), Atrue.VSV, 'b--', 'LineWidth', 2, 'DisplayName', 'Model, true properties');
polarplot(pax, deg2rad(Arec.psiSV),  Arec.VSV,  'r-',  'LineWidth', 1.5, 'DisplayName', 'Model, recovered properties');
polarplot(pax, deg2rad(SWV0.angle(good)), vMeas(good), 'bo', 'MarkerSize', 7, 'LineWidth', 1.5, 'DisplayName', 'FE group speeds');
pax.ThetaZeroLocation = 'right'; pax.ThetaDir = 'clockwise'; pax.ThetaLim = [-60 60];
pax.FontWeight = 'bold';
title(pax, sprintf('Recovered: G_T = %.0f Pa, \\Phi = %.2f, \\zeta = %.2f  (truth %.0f Pa, %.0f, %.0f)', ...
      GT, Phi, zeta, truth.GT, truth.Phi, truth.zeta));
legend(pax, 'Location', 'southoutside');

%% Local function
function T = feSweep(plane, FP, angles, P, RelThresh, Robust)
% Time-of-flight speeds for each ray angle, as in run_fe_simulation.m.
    n = numel(angles);
    vU = nan(n, 1); vD = vU; rU = vU; rD = vU;
    for k = 1:n
        [map, xRange, tRange] = buildVelocityMap(plane, FP, angles(k), P);
        [vU(k), vD(k), sU, sD] = extractSWV(map, tRange, xRange*1000, RelThresh, Robust);
        rU(k) = sU.R2; rD(k) = sD.R2;
    end
    T = table(angles(:), vU, vD, rU, rD, ...
              'VariableNames', {'angle', 'vUp', 'vDown', 'R2Up', 'R2Down'});
end
