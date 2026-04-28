
clear; clc;


load('MLC_24bus_case.mat');
mpc_base = mpc;


load('status_matrix.mat');
Status = status_matrix;


load('GeneratedHourlyLoads_IEEE24.mat');
mult = mult / max(mult);  
fprintf('Multiplier: max=%f min=%f\n', max(mult), min(mult));


nBranch   = sum(mpc_base.branch(:,11) >= 0);
nGen_phys = size(mpc_base.gen, 1);
fprintf('Branches: %d  Generators: %d\n', nBranch, nGen_phys);


fprintf('Starting simulation...\n');
LCbus = run_mlc_loop(mpc_base, mult, Status, nBranch, nGen_phys);


LCtotal = sum(LCbus, 1)';
EENS = sum(LCtotal);
LOLP = sum(LCtotal > 0) / 8760;
LOLH = sum(LCtotal > 0);


fprintf('\n=== RESULTS ===\n');
fprintf('EENS = %.4f MWh\n', EENS);
fprintf('LOLP = %.6f\n', LOLP);
fprintf('LOLH = %d hours\n', LOLH);

save('IEEE24_EENS_NEW_RESULTS.mat', 'LCbus', 'LCtotal', 'EENS', 'LOLP', 'LOLH', 'mult');
writematrix(LCbus, 'LoadCurtailment_NEW.xlsx');
fprintf('Results saved.\n');
