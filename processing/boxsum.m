function y = boxsum(x, k1, k3)
% sliding-window sum of length k1 along dim 1 and k3 along dim 3
    if k1 > 1
        c = cumsum(x, 1);
        c = cat(1, zeros(1, size(x,2), size(x,3), 'like', x), c);
        x = c(k1+1:end, :, :) - c(1:end-k1, :, :);
    end
    c = cumsum(x, 3);
    c = cat(3, zeros(size(x,1), size(x,2), 1, 'like', x), c);
    y = c(:, :, k3+1:end) - c(:, :, 1:end-k3);
end
