function h = drawFitLine(ax, t, x, v)
% Draw the fitted line across the span of the points used for the fit.
    if numel(t) < 2 || isnan(v)
        h = gobjects(1);
        return
    end
    tspan = [min(t), max(t)];
    b     = mean(x) - v*mean(t);          % intercept through the centroid
    h     = line(ax, tspan, v*tspan + b, 'LineWidth', 2, 'Color', 'w');
end
