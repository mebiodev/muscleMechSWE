function Fits = fitRepetitions(Reps, cfg, verbose, preGTmap)
    if nargin < 3, verbose = true; end
    if nargin < 4, preGTmap = []; end

    n = numel(Reps);
    activation = strings(n,1); stretch = strings(n,1); direction = strings(n,1);
    trial0 = strings(n,1);
    rep = zeros(n,1);
    GT = nan(n,1); phi = nan(n,1); zeta = nan(n,1);
    GL = nan(n,1); ET = nan(n,1); EL = nan(n,1); nuTT = nan(n,1);
    nrmseSH = nan(n,1); nrmseSV = nan(n,1); nSV = zeros(n,1);
    
    for i = 1:n
        R = Reps(i);
        sh0 = [R.sh0L(:); R.sh0R(:)];
        sv  = cellfun(@(a,b)[a(:); b(:)], R.svL, R.svR, 'uni', 0);
        preGT = [];
        if ~isempty(preGTmap) && isKey(preGTmap, char(string(R.stretch)))
            preGT = preGTmap(char(string(R.stretch)));
        end
        [GT(i), phi(i), ~, nrmseSH(i)]   = fitGTphi(sh0, R.sh90, cfg.rho, preGT);
        [zeta(i), ~, nrmseSV(i), nSV(i)] = fitZeta(GT(i), phi(i), R.rayAngles, sv, cfg.rho, cfg.zetaBounds);
        if isfield(cfg, 'fitProcedure') && strcmpi(cfg.fitProcedure, 'joint')
            [phi(i), zeta(i), ~, nrmseSV(i)] = fitPhiZeta(GT(i), sh0, R.rayAngles, sv, cfg.rho, ...
                                                       cfg.phiBounds, cfg.zetaBounds, phi(i), zeta(i));
        end
        nuTT(i) = 1 - 0.5/(zeta(i)+1);
        ET(i)   = 2*GT(i)*(1+nuTT(i));
        EL(i)   = ET(i)*(zeta(i)+1);
        GL(i)   = GT(i)*(1+phi(i));
        activation(i)=string(R.activation); stretch(i)=string(R.stretch);
        direction(i)=string(R.direction);   trial0(i)=string(R.trial0);
        rep(i)=R.rep;
        if verbose
            fprintf('[%d/%d] act=%-4s stretch=%-4s rep %d:  GT=%7.1f  phi=%5.2f  zeta=%5.2f\n', ...
                i, n, R.activation, R.stretch, R.rep, GT(i), phi(i), zeta(i));
        end
    end
    Fits = table(activation, stretch, rep, direction, trial0, ...
                 GT, phi, zeta, GL, ET, EL, nuTT, nrmseSH, nrmseSV, nSV);
end
