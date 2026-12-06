function [nodes, elem_solid, elem_shell, elem_beam] = getElemNodes(kFile)
% Parses an LS-DYNA k-file. Fast version: one file read, vectorized block
% parsing, no str2num/eval, no array growth.
% Based on a Python script by M. Palmeri (Acoustic Radiation Force FEM Tools,
% https://github.com/mlp6/fem).

    if ~endsWith(kFile, '.k'), kFile = [kFile '.k']; end

    % Read the entire file as a cell array of lines (one pass)
    fid   = fopen(kFile, 'r');
    C     = textscan(fid, '%s', 'Delimiter', '\n', 'Whitespace', '');
    fclose(fid);
    lines = C{1};

    % Locate every keyword line
    isKw = startsWith(lines, '*');
    kwIdx = find(isKw);

    nodes = []; elem_solid = []; elem_shell = []; elem_beam = [];

    for k = 1:numel(kwIdx)
        i0 = kwIdx(k);
        kw = lines{i0};

        % Block runs from the line after the keyword to the next keyword
        if k < numel(kwIdx), i1 = kwIdx(k+1) - 1; else, i1 = numel(lines); end
        block = lines(i0+1 : i1);

        % Drop comment lines and blanks
        block = block(~startsWith(block, '$') & ~cellfun(@isempty, strtrim(block)));
        if isempty(block), continue; end

        if     startsWith(kw, '*NODE'),          nodes      = [nodes;      parseBlock(block)]; %#ok<AGROW>
        elseif startsWith(kw, '*ELEMENT_SOLID'), elem_solid = [elem_solid; parseBlock(block)]; %#ok<AGROW>
        elseif startsWith(kw, '*ELEMENT_SHELL'), elem_shell = [elem_shell; parseBlock(block)]; %#ok<AGROW>
        elseif startsWith(kw, '*ELEMENT_BEAM'),  elem_beam  = [elem_beam;  parseBlock(block)]; %#ok<AGROW>
        end
    end
end


function M = parseBlock(block)
% Parse a cell array of numeric lines into a matrix, in one shot.
    txt = strjoin(block, newline);
    C   = textscan(txt, '', 'CollectOutput', true);   % auto-detect columns
    M   = C{1};
end
