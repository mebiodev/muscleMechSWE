function test_inversion()
% Unit test of the inversion (fitGTphi, fitZeta): recover known GT, Phi and
% zeta from group speeds generated with the analytical model (Eqs. 6-9) plus
% 1% noise. This checks the code, not the physics: run_fe_example.m on the FE
% example data is the end-to-end check.

    GT = 2000; phi = 8; zeta = 8; rho = 1000;      % FE ground truth of the paper
    rng(0);
    noise = 0.01;
    ray   = 5:5:35;                                % SV ray angles, deg (positive side)

    sh0  = sqrt(GT*(1+phi)/rho) * (1 + noise*randn(1, 20));   % SH along the fibers
    sh90 = sqrt(GT/rho)         * (1 + noise*randn(1, 20));   % SH across the fibers
    sv   = cell(1, numel(ray));
    for k = 1:numel(ray)
        v = svGroupAtRay(deg2rad(ray(k)), GT, phi, zeta, rho);
        sv{k} = v * (1 + noise*randn(1, 10));
    end

    [GTe, phie]   = fitGTphi(sh0, sh90, rho, []);
    [zetae, ~, nrmse] = fitZeta(GTe, phie, ray, sv, rho, [1 20]);

    fprintf('            truth   recovered\n');
    fprintf('GT (Pa)  %8.0f   %8.0f\n', GT, GTe);
    fprintf('Phi      %8.2f   %8.2f\n', phi, phie);
    fprintf('zeta     %8.2f   %8.2f   (NRMSE %.3f)\n', zeta, zetae, nrmse);

    assert(abs(GTe/GT - 1)     < 0.03, 'GT not recovered');
    assert(abs(phie/phi - 1)   < 0.05, 'Phi not recovered');
    assert(abs(zetae/zeta - 1) < 0.10, 'zeta not recovered');
    % joint fit of Phi and zeta (cfg.fitProcedure = 'joint'), GT fixed
    [phij, zetaj] = fitPhiZeta(GTe, sh0, ray, sv, rho, [0 20], [1 20], phie, zetae);
    fprintf('joint fit: Phi %.2f, zeta %.2f\n', phij, zetaj);
    assert(abs(phij/phi - 1) < 0.05 && abs(zetaj/zeta - 1) < 0.10, 'joint fit: Phi/zeta not recovered');
    a = deg2rad(20);                              % SV model symmetric in the ray angle
    assert(abs(svGroupAtRay(-a, GT, phi, zeta, rho) - svGroupAtRay(a, GT, phi, zeta, rho)) < 1e-9, ...
           'SV group speed not symmetric in the ray angle');
    fprintf('test_inversion: passed\n');
end
