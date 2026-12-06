function onToFAddPoint(fig)
% Arm a one-shot crosshair click to add a manual max point.
    S = guidata(fig);
    if isfield(S, 'hBrush') && isvalid(S.hBrush)
        S.hBrush.Enable = 'off';
    end
    guidata(fig, S);
    set(fig, 'Pointer', 'crosshair');
    set(fig, 'WindowButtonDownFcn', @(src, evt) clickToAdd(fig));
end
