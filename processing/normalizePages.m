function m = normalizePages(m)
% z-score each page across lateral position (MATLAB `normalize` on columns)
    mu = mean(m, 1);
    sd = std(m, 0, 1);
    sd(sd == 0) = 1;
    m = (m - mu) ./ sd;
end
