%% solve the dynamic equilibrium, given the initial condition, future expectations, and same-period eq conditions
function Moments = solve_dynamic_eq_transfer(Parameters, Initial_conditions, w_s, neduc,equal_educ)
    dist_cycle = 1;
    
    alpha_y_s = Parameters.alpha_y_s;
    alpha_o_s = Parameters.alpha_o_s;
    g_s = Parameters.g_s;
    A_s = Parameters.A_s;
    kappa_s = Parameters.kappa_s;
    b = Parameters.b;
    theta = Parameters.theta;
    N_o = Parameters.N_o;
    N_y = Parameters.N_y;

    ttau_y = Parameters.ttau_y;
    ttau_o = Parameters.ttau_o;

    tau_y = Parameters.tau_y;
    tau_o = Parameters.tau_o;

    rho_o_s = Initial_conditions.rho;
    rho_y_s = Initial_conditions.rhoy;
    relative_exp = Initial_conditions.relative_exp;

    % derive the minimum parameters
    alpha_y_L = repmat(alpha_y_s(3,:),neduc,1);
    alpha_o_L = repmat(alpha_o_s(3,:),neduc,1);
    g_L = repmat(g_s(3,:),neduc,1);
    A_L = repmat(A_s(3,:),neduc,1);
    ttau_y_L = repmat(ttau_y(3,:),neduc,1);
    ttau_o_L = repmat(ttau_o(3,:),neduc,1);

    rho_growth = rho_y_s./rho_o_s -1;
    rho_growth_L = repmat(rho_growth(3,:,:), neduc,1,1);
    n_growth = Parameters.N_y./Parameters.N_o - 1;

    while(dist_cycle>1e-09)
        w_s_old = w_s;
        ttau_y = tau_y./w_s;
        ttau_o = tau_o./w_s;
        
        % occupation rates
        l_o_s = (w_s.*(1+g_s-ttau_o)./kappa_s.*(1+b).*alpha_o_s).^(1/b);
        l_y_s = (w_s.*(1-ttau_y)./kappa_s.*(1+b).*alpha_y_s).^(1/b);
        
        % education rates of the young
        rho_ratio = (kappa_s).^(-theta) .* (A_s./A_L).^(theta-1) .* (relative_exp.^((1+b*theta)/(1+b)) ) ...
            ./ ( ( (1-ttau_y).^(1/b) .* alpha_y_s.^(1/b) + ((1+g_s) .* (1+g_s-ttau_o).^(1/b) .* alpha_o_s.^(1/b) )./((1+n_growth).*(1+rho_growth)) ) ...
                           ./ ( (1-ttau_y_L).^(1/b) .* alpha_y_L.^(1/b) + ((1+g_L) .* (1+g_L-ttau_o_L).^(1/b) .* alpha_o_L.^(1/b))./((1+n_growth).*(1+rho_growth_L)) )  );

        rho_y_s = rho_ratio./repmat(sum(rho_ratio,1),neduc,1);
        if(nargin==5)
            if(equal_educ==1)
                rho_y_s = rho_o_s;
            end
        end

        % labour supply
        L_s = (1+g_s).*N_o.*l_o_s.*rho_o_s + N_y.* l_y_s .* rho_y_s;
        L_L = repmat(L_s(3,:,:),neduc,1,1);

        % wages
        w_s_w_L = ((A_s./A_L).^(1-1./theta)) .* (L_s./L_L).^(-1/theta);

        w_L = repmat(sum(A_s.*(L_s).^(1-1/theta),1),neduc,1,1).^(theta/(theta-1)-1).*A_L.*(L_L).^(1-1/theta-1);
        %w_L = exp((log(repmat(sum(A_s.*(L_s).^(1-1/theta),1),neduc,1,1)) - (1-1/theta).*log(repmat(sum(w_s_w_L.*L_s,1),neduc,1,1)))./(1-1/theta));
        w_s = w_s_w_L.*w_L;

        dist_cycle = sum(abs(w_s-w_s_old),'all');
        w_s = w_s./2 + w_s_old./2;
        rho_growth = rho_y_s./rho_o_s - 1;
        rho_growth_L = repmat(rho_growth(3,:,:), neduc,1,1);
    end

    
    Moments.w_s = w_s;
    Moments.L_s = L_s;
    Moments.rho_y_s = rho_y_s;
    Moments.rho_o_s = rho_o_s;
    Moments.l_y_s = l_y_s;
    Moments.l_o_s = l_o_s;
    Moments.ttau_y = ttau_y;
    Moments.ttau_o = ttau_o;

end

