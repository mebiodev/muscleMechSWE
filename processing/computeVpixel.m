function d = computeVpixel(d, cfg)
    cachePath = fullfile(fileparts(d.path), [d.name, '_vpixel.mat']);
    if cfg.cacheVpixel && isfile(cachePath)
        S = load(cachePath, 'VpixelFilt');
        d.vpixel = S.VpixelFilt;
        fprintf('%s: cached %s\n', d.name, mat2str(size(d.vpixel)));
        if ~cfg.keepIQ, d.iq = []; end
        return
    end
    if isfield(d, 'vel') && ~isempty(d.vel)
        % particle velocity supplied directly (other scanners, simulations):
        % skip the velocity estimator, keep the temporal low-pass
        d.vpixel = lowpassTime(single(d.vel), cfg);
        d.vel = [];
        fprintf('%s: VpixelFilt %s (from vel)\n', d.name, mat2str(size(d.vpixel)));
        return
    end
    if isempty(d.iq)
        error('%s: no IQ data, no vel data and no cache', d.name);
    end
    
    [D, L, F, P] = size(d.iq);
    out = [];
    for f = 1:F
        iq = reshape(d.iq(:,:,f,:), D, L, P);
        switch lower(cfg.algorithm)
            case 'loupas', v = loupas(iq, cfg);
            case 'kasai',  v = kasai(iq, cfg);
            otherwise, error('unknown algorithm %s', cfg.algorithm);
        end
        if ~isempty(cfg.medianKernel)
            for k = 1:size(v,3)
                v(:,:,k) = medfilt2(v(:,:,k), cfg.medianKernel);
            end
        end
        if isempty(out)
            out = zeros(D, L, F, size(v,3), 'single');
        end
        out(1:size(v,1), :, f, :) = single(reshape(v, size(v,1), L, 1, size(v,3)));
        fprintf('%s: push frame %d/%d\r', d.name, f, F);
    end
    
    d.vpixel = lowpassTime(out, cfg);
    if cfg.cacheVpixel
        VpixelFilt = d.vpixel; %#ok<NASGU>
        save(cachePath, 'VpixelFilt', '-v7.3');
    end
    if ~cfg.keepIQ, d.iq = []; end
    fprintf('%s: VpixelFilt %s\n', d.name, mat2str(size(d.vpixel)));
end
