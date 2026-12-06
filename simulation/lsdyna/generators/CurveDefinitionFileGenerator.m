% Writes CurveDefinition.dyn: one load curve per node (breakpoints at 0, 189
% and 190 us; the amplitudes are written later by makeLoads3D / makeLoadsGaussian3D).
% Run PointLoadsFileGenerator.m first: it creates AllNodes from the mesh.
% The layout matches the file as saved by LS-PrePost (two $# comment lines per
% curve), because makeLoads3D / makeLoadsGaussian3D write the push force into
% the 4th and 5th lines after each 'LoadingCurve' title.

fout_filename = sprintf('CurveDefinition.dyn');
foutload = fopen(fout_filename, 'w');
for i=1:size(AllNodes, 1)

    
    fprintf(foutload, '*DEFINE_CURVE_TITLE\n');
    LCID = AllNodes(i, 1);
    fprintf(foutload, 'LoadingCurve %d\n', LCID);
    fprintf(foutload, '$#    lcid      sidr       sfa       sfo      offa      offo    dattyp     lcint\n');
    fprintf(foutload, '%d,0, 1, 1, 0, 0, 0, 0 \n', LCID);
    fprintf(foutload, '$#                a1                  o1\n');
    fprintf(foutload, '%0.6e, %0.6e \n', 0.0, 0.0);
    fprintf(foutload, '%0.6e, %0.6e \n', 0.000189, 0.0);
    fprintf(foutload, '%0.6e, %0.6e \n', 0.000190, 0.0);
    fprintf(foutload, '%0.6e, %0.6e \n', 10, 0.0);

    % fprintf(foutload, '*DEFINE_CURVE_TITLE \n');
    % LCID = AllNodes(i, 1);
    % fprintf(foutload, 'LoadingCurve %d \n', LCID + 2000000);
    % fprintf(foutload, '%d, 0, 1, 1, 0, 0, 0, 0 \n', LCID + 2000000);
    % fprintf(foutload, '%0.6e, %0.6e \n', 0.0, 0.0);
    % fprintf(foutload, '%0.6e, %0.6e \n', 0.000189, 0.0);
    % fprintf(foutload, '%0.6e, %0.6e \n', 0.000190, 0.0);
    % fprintf(foutload, '%0.6e, %0.6e \n', 10, 0.0);
    
end
fprintf(foutload, '*END');
fclose(foutload);
