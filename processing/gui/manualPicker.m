function fig = manualPicker(Data, cfg, WV)
% Interactive ToF editor over every (trial, angle), using the point-list model:
% each pick is a (pos, tof) point with an active flag; Add places a point,
% Brush deactivates selected points, Reset re-detects, Undo restores. Fits and
% title come entirely from refreshToFView. State lives in guidata(fig).

    % Build the (trial, angle) task list. 90 deg probe trials carry meaningful data
    % only at tilt 0 (the SH speed across fibres), so include just that one map for
    % them; 0 deg trials get the full tilt sweep.
    tasks = zeros(0,2);
    for i = 1:numel(Data)
        if strcmp(Data(i).probeAngle, '90')
            [~, a0] = min(abs(Data(i).angles));      % tilt-0 index only
            tasks(end+1,:) = [i a0];                 %#ok<AGROW>
        else
            for a = 1:numel(Data(i).angles)
                tasks(end+1,:) = [i a];              %#ok<AGROW>
            end
        end
    end
    if isempty(tasks), error('nothing to do'); end

    fig = figure('Name','Manual ToF picker','NumberTitle','off', ...
                 'Position',[550 300 900 620],'MenuBar','none');

    S.Data = Data; S.cfg = cfg; S.WV = WV;
    S.tasks = tasks; S.iTask = 1;
    S.RelThresh = cfg.RelThresh; S.Robust = cfg.Robust;
    S.Handle.Axes = axes(fig, 'Units','normalized','Position',[0.09 0.20 0.86 0.70]);
    S.h = struct('ptsActive',gobjects(1),'ptsReject',gobjects(1), ...
                 'fitUp',gobjects(1),'fitDown',gobjects(1));
    S.undo = [];

    uicontrol(fig,'Style','pushbutton','String','Add Point','FontWeight','bold', ...
        'Position',[ 20 10 90 25],'Callback',@(s,e) onToFAddPoint(fig));
    uicontrol(fig,'Style','pushbutton','String','Undo','FontWeight','bold', ...
        'Position',[115 10 70 25],'Callback',@(s,e) onToFUndo(fig));
    uicontrol(fig,'Style','pushbutton','String','Reset','FontWeight','bold', ...
        'Position',[190 10 70 25],'Callback',@(s,e) onToFReset(fig));
    uicontrol(fig,'Style','pushbutton','String','<< Prev','FontWeight','bold', ...
        'Position',[300 10 70 25],'Callback',@(s,e) stepTask(fig,-1));
    uicontrol(fig,'Style','pushbutton','String','Next >>','FontWeight','bold', ...
        'Position',[375 10 70 25],'Callback',@(s,e) stepTask(fig,+1));
    uicontrol(fig,'Style','pushbutton','String','Commit','FontWeight','bold', ...
        'Position',[470 10 70 25],'Callback',@(s,e) commitTask(fig));
    uicontrol(fig,'Style','pushbutton','String','Save','FontWeight','bold', ...
        'Position',[545 10 70 25],'Callback',@(s,e) saveTask(fig));

    guidata(fig, S);
    loadTask(fig);          % detect + draw the first map

    uiwait(fig);
end
