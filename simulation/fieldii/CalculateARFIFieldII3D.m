function intensity = CalculateARFIFieldII3D(FIELD_PARAMS, FP, ROLNodes, SimulationDir)
% Paper: Sec. III.E.3 (Field II intensity of the 9L-D push at the FE nodes).
% Computes Field II sum(p^2) intensity at each ROL node's (x,y,z) position

    FieldPoints = ROLNodes(:, [3  2 4]); % Swap x and y for consistency between current FE and Field II
    FieldFP = FP([2 1 3]);

    field_init(-1);
    set_field('c',  FIELD_PARAMS.sound_speed_m_s);
    set_field('fs', FIELD_PARAMS.sampling_freq_Hz);


    % If the focal point (FieldFP) and F number (FNUM) are provided, this can be
    % used to find the active aperture. In this case FNUM should be
    % provided
    % dcalc = FieldFP / FNUM;
    % pitch = FIELD_PARAMS.width + FIELD_PARAMS.kerf;
    % dmax  = FIELD_PARAMS.num_elements * pitch;
    % 
    % if dcalc > dmax
    %     num_elements = FIELD_PARAMS.num_elements;
    % else
    %     num_elements = round(dcalc / pitch);
    % end

    % For the simulated push, all elements are active
    num_elements = FIELD_PARAMS.num_elements;

    pitch       = FIELD_PARAMS.width + FIELD_PARAMS.kerf;
    FNUM = FieldFP(3) / (num_elements * pitch);   % focus depth / active aperture


    switch FIELD_PARAMS.transducer_type
        case 'focused_multirow'
            Th = xdc_focused_multirow(num_elements, FIELD_PARAMS.width, ...
                FIELD_PARAMS.noElementsY, FIELD_PARAMS.height, ...
                FIELD_PARAMS.kerf, FIELD_PARAMS.kerf, FIELD_PARAMS.Rfocus, ...
                FIELD_PARAMS.noSubX, FIELD_PARAMS.noSubY, FieldFP');
        case 'focused_array'
            Th = xdc_focused_array(FIELD_PARAMS.num_elements, FIELD_PARAMS.width, ...
                FIELD_PARAMS.height, FIELD_PARAMS.kerf, FIELD_PARAMS.Rfocus, ...
                FIELD_PARAMS.noSubX, FIELD_PARAMS.noSubY, FieldFP');
        otherwise
            error('Specified probe type not explicitly handled.')
    end

    switch FIELD_PARAMS.impulse
        case 'gaussian'
            Fc  = FIELD_PARAMS.freq_MHz * 1e6;
            fBW = FIELD_PARAMS.fractionalBandwidth;
            tc  = gauspuls('cutoff', Fc, fBW, -6, -40);
            t   = -tc:1/FIELD_PARAMS.sampling_freq_Hz:tc;
            impulseResponse = gauspuls(t, Fc, fBW);
        case 'exp'
            error(['impulse = ''exp'' needs formatExpImpResp from the FEM tools of ' ...
                   'M. Palmeri (not included); use ''gaussian'' (field_params.json).']);
        otherwise
            error('Specified impulse response type not recognized.')
    end

    xdc_impulse(Th, impulseResponse);
    xdc_center_focus(Th, FIELD_PARAMS.center_focus_m');

    exciteFreq = FIELD_PARAMS.freq_MHz * 1e6;
    ncyc = FIELD_PARAMS.pushCycles; % match your actual push-sequence cycle count
    texcite = 0:1/FIELD_PARAMS.sampling_freq_Hz:ncyc/exciteFreq;
    excitationPulse = sin(2*pi*exciteFreq*texcite);
    xdc_excitation(Th, excitationPulse);

    Freq_att = FIELD_PARAMS.alpha_dB_cm_MHz * 100/1e6;
    att_f0 = exciteFreq;
    att = Freq_att * att_f0;
    set_field('att', att);
    set_field('Freq_att', Freq_att);
    set_field('att_f0', att_f0);
    set_field('use_att', 1);

    numNodes = size(FieldPoints, 1);
    if FIELD_PARAMS.lownslow
        intensity = zeros(1, numNodes);
        for i = 1:numNodes
            pressure = calc_hp(Th, FieldPoints(i,:));
            intensity(i) = sum(pressure.*pressure);
        end
    else
        pressure = calc_hp(Th, FieldPoints);
        intensity = sum(pressure.*pressure, 1);
    end

    intensity = single(intensity);
    field_end;

    dynaImat = sprintf('%s/dyna-I3D-f%.2f-F%.1f-FD%.3f-a%.2f.mat', ...
        SimulationDir, FIELD_PARAMS.freq_MHz, FNUM, ...
        FieldFP(3), FIELD_PARAMS.alpha_dB_cm_MHz);
    save(dynaImat, 'intensity', 'FieldPoints', 'FIELD_PARAMS');
end
