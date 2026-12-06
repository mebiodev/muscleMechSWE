function ke = poolZetaCap(Rset, GT, phi, cap, cfg)
% Pool SV (L+R) across all reps in Rset, keep ray angles within +/-cap, fit one zeta.
    nRay = numel(Rset(1).rayAngles);
    keepA = abs(Rset(1).rayAngles) <= cap;
    svPool = cell(1, nRay);
    for k = 1:nRay, svPool{k} = []; end
    for i = 1:numel(Rset)
        R = Rset(i);
        for k = 1:nRay
            svPool{k} = [svPool{k}, R.svL{k}(:).', R.svR{k}(:).'];
        end
    end
    ke = fitZeta(GT, phi, Rset(1).rayAngles(keepA), svPool(keepA), cfg.rho, cfg.zetaBounds);
end
