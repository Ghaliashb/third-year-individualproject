function Results = run_mlc_loop(mpc_base, mult, Status, nBranch, nGen_phys)

mult = mult / max(mult);   
fprintf('Multiplier normalized. Max=%.4f Min=%.4f\n', max(mult), min(mult));


define_constants;

nHours = size(Status,2);
nBus = 24;

Results = zeros(nBus,nHours);

idxLoad = find(mpc_base.gen(:, PMIN) < 0);

basePMIN = mpc_base.gen(idxLoad, PMIN);
baseQMIN = mpc_base.gen(idxLoad, QMIN);
baseQMAX = mpc_base.gen(idxLoad, QMAX);

mpopt = mpoption('verbose',0,'out.all',0);

for t = 1:nHours

    mpc = mpc_base;

   
    mpc.gen(idxLoad, PMIN) = basePMIN * mult(t);
    mpc.gen(idxLoad, QMIN) = baseQMIN * mult(t);
    mpc.gen(idxLoad, QMAX) = baseQMAX * mult(t);

    mpc.gen(idxLoad, PG) = 0;
    mpc.gen(idxLoad, QG) = 0;

    
    br_state  = Status(1:nBranch, t);
    gen_state = Status(nBranch+1 : nBranch+nGen_phys, t);

    off_br = find(br_state == 0);
    off_g  = find(gen_state == 0);

    if ~isempty(off_br)
        mpc.branch(off_br, BR_STATUS) = 0;
    end

    if ~isempty(off_g)
        mpc.gen(off_g, GEN_STATUS) = 0;
        mpc.gen(off_g, PMIN) = 0;
        mpc.gen(off_g, PMAX) = 0;
        mpc.gen(off_g, QMIN) = 0;
        mpc.gen(off_g, QMAX) = 0;
    end

    % VOLL penalty
    idxLoad_mpc = find(mpc.gen(:, PMIN) < 0);

    VOLL = 10000;
    ncol = size(mpc.gencost,2);
    newrow = zeros(1,ncol);
    newrow(1:6) = [2 0 0 2 VOLL 0];

    mpc.gencost(idxLoad_mpc,:) = repmat(newrow, numel(idxLoad_mpc), 1);

  
    r = runopf(mpc, mpopt);

    if r.success
        idxLoad_r = find(r.gen(:, PMIN) < 0);

        LCrow = r.gen(idxLoad_r, PG) - r.gen(idxLoad_r, PMIN);

        Results(:,t) = accumarray( ...
            r.gen(idxLoad_r, GEN_BUS), ...
            LCrow, ...
            [nBus 1], ...
            @sum, ...
            0);
    end

    if mod(t,500)==0
        fprintf('   Hour %d / %d complete\n', t, nHours);
    end
end

end
