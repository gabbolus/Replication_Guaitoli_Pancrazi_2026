%% solve the dynamic equilibrium, given the initial condition, future expectations, and same-period eq conditions
function Moments = solve_dynamic_eq_transfer_full(Parameters, Initial_conditions, w_s, neduc,Nage,equal_educ)
    dist_cycle = 1;
    
    alpha_s = Parameters.alpha_s;
    g_s = Parameters.g_s;
    A_s = Parameters.A_s;
    kappa_s = Parameters.kappa_s;
    kappa_s = permute(repmat(kappa_s,1,1,Nage), [1 3 2]);
    b = Parameters.b;
    theta = Parameters.theta;
    N = permute(repmat(Parameters.N,1,1,neduc),[3 1 2]);

    ttau = Parameters.ttau;
    tau = Parameters.tau;

    rho = Initial_conditions.rho;
    relative_exp = Initial_conditions.relative_exp;

    % derive the minimum parameters
    alpha_L = repmat(alpha_s(3,:,:),neduc,1,1);
    g_L = repmat(g_s(3,:,:),neduc,1,1);
    A_L = repmat(A_s(3,:),neduc,1);
    ttau_L = repmat(ttau(3,:,:),neduc,1,1);

    rho_growth = repmat(rho(:,1,:),1,Nage,1)./rho - 1;
    rho_growth_L = repmat(rho_growth(3,:,:), neduc,1,1);
    n_growth = repmat(Parameters.N(1,:),Nage,1)./Parameters.N - 1;
    n_growth = permute(repmat(n_growth,1,1,neduc),[3 1 2]);

    ttau_old = ttau;

    while(dist_cycle>1e-09)
        w_s_old = w_s;
        ttau = tau./(permute(repmat(w_s,1,1,Nage), [1 3 2]));
        idx = ttau >= g_s + 1;
        ttau(idx) = g_s(idx) + 1 - 0.02;
        ttau = min(ttau,ttau_old);
        ttau_L = repmat(ttau(3,:,:),neduc,1,1);
        
        % occupation rates
        l_s = (permute(repmat(w_s,1,1,Nage), [1 3 2]).*(1+g_s-ttau)./kappa_s.*(1+b).*alpha_s).^(1/b);
        
        % education rates of the young
        rho_ratio = (squeeze(kappa_s(:,1,:))).^(-theta) .* (A_s./A_L).^(theta-1) .* (relative_exp.^((1+b*theta)/(1+b)) ) ...
                    ./ squeeze( ...
                    (  sum((1+g_s).*(1+g_s-ttau).^(1/b) .* (alpha_s).^(1/b) ./ (1+rho_growth) ./ (1+n_growth),2) ) ./ ...
                    ( sum((1+g_L).*(1+g_L-ttau_L).^(1/b) .* (alpha_L).^(1/b) ./ (1+rho_growth_L) ./ (1+n_growth),2)) ...
                    );

        rho(:,1,:) = rho_ratio./repmat(sum(rho_ratio,1),neduc,1);

        if(nargin==6)
            if(equal_educ==1)
                rho(:,1,:) = rho(:,2,:);
            end
        end

        % labour supply
        L_s = squeeze(sum((1+g_s).*N.*l_s.*rho,2));
        L_L = repmat(L_s(3,:,:),neduc,1,1);

        % wages
        w_s_w_L = ((A_s./A_L).^(1-1./theta)) .* (L_s./L_L).^(-1/theta);

        w_L = repmat(sum(A_s.*(L_s).^(1-1/theta),1),neduc,1).^(theta/(theta-1)-1).*A_L.*(L_L).^(1-1/theta-1);
        w_s = w_s_w_L.*w_L;

        dist_cycle = sum(abs(w_s-w_s_old),'all');
        w_s = w_s*0.2 + w_s_old*0.8;
        rho_growth = repmat(rho(:,1,:),1,Nage,1)./rho - 1;
        rho_growth_L = repmat(rho_growth(3,:,:), neduc,1,1);
    end

    
    Moments.w_s = w_s;
    Moments.L_s = L_s;
    Moments.rho_s = rho;
    Moments.l_s = l_s;
    Moments.ttau = ttau;

end

