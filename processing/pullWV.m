function v = pullWV(rec, a, dirs, requireOK)
    v = [];
    if a < 1 || a > size(rec.wv,1), return; end
    if requireOK && ~rec.ok(a), return; end
    v = abs(rec.wv(a, dirs));
    v = v(isfinite(v) & v > 0);
    v = v(:)';
end
