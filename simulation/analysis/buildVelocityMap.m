function [map, xRange, tRange] = buildVelocityMap(Nodeout, FP, PropAngle, P)
% Velocity-time map along one propagation direction.
%
% Extracts the YZ-plane nodes, samples a line at PropAngle through the focus,
% pulls each node's z-velocity trace, filters, and returns the velocity-time
% map. Pure function -- no GUI, no globals -- so the angular sweep can call it
% in a loop.
%
% Inputs
%   Nodeout    parsed LS-DYNA nodout: [time, nodeID, xyz-disp, xyz-vel, ...
%                                      xyz-accl, xyz-coord]
%              or a compact imaging plane (example data): struct with
%              .node_id, .y_m, .z_m (N x 1, m) and .vz (N x time, z-velocity)
%   FP         1 x 3 focal point (m)
%   PropAngle  propagation direction (deg)
%   P          struct of parameters:
%                .NumRows, .NumColumns      (odd)
%                .OffsetRow, .OffsetColumn  (m)
%                .FrameRate                 (Hz)
%                .FilteringFlag, .NormalizationFlag
%                .fcutoff (Hz, default 1500), .filterorder (default 3)
%
% Outputs
%   map      NumColumns x NoTimePoints velocity-time map
%   xRange   1 x NumColumns signed distance from focus along PropAngle (m)
%   tRange   1 x NoTimePoints time axis (ms)

    if ~isfield(P, 'fcutoff'),     P.fcutoff     = 1500; end
    if ~isfield(P, 'filterorder'), P.filterorder = 3;    end

    assert(mod(P.NumRows,2)==1 && mod(P.NumColumns,2)==1, ...
           'NumRows and NumColumns must be odd.');

    % --- YZ-plane nodes at t = 0 
    if isstruct(Nodeout)                                 % compact imaging plane
        sel = Nodeout.y_m(:) <= 0.02 & Nodeout.y_m(:) >= -0.02;
        YZnodes = [double(Nodeout.node_id(sel)), zeros(nnz(sel), 1), ...
                   double(Nodeout.y_m(sel)), double(Nodeout.z_m(sel))];
    else
        Tol = 1e-7;
        YZnodes = Nodeout(abs(Nodeout(:,12)) < Tol & ...
                          Nodeout(:,13) <= 0.02 & Nodeout(:,13) >= -0.02 & ...
                          Nodeout(:,1) == 0, [2, 12:14]);
    end
    YZnodes = sortrows(YZnodes, 4);

    % --- Focal node 
    dist = hypot(YZnodes(:,3) - FP(2), YZnodes(:,4) - FP(3));
    [~, iFP] = min(dist);
    FPNode = YZnodes(iFP, :);

    % --- Sample points along the propagation direction 
    i = (-(P.NumRows-1)/2 : (P.NumRows-1)/2).';
    Midpoints = [zeros(P.NumRows,1), ...
                 FP(2) + i*P.OffsetRow*sind(PropAngle), ...
                 FP(3) - i*P.OffsetRow*cosd(PropAngle)];

    j  = (-(P.NumColumns-1)/2 : (P.NumColumns-1)/2);
    Yq = Midpoints(:,2) + j*P.OffsetColumn*cosd(PropAngle);
    Zq = Midpoints(:,3) + j*P.OffsetColumn*sind(PropAngle);

    idx = knnsearch(YZnodes(:,3:4), [Yq(:), Zq(:)]);
    PropNodes = reshape(YZnodes(idx,:), P.NumRows, P.NumColumns, 4);

    % --- Signed distance from the focus, projected on the propagation dir --
    midRow = ceil(P.NumRows/2);
    dy = squeeze(PropNodes(midRow,:,3)) - FPNode(3);
    dz = squeeze(PropNodes(midRow,:,4)) - FPNode(4);
    xRange = dy*cosd(PropAngle) + dz*sind(PropAngle);    % m

    % --- Node ID -> time-trace lookup (one pass over Nodeout) 
    if isstruct(Nodeout)
        uNodes = double(Nodeout.node_id(:));
        Vz     = double(Nodeout.vz);
    else
        [uNodes, ~, ic] = unique(Nodeout(:,2));
        [uTimes, ~, it] = unique(Nodeout(:,1));
        Vz = accumarray([ic, it], Nodeout(:,8), [numel(uNodes), numel(uTimes)]);
    end

    [tfound, rowIdx] = ismember(PropNodes(:,:,1), uNodes);
    assert(all(tfound(:)), 'Some PropNodes IDs were not found in Nodeout.');
    AbsVz = reshape(Vz(rowIdx(:), :), P.NumRows, P.NumColumns, []);

    RelVz        = AbsVz - AbsVz(:,:,1);                 % baseline removal
    WaveVelocity = squeeze(mean(RelVz, 1));              % NumColumns x NoTime

    % --- Temporal lowpass
    if P.FilteringFlag
        [b, a] = butter(P.filterorder, P.fcutoff/(P.FrameRate/2), 'low');
        output = filtfilt(b, a, WaveVelocity.').';
    else
        output = WaveVelocity;
    end

    map = -output;
    if P.NormalizationFlag
        map = map / max(abs(map(:)));
    end

    % --- Time axis
    NoTimePoints = size(map, 2);
    tRange = (0:NoTimePoints-1) * 1000 / P.FrameRate;    % ms
end
