function convert_template(inFile, outFile)
% Template: convert one acquisition from your system to the muscleMechSWE trial
% format. Fill in the marked lines, then list the output files in a trial
% list CSV (see README, "Experimental processing: your own data").
%
%   convert_template('my_acquisition.ext', 'trial01.mat')
%
% Required (one of):
%   IQ   complex IQ data,                  depth x lateral x pushes x time
%   vel  axial particle velocity (m/s),    depth x lateral x pushes x time
%        sign: the push direction positive, so the shear wave peak is a maximum
% Recommended:
%   x_mm, z_mm   lateral and axial pixel centres, mm (z = depth, positive)
%   prf_Hz       tracking frame rate, Hz
%   f0_Hz        centre frequency, Hz (IQ only)
%   c_m_s        sound speed, m/s
%
% The push focus must be on the lateral position x = 0 (centre of the grid);
% give its depth in the trial list (focus_z_mm).

    % ---- 1. read your data ---------------------------------------------
    raw = load(inFile);            %#ok<NASGU>  <-- replace with your reader

    % ---- 2. arrange it as depth x lateral x pushes x time --------------
    % IQ  = ...;                   % complex
    % vel = ...;                   % or particle velocity, m/s

    % ---- 3. pixel grid and acquisition settings ------------------------
    % x_mm   = ...;                % 1 x lateral
    % z_mm   = ...;                % 1 x depth
    % prf_Hz = 10e3;
    % f0_Hz  = 5.2e6;
    % c_m_s  = 1540;

    error('convert_template: fill in steps 1-3 first');

    % ---- 4. save (keep the variable names) ----------------------------- %#ok<UNRCH>
    save(outFile, 'IQ', 'x_mm', 'z_mm', 'prf_Hz', 'f0_Hz', 'c_m_s', '-v7.3');
    % save(outFile, 'vel', 'x_mm', 'z_mm', 'prf_Hz', 'c_m_s', '-v7.3');
end
