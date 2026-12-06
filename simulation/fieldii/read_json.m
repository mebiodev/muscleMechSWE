function [jsonstruct] = read_json(jsonfile)
% Reads and decodes a JSON file into a MATLAB struct.

    fid = fopen(jsonfile);
    rawtext = fread(fid, '*char');
    fclose(fid);

    if ~isrow(rawtext)
        rawtext = rawtext';
    end

    jsonstruct = jsondecode(rawtext);
end
