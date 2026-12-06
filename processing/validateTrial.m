function S = validateTrial(S, name, cfg)
% Check one loaded trial file and return it in a standard form:
%   S.IQ   complex, depth x lateral x pushes x time   (or [])
%   S.vel  real (m/s), depth x lateral x pushes x time (or [])
%   S.x_mm, S.z_mm  pixel centres, mm (or [] to use the config grid)
% Clear messages for missing fields or wrong sizes.

    if isfield(S, 'IQData') && ~isfield(S, 'IQ'), S.IQ = S.IQData; end   % Verasonics name
    if ~isfield(S, 'IQ'),  S.IQ  = []; end
    if ~isfield(S, 'vel'), S.vel = []; end
    if isempty(S.IQ) && isempty(S.vel)
        error('%s: needs a variable IQ (or IQData) or vel', name);
    end
    if ~isempty(S.IQ) && ~isempty(S.vel)
        warning('%s: has both IQ and vel; using vel', name);
        S.IQ = [];
    end

    A = S.IQ; what = 'IQ';
    if isempty(A), A = S.vel; what = 'vel'; end
    if ndims(A) ~= 4
        error('%s: %s must be depth x lateral x pushes x time (got %s)', ...
            name, what, mat2str(size(A)));
    end
    if strcmp(what, 'IQ') && isreal(A)
        error('%s: IQ must be complex (use vel for particle velocity)', name);
    end
    if strcmp(what, 'vel') && ~isreal(A)
        error('%s: vel must be real (axial particle velocity, m/s)', name);
    end
    if size(A, 3) < 2
        error('%s: needs at least 2 pushes (got %d)', name, size(A, 3));
    end
    if size(A, 3) ~= cfg.pushRep
        warning('%s: %d pushes, expected %d (cfg.pushRep)', name, size(A, 3), cfg.pushRep);
    end

    % optional pixel grid
    if ~isfield(S, 'x_mm'), S.x_mm = []; end
    if ~isfield(S, 'z_mm'), S.z_mm = []; end
    if xor(isempty(S.x_mm), isempty(S.z_mm))
        error('%s: give both x_mm and z_mm, or neither', name);
    end
    if ~isempty(S.x_mm)
        if numel(S.x_mm) ~= size(A, 2) || numel(S.z_mm) ~= size(A, 1)
            error('%s: x_mm must have %d values and z_mm %d values', ...
                name, size(A, 2), size(A, 1));
        end
        S.x_mm = S.x_mm(:)'; S.z_mm = S.z_mm(:)';
    end

    % optional acquisition values: warn if they disagree with the config
    chk = {'prf_Hz', cfg.prf; 'c_m_s', cfg.c0; 'f0_Hz', cfg.f0MHz*1e6};
    for k = 1:size(chk, 1)
        if isfield(S, chk{k,1}) && abs(S.(chk{k,1}) - chk{k,2}) > 1e-6*chk{k,2}
            warning('%s: %s = %g differs from the config (%g)', ...
                name, chk{k,1}, S.(chk{k,1}), chk{k,2});
        end
    end
end
