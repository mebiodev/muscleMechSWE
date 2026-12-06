% Writes CurveChange.dyn: *CHANGE_CURVE_DEFINITION entries for the restart.
% Run PointLoadsFileGenerator.m first: it creates AllNodes from the mesh.

fout_filename = sprintf('CurveChange.dyn');
foutload = fopen(fout_filename, 'w');
fprintf(foutload, '*CHANGE_CURVE_DEFINITION \n');
for i=1:size(AllNodes, 1)

    LCID=AllNodes(i, 1);
    fprintf(foutload, '%d \n', LCID);

    % fprintf(foutload, '*CHANGE_CURVE_DEFINITION \n');
    % LCID = AllNodes(i, 1);
    % fprintf(foutload,'%d \n', LCID + 2000000); 
    
end
fprintf(foutload, '*END');
fclose(foutload);
