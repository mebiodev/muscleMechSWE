function [vUp, vDown, sUp, sDown] = extractSWV(map, tRange, xRangemm, RelThresh, Robust)
% Automatic shear wave velocity from a velocity-time map.
%
% The non-interactive counterpart of the ManualToF GUI: runs the same
% feDetectToF + feFitSWV pipeline with no clicking, so it can be looped over many
% propagation angles.
%
% Outputs
%   vUp, vDown   shear wave velocity on the two halves of the ROI, split at the
%                focus: up = positions >= focus (right of the focus in the image),
%                down = positions < focus (left) (m/s)
%   sUp, sDown   fit stats structs (.R2, .CI, .n, .RMSE) -- use these to
%                reject angles where the fit is poor

    if nargin < 4 || isempty(RelThresh), RelThresh = 0.10; end
    if nargin < 5 || isempty(Robust),    Robust    = true; end

    [pos, tof] = feDetectToF(map, tRange, xRangemm, [], RelThresh);

    centerPos = xRangemm(ceil(numel(xRangemm)/2));
    isUp = pos >= centerPos;

    [vUp,   sUp]   = feFitSWV(tof( isUp), pos( isUp), Robust);
    [vDown, sDown] = feFitSWV(tof(~isUp), pos(~isUp), Robust);
end
