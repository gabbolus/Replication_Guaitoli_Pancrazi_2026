%% solve the dynamic equilibrium, given the initial condition, future expectations, and same-period eq conditions
function Moments = solve_dynamic_partial_eq_full(Parameters, Initial_conditions, w_s, neduc,Nage,equal_educ)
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

        % occupation rates
        l_s = (permute(repmat(w_s,1,1,Nage), [1 3 2]).*(1+g_s-ttau)./kappa_s.*(1+b).*alpha_s).^(1/b);

        % labour supply
        L_s = squeeze(sum((1+g_s).*N.*l_s.*rho,2));
        L_L = repmat(L_s(3,:,:),neduc,1,1);
        
        % education rates of the young, not accounting for GE effects
        %rho_ratio = (kappa_s).^(-1) .* w_s./w_L .* (L_s./L_L).^(-b) .*  ( (alpha_y_s.^(1/b) + ((1+g_s).^(1+1/b) .* alpha_o_s.^(1/b))./((1+n_growth).*(1+rho_growth)) ) ./ (alpha_y_L.^(1/b) + ((1+g_L).^(1/b+1) .* alpha_o_L.^(1/b))./((1+n_growth).*(1+rho_growth_L)) )  ).^(b);


        % rho_ratio = (kappa_s).^(-theta) .* (A_s./A_L).^(theta-1) .* (relative_exp.^((1+b*theta)/(1+b)) ) ...
        %     ./ ( (alpha_y_s.^(1/b) + ((1+g_s).^(1+1/b) .* alpha_o_s.^(1/b))./((1+n_growth).*(1+rho_growth)) ) ./ (alpha_y_L.^(1/b) + ((1+g_L).^(1/b+1) .* alpha_o_L.^(1/b))./((1+n_growth).*(1+rho_growth_L)) )  );

        %rho_y_s = rho_ratio./repmat(sum(rho_ratio,1),neduc,1);

    
    Moments.w_s = w_s;
    Moments.L_s = L_s;
    Moments.rho_s = rho;
    Moments.l_s = l_s;
    Moments.ttau = ttau;

end