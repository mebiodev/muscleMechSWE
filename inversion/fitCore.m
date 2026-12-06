function est = fitCore(P, cfg, preGT)
% Paper: Sec. III.C and Eq. 12 (GT, Phi, zeta -> moduli).
    if nargin < 3, preGT = []; end
    sh0 = [P.sh0L(:); P.sh0R(:)];
    sv  = cellfun(@(a,b)[a(:); b(:)], P.svL, P.svR, 'uni', 0);
    [GT, phi] = fitGTphi(sh0, P.sh90, cfg.rho, preGT);
    zeta      = fitZeta(GT, phi, P.rayAngles, sv, cfg.rho, cfg.zetaBounds);
    if isfield(cfg, 'fitProcedure') && strcmpi(cfg.fitProcedure, 'joint')
        % Phi and zeta together (GT fixed), starting from the sequential values
        [phi, zeta] = fitPhiZeta(GT, sh0, P.rayAngles, sv, cfg.rho, ...
                                 cfg.phiBounds, cfg.zetaBounds, phi, zeta);
    end

    nuTT = 1 - 0.5/(zeta + 1);
    ET   = 2*GT*(1 + nuTT);
    EL   = ET*(zeta + 1);
    GL   = GT*(1 + phi);

    est = struct('GT',GT, 'phi',phi, 'zeta',zeta, ...
        'GL',GL, 'ET',ET, 'EL',EL, 'nuTT',nuTT);
end
