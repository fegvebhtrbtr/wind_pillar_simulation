function model = setup_boundary_conditions(model, params)
% 设置边界条件
    
    % 流体边界条件
    % 入口：风剖面（对数律）
    model.physics('spf').feature.create('inlet1', 'Inlet', 2);
    model.physics('spf').feature('inlet1').selection.set([2]); % 入口面
    
    % 创建风剖面函数（对数律）
    model.func.create('windProfile', 'Analytic');
    model.func('windProfile').set('funcname', 'U_inlet');
    
    % 使用对数风剖面：U(z) = (u_star/kappa) * ln(z/z0)
    % 简化：U(z) = U_ref * (z/z_ref)^alpha
    U_ref = params.wind_speed;
    z_ref = params.wind_ref_height;
    alpha = params.wind_profile_exponent;
    
    wind_expr = sprintf('%f*(z/%f)^%f', U_ref, z_ref, alpha);
    model.func('windProfile').set('expr', wind_expr);
    model.func('windProfile').set('args', 'z');
    model.func('windProfile').set('argunit', 'm');
    
    % 设置入口速度
    model.physics('spf').feature('inlet1').set('Velocity', 'userdef');
    model.physics('spf').feature('inlet1').set('u0', 'U_inlet(z)');
    model.physics('spf').feature('inlet1').set('v0', '0');
    model.physics('spf').feature('inlet1').set('w0', '0');
    
    % 出口：压力出口
    model.physics('spf').feature.create('outlet1', 'Outlet', 2);
    model.physics('spf').feature('outlet1').selection.set([3]); % 出口面
    model.physics('spf').feature('outlet1').set('p0', '0');
    
    % 壁面条件
    model.physics('spf').feature.create('wall1', 'Wall', 2);
    model.physics('spf').feature('wall1').selection.set([4, 5, 6]); % 侧面、顶部、底部
    model.physics('spf').feature('wall1').set('BoundaryCondition', 'No slip');
    
    % 柱子表面（流固耦合边界自动处理）
    
    % 固体边界条件
    % 柱子底部固定约束
    model.physics('solid').feature.create('fix1', 'FixedConstraint', 2);
    model.physics('solid').feature('fix1').selection.set([7]); % 柱子底部
    
    % 初始条件：零位移和零速度
    model.physics('solid').feature.create('init1', 'InitialValues', 2);
    model.physics('solid').feature('init1').set('u', {'0' '0' '0'});
    model.physics('solid').feature('init1').set('ut', {'0' '0' '0'});
    
end