function storePut(WV, d, a, res)
    key = d.name;
    if isKey(WV, key)
        rec = WV(key);
    else
        nA = numel(d.angles);
        rec = struct('trial', d.name, ...
                     'probeAngle', d.probeAngle, 'activation', d.activation, ...
                     'stretch', d.stretch, 'number', d.number, ...
                     'angles', d.angles(:)', 'wv', nan(nA,2), 'r2', nan(nA,2), ...
                     'npts', zeros(nA,2), 'ok', false(nA,1));
    end
    rec.wv(a,:)   = [res.up.v,  res.down.v];
    rec.r2(a,:)   = [res.up.r2, res.down.r2];
    rec.npts(a,:) = [res.up.n,  res.down.n];
    rec.ok(a)     = res.ok;
    WV(key) = rec;
end
