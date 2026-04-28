function mpc = convert_ieee39_info_to_mpc(info)

    mpc.version = '2';
    if isfield(info, 'sbase'), mpc.baseMVA = info.sbase;
    elseif isfield(info, 'baseMVA'), mpc.baseMVA = info.baseMVA;
    else, error('No system base found (sbase/baseMVA).'); end

   
    BUS = info.bus;
    nb  = size(BUS,1);
    BUS_I=1; TYPE=2; VM=3; VA=4; BASE_KV=5;
    bus_i   = BUS(:,BUS_I);
    typ_raw = BUS(:,TYPE);
    bus_type = zeros(nb,1);              
    bus_type(typ_raw==0) = 1;            
    bus_type(typ_raw==1) = 2;            
    bus_type(typ_raw==3) = 3;            

   
    PD = zeros(nb,1); QD = zeros(nb,1);
    if isfield(info,'load') && ~isempty(info.load)
        L = info.load; L_BUS=1; L_PD=4; L_QD=5;
        pd = accumarray(L(:,L_BUS), L(:,L_PD), [max(bus_i) 1], @sum, 0);
        qd = accumarray(L(:,L_BUS), L(:,L_QD), [max(bus_i) 1], @sum, 0);
        PD(1:numel(pd)) = pd;  QD(1:numel(qd)) = qd;
    end

   
    GS = zeros(nb,1); BS = zeros(nb,1);
    if isfield(info,'shunt') && ~isempty(info.shunt)
        S = info.shunt; SH_BUS=1; SH_G=3; SH_B=4;
        gs = accumarray(S(:,SH_BUS), S(:,SH_G), [max(bus_i) 1], @sum, 0);
        bs = accumarray(S(:,SH_BUS), S(:,SH_B), [max(bus_i) 1], @sum, 0);
        GS(1:numel(gs)) = gs;  BS(1:numel(bs)) = bs;
    end

    AREA = ones(nb,1);
    VMpu = BUS(:,VM); VAdeg = BUS(:,VA); BKv = BUS(:,BASE_KV);
    ZONE = ones(nb,1); VMAX = 1.06*ones(nb,1); VMIN = 0.94*ones(nb,1);

    mpc.bus = [bus_i bus_type PD QD GS BS AREA VMpu VAdeg BKv ZONE VMAX VMIN];

  
    G = info.gen; ng = size(G,1);
    G_BUS=1; G_PMAX=3; G_PG0=4; G_QG0=5;
    VG=ones(ng,1); MBASE=mpc.baseMVA*ones(ng,1); GENSTAT=ones(ng,1);
    PMAX = G(:,G_PMAX); PMIN = zeros(ng,1);
    QMAX    =  999*ones(ng,1);
    QMIN    = -999*ones(ng,1);

    mpc.gen = [G(:,G_BUS) G(:,G_PG0) G(:,G_QG0) QMAX QMIN VG MBASE GENSTAT PMAX PMIN];
    if size(mpc.gen,2) < 21, mpc.gen(:,end+1:21) = 0; end

    B = info.branch;
    F=1; T=2; R=4; X=5; Bsh=6; RATE=7; RATIO=8; ANG=9;
    RATEA = zeros(size(B,1),1);
    RATEB = zeros(size(B,1),1);
    RATEC = zeros(size(B,1),1);
    RATIOv = B(:,RATIO); ANGv = B(:,ANG);
    STATUS=ones(size(B,1),1); ANGMIN=-360*ones(size(B,1),1); ANGMAX=360*ones(size(B,1),1);

    mpc.branch = [B(:,F) B(:,T) B(:,R) B(:,X) B(:,Bsh) RATEA RATEB RATEC RATIOv ANGv STATUS ANGMIN ANGMAX];

    
    if ~isfield(mpc,'gencost') || isempty(mpc.gencost)
        mpc.gencost = [2*ones(ng,1) zeros(ng,1) zeros(ng,1) 2*ones(ng,1) zeros(ng,1) 10*ones(ng,1) zeros(ng,1)];
    end
end
