%% =======================================================================
%  Standalone Field II: focused push pressure field in three orthogonal
%  planes through the focal point.
%
%  Pure acoustic simulation. No config files, no FE mesh, no external
%  functions -- everything is defined below. Requires only Field II
%  (i.e. field_init and friends must be on the MATLAB path).
%
%  COORDINATE CONVENTION -- matches Field II's native frame for
%  xdc_focused_array (verified against the Field II users' guide):
%     x = LATERAL (azimuth)  -> elements run along x (width, kerf in x);
%                               electronically focused/steerable; tight beam.
%     y = ELEVATION          -> element height in y, focused by Rfocus lens;
%                               broad beam.
%     z = AXIAL              -> propagation (array at z=0, focus at -z).
%
%  Planes plotted:
%     XZ = lateral-axial   (imaging plane, tight waist)  at y = FP(2)
%     YZ = elevation-axial (broad)                       at x = FP(1)
%     XY = lateral-elevation cross-section               at z = FP(3)
%  =======================================================================
clear; clc;

cfg = fe_config();
if ~isempty(cfg.FieldIIDir), addpath(cfg.FieldIIDir); end

%% ----------------------------------------------------------- Probe / medium
P.f0        = 5.3e6;     % transducer center frequency (Hz)
P.fs        = 100e6;     % simulation sampling frequency (Hz)
P.c         = 1540;      % speed of sound (m/s)
P.lambda    = P.c / P.f0;

P.num_elem  = 192;        % number of array elements (distributed along x = lateral)
P.width     = 0.2e-3;   % element size in x -- lateral   (m)
P.kerf      = 0.023e-3;  % gap between elements in x      (m)
P.height    = 6.0e-3;    % element size in y -- elevation (m)
P.Rfocus    = 28e-3;     % elevation (lens) focus radius, acts in y (m)
P.noSubX    = 1;         % mathematical sub-elements across width (x)
P.noSubY    = 10;        %                      across height (y)

% Excitation / impulse
P.pushCycles = 1000;       % push length in cycles (long -> ARFI push)
P.fracBW     = 0.75;     % fractional bandwidth of the impulse response
P.alpha      = 0.5;      % attenuation (dB/cm/MHz)

%% ----------------------------------------------------------------- Focus
Focus         = 75e-3;   % focal depth (m)
SteeringAngle = 0;       % steering in the XZ (LATERAL-axial) plane (deg)

% Electronic steering tilts the beam in the x-z plane (the element axis).
% The lateral offset therefore goes in x, NOT y.
if SteeringAngle ~= 0
    FP = [Focus*sind(SteeringAngle), 0, -Focus*cosd(SteeringAngle)];
else
    FP = [0, 0, -Focus];
end

pitch    = P.width + P.kerf;
aperture = P.num_elem * pitch;                 % lateral (x) aperture
Fnum     = Focus / aperture;
fprintf('Lateral aperture = %.1f mm | F-number = %.2f | lambda = %.3f mm\n', ...
        aperture*1e3, Fnum, P.lambda*1e3);
fprintf('Elevation aperture = %.1f mm (height) | Rfocus = %.1f mm\n', ...
        P.height*1e3, P.Rfocus*1e3);

%% ------------------------------------------------------ Plotting options
PLOT_DB = true;          % true -> dB re. peak, false -> linear normalized
DB_FLOOR = -40;          % dB display floor
METRIC  = 'intensity';   % 'intensity' = sum(p.^2) , 'peak' = max(|p|)

%% -------------------------------------------------- Plane extents / grid
HalfLat  = 6e-3;    % lateral   (x) half-width (m)
HalfElev = 6e-3;    % elevation (y) half-width (m)
HalfAx   = 12e-3;   % axial     (z) half-width (m) -- beam is long
ngrid    = 151;     % samples per axis (runtime ~ 3*ngrid^2 field points)

xg = FP(1) + linspace(-HalfLat,  HalfLat,  ngrid);   % x = lateral
yg = FP(2) + linspace(-HalfElev, HalfElev, ngrid);   % y = elevation
zg = FP(3) + linspace(-HalfAx,   HalfAx,   ngrid);   % z = axial

%% ------------------------------------------------------- Field II setup
field_init(-1);                       % -1 suppresses the startup banner
set_field('c',  P.c);
set_field('fs', P.fs);

% Elevation-focused linear array: elements along x, height/Rfocus in y.
Th = xdc_focused_array(P.num_elem, P.width, P.height, P.kerf, ...
                       P.Rfocus, P.noSubX, P.noSubY, FP');

% Impulse response: Gaussian-weighted tone at f0
tc  = gauspuls('cutoff', P.f0, P.fracBW, -6, -40);
t   = -tc:1/P.fs:tc;
imp = gauspuls(t, P.f0, P.fracBW);
xdc_impulse(Th, imp);

% Excitation: tone burst (the push)
texc = 0:1/P.fs:P.pushCycles/P.f0;
xdc_excitation(Th, sin(2*pi*P.f0*texc));

% Delay reference at the geometric array center
xdc_center_focus(Th, [0 0 0]);

% Frequency-dependent attenuation
Freq_att = P.alpha * 100/1e6;         % (dB/cm/MHz) -> Field II units
att_f0   = P.f0;
set_field('att',      Freq_att * att_f0);
set_field('Freq_att', Freq_att);
set_field('att_f0',   att_f0);
set_field('use_att',  1);

%% ---------------------------------- Metric on a set of field points [Nx3]
switch METRIC
    case 'intensity'
        pointMetric = @(pt) sum(calc_hp(Th, pt).^2);   % time-integrated I
        cbarLabel   = 'sum(p^2)';
    case 'peak'
        pointMetric = @(pt) max(abs(calc_hp(Th, pt)));  % peak pressure
        cbarLabel   = 'max|p|';
    otherwise
        error('METRIC must be ''intensity'' or ''peak''.');
end
calcPlane = @(pts) arrayfun(@(k) pointMetric(pts(k,:)), (1:size(pts,1))');

%% --------------------------------------------------- Sample the 3 planes
fprintf('Sampling XZ (lateral-axial) plane...\n');
[Xq, Zq] = meshgrid(xg, zg);
pts = [Xq(:), FP(2)*ones(numel(Xq),1), Zq(:)];
Ixz = reshape(calcPlane(pts), size(Xq));

fprintf('Sampling YZ (elevation-axial) plane...\n');
[Yq, Zq] = meshgrid(yg, zg);
pts = [FP(1)*ones(numel(Yq),1), Yq(:), Zq(:)];
Iyz = reshape(calcPlane(pts), size(Yq));

fprintf('Sampling XY (cross-section at focal depth)...\n');
[Xq, Yq] = meshgrid(xg, yg);
pts = [Xq(:), Yq(:), FP(3)*ones(numel(Xq),1)];
Ixy = reshape(calcPlane(pts), size(Xq));

field_end;

%% ------------------------------------------------------------- Normalize
Imax = max([Ixz(:); Iyz(:); Ixy(:)]);
if PLOT_DB
    toDisp  = @(I) max(10*log10(I/Imax), DB_FLOOR);
    clims   = [DB_FLOOR, 0];
    unitStr = '(dB re. peak)';
else
    toDisp  = @(I) I/Imax;
    clims   = [0, 1];
    unitStr = '(normalized)';
end
Dxz = toDisp(Ixz);  Dyz = toDisp(Iyz);  Dxy = toDisp(Ixy);

%% ----------------------------------------------------------------- Plot
set(0,'DefaultAxesFontName','Times');
figure('Name', 'Field II: orthogonal planes at focus', ...
       'Position', [120 300 1400 430]);

% --- Lateral-axial (imaging plane) -- expect the TIGHT beam waist here ----
subplot(1,3,1);
imagesc(xg*1e3, zg*1e3, Dxz); set(gca,'YDir','normal'); axis image; clim(clims);
xlabel('y - lateral (mm)'); ylabel('z - axial (mm)');
title(sprintf('Lateral-axial  (x = %.1f mm)', FP(2)*1e3)); colorbar;
hold on; plot(FP(1)*1e3, FP(3)*1e3, 'w+', 'MarkerSize', 12, 'LineWidth', 2);

% --- Elevation-axial -- expect the BROAD beam here ------------------------
subplot(1,3,2);
imagesc(yg*1e3, zg*1e3, Dyz); set(gca,'YDir','normal'); axis image; clim(clims);
xlabel('x - elevation (mm)'); ylabel('z - axial (mm)');
title(sprintf('Elevation-axial  (y = %.1f mm)', FP(1)*1e3)); colorbar;
hold on; plot(FP(2)*1e3, FP(3)*1e3, 'w+', 'MarkerSize', 12, 'LineWidth', 2);
xline(0, 'w--', 'LineWidth', 1.5);                     % x = 0 symmetry plane

% --- Lateral-elevation cross-section at focal depth -----------------------
subplot(1,3,3);
imagesc(xg*1e3, yg*1e3, Dxy); set(gca,'YDir','normal'); axis image; clim(clims);
xlabel('y - lateral (mm)'); ylabel('x - elevation (mm)');
title(sprintf('Cross-section  (z = %.1f mm, focal depth)', FP(3)*1e3)); colorbar;
hold on; plot(FP(1)*1e3, FP(2)*1e3, 'w+', 'MarkerSize', 12, 'LineWidth', 2);
yline(0, 'w--', 'LineWidth', 1.5);                     % x = 0 symmetry plane

colormap(hot);
sgtitle(sprintf('Field II %s %s  |  focus [%.1f, %.1f, %.1f] mm  |  F/%.2f', ...
        cbarLabel, unitStr, FP(1)*1e3, FP(2)*1e3, FP(3)*1e3, Fnum), ...
        'FontWeight', 'bold');
