function [Nodeout] = ReadNodeout(fid)
% Parses an LS-DYNA nodout ASCII file into a numeric matrix, one row per
% (time, node) record: column 1 = time, columns 2+ = the per-node fields
% (node id, displacement, velocity and acceleration components, coordinates).
% Column layout: [time, nodeID, disp xyz, vel xyz, accl xyz, coord xyz].

    Nodeout = {};
    time = -1;
    Source = {};
    while ~feof(fid)
        Source{end+1, 1} = fgets(fid); %#ok<AGROW>
    end
    fclose(fid);

    for i = 1:size(Source, 1)
        if contains(Source{i,1}, 'at time')
            time = str2double(regexpi(Source{i,1}, '(?<=at time\s*)[+-]?\d+\.?\d*([eE][+-]?\d+)?', 'match'));
            continue
        end
        if time >= 0
            x = cell2mat(textscan(Source{i,1}, repmat('%f',1), ...
                'delimiter', ' ', 'headerlines', 0, 'multipledelimsasone', 1))';
            if ~isempty(x)
                Nodeout{end+1,1} = [time, x]; %#ok<AGROW>
            end
        end
    end

    deleteIndices = false(1, numel(Nodeout));
    for i = 1:numel(Nodeout)
        if isequal(size(Nodeout{i}, 2), 11)
            deleteIndices(i) = true;
        end
    end
    Nodeout(deleteIndices) = [];

    Nodeout = cell2mat(Nodeout);
end
