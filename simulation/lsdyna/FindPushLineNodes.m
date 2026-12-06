function LineNodes = FindPushLineNodes(AllNodes, FP, SteeringAngle, Tol)
% Nodes along the push beam axis (1D loading).
%
% The beam axis passes through the origin with direction FP/|FP|. A node is
% "on the line" if its perpendicular distance to that axis is below Tol.
%
% Inputs
%   AllNodes       N x 4  [nodeID, x, y, z]
%   FP             1 x 3  focal point [x, y, z] (m)
%   SteeringAngle  deg (unused directly -- FP already encodes the steer, but
%                  kept for signature symmetry with the 3D path)
%   Tol            perpendicular distance tolerance (m). Default: half the
%                  mesh spacing, i.e. 1e-3 for a 2 mm mesh.
%
% Output
%   LineNodes      M x 4  the subset of AllNodes on the push axis, sorted by
%                  distance from the transducer

    if nargin < 4 || isempty(Tol), Tol = 1e-3; end

    xyz = AllNodes(:, 2:4);

    % Unit vector along the beam axis (origin -> focus)
    u = FP(:).' / norm(FP);

    % Component of each node along the axis, and the perpendicular residual
    along = xyz * u.';                      % N x 1, signed distance along beam
    perp  = xyz - along * u;                % N x 3, component off the axis
    dperp = sqrt(sum(perp.^2, 2));          % N x 1, perpendicular distance

    onAxis = dperp < Tol;

    LineNodes = AllNodes(onAxis, :);

    % Sort by depth along the beam so the loads run transducer -> focus -> beyond
    [~, order] = sort(along(onAxis));
    LineNodes  = LineNodes(order, :);

    if isempty(LineNodes)
        error(['No nodes found on the push axis within %.3g m. ' ...
               'Increase Tol (mesh spacing may be coarser than assumed).'], Tol);
    end
end
