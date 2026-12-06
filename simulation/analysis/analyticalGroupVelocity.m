function A = analyticalGroupVelocity(GT, Phi, zeta, rho, sigma, psiQuery, nAlpha)
% SH and SV group-velocity profiles for an
% incompressible, transversely isotropic medium with uniaxial prestress.
%   Phase velocities (Eq. 6, with optional acoustoelastic sigma terms;
%   sigma = 0 reproduces the paper):
%       rho*v_SH(a)^2 = GT*(1 + Phi*cos^2(a) + (sigma/GT)*cos^2(a))
%       rho*v_SV(a)^2 = GT*(1 + Phi + (zeta-Phi)*sin^2(2a) + (sigma/GT)*cos(2a))
%
%   Group velocity components (Eq. 8):
%       V1 = v*sin(a) + dv/da * cos(a)
%       V3 = v*cos(a) - dv/da * sin(a)
%
%   Ray (group) angle (Eq. 9):
%       psi = atan2(V1, V3)
%
% The derivatives dv/da are analytic (no Symbolic Toolbox needed).
%
% IMPORTANT -- phase vs ray angle. Eq. 6 is parameterized by the PHASE angle
% a (angle between the fibre axis and the propagation normal). Your simulated
% velocities are sampled at RAY angles psi. psi(a) has no closed-form inverse,
% so a is swept densely, (psi, |V|) pairs are formed, and |V| is interpolated
% at psiQuery.
%
% Inputs
%   GT        transverse shear modulus (Pa)
%   Phi       shear anisotropy   = GL/GT - 1
%   zeta      normal anisotropy  = EL/ET - 1
%   rho       density (kg/m^3)
%   sigma     uniaxial prestress (Pa). 0 for the unstressed case.
%   psiQuery  ray angles at which to return the group velocity (deg).
%             Optional -- omit to get the full swept profile only.
%   nAlpha    number of phase-angle samples (default 2001)
%
% Output struct A
%   .alpha      swept phase angles (deg)
%   .psiSH/.psiSV   corresponding ray angles (deg)
%   .VSH/.VSV       corresponding group-velocity magnitudes (m/s)
%   .V1SH,.V3SH,... group-velocity components (for polar wavefront plots)
%   .vSH_q/.vSV_q   group velocity interpolated at psiQuery (m/s), if given
%   .multivalued    true if psi(a) is non-monotonic for SV (cusps / triplication)

    if nargin < 7 || isempty(nAlpha),   nAlpha   = 2001; end
    if nargin < 6,                      psiQuery = [];   end

    % Sweep the phase angle over a range that comfortably brackets +/-90 deg
    a  = linspace(-pi/2, pi/2, nAlpha).';        % rad
    Ac = GT / rho;                               % (m/s)^2
    s  = sigma / GT;                             % dimensionless prestress

    % --- Phase velocities and their derivatives (analytic) -----------------
    fSH  = 1 + (Phi + s).*cos(a).^2;
    vSH  = sqrt(Ac .* fSH);
    dfSH = -(Phi + s) .* sin(2*a);
    dvSH = Ac .* dfSH ./ (2*vSH);

    fSV  = 1 + Phi + (zeta - Phi).*sin(2*a).^2 + s.*cos(2*a);
    vSV  = sqrt(Ac .* fSV);
    dfSV = 2*(zeta - Phi).*sin(4*a) - 2*s.*sin(2*a);
    dvSV = Ac .* dfSV ./ (2*vSV);

    % --- Group velocity components (Eq. 8) --------------------------------
    V1SH = vSH.*sin(a) + dvSH.*cos(a);
    V3SH = vSH.*cos(a) - dvSH.*sin(a);

    V1SV = vSV.*sin(a) + dvSV.*cos(a);
    V3SV = vSV.*cos(a) - dvSV.*sin(a);

    % --- Ray angle and group speed (Eq. 9) --------------------------------
    psiSH = atan2(V1SH, V3SH);
    psiSV = atan2(V1SV, V3SV);

    VSH = hypot(V1SH, V3SH);
    VSV = hypot(V1SV, V3SV);

    A = struct( ...
        'alpha', rad2deg(a), ...
        'psiSH', rad2deg(psiSH), 'VSH', VSH, 'V1SH', V1SH, 'V3SH', V3SH, ...
        'psiSV', rad2deg(psiSV), 'VSV', VSV, 'V1SV', V1SV, 'V3SV', V3SV, ...
        'GT', GT, 'Phi', Phi, 'zeta', zeta, 'rho', rho, 'sigma', sigma);

    % SV triplication check: psi(a) non-monotonic means the wavefront has cusps
    % and more than one group velocity exists at some ray angles.
    A.multivalued = any(diff(psiSV) <= 0);

    % --- Interpolate onto the requested ray angles ------------------------
    if ~isempty(psiQuery)
        psiQuery = psiQuery(:);
        A.psiQuery = psiQuery;
        A.vSH_q = interpBranch(rad2deg(psiSH), VSH, psiQuery);
        A.vSV_q = interpBranch(rad2deg(psiSV), VSV, psiQuery);
    end
end


% ---------------------------------------------------------------------------
function vq = interpBranch(psi, V, psiq)
% Interpolate V(psi) at psiq on the INNER branch: the monotonic run of
% psi(alpha) containing alpha = 0 (psi ~ 0). In a triplicated SV wavefront
% that is the central lobe; the cusp corners are outer branches and are
% excluded, so the fit follows the inner branch the FE points sit on.

    n  = numel(psi);
    i0 = round(n/2);                       % alpha = 0 sample (sweep symmetric about 0)

    % extend outward while psi stays monotonic; stop at the first fold (cusp)
    hi = i0;  while hi < n && psi(hi+1) > psi(hi), hi = hi + 1; end
    lo = i0;  while lo > 1 && psi(lo-1) < psi(lo), lo = lo - 1; end

    p = psi(lo:hi);  v = V(lo:hi);
    [p, iu] = unique(p);  v = v(iu);       % strictly increasing -> interp1 safe
    vq = interp1(p, v, psiq, 'linear', NaN);
end
