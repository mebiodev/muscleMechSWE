function T = saveStore(WV, outDir)
    ks = keys(WV);
    trial = strings(0,1); angleDeg = []; side = strings(0,1);
    swv = []; r2 = []; npts = []; okv = [];
    act = strings(0,1); str = strings(0,1); pa = strings(0,1);
    for i = 1:numel(ks)
        rec = WV(ks{i});
        for a = 1:numel(rec.angles)
            for j = 1:2
                trial(end+1,1)    = string(rec.trial);        %#ok<AGROW>
                pa(end+1,1)       = string(rec.probeAngle);   %#ok<AGROW>
                act(end+1,1)      = string(rec.activation);   %#ok<AGROW>
                str(end+1,1)      = string(rec.stretch);      %#ok<AGROW>
                angleDeg(end+1,1) = rec.angles(a);            %#ok<AGROW>
                if j == 1, side(end+1,1) = "up"; else, side(end+1,1) = "down"; end %#ok<AGROW>
                swv(end+1,1)  = rec.wv(a,j);                  %#ok<AGROW>
                r2(end+1,1)   = rec.r2(a,j);                  %#ok<AGROW>
                npts(end+1,1) = rec.npts(a,j);                %#ok<AGROW>
                okv(end+1,1)  = rec.ok(a);                    %#ok<AGROW>
            end
        end
    end
    T = table(trial, pa, act, str, angleDeg, side, swv, r2, npts, logical(okv), ...
        'VariableNames', {'trial','probeAngle','activation','stretch', ...
                          'angleDeg','side','swv','r2','n','ok'});
    writetable(T, fullfile(outDir, 'group_speeds.csv'));
    fprintf('saved group_speeds.csv (%d rows)\n', height(T));
end
