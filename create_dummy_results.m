function results = create_dummy_results(params)
% 创建示例结果（当求解失败时使用）
    
    fprintf('   创建示例结果用于演示...\n');
    
    results = struct();
    results.time = 0:0.1:params.total_time;
    t = results.time;
    
    % 定义监测点
    pillar_x = params.upstream_length + params.pillar_radius;
    pillar_y = params.domain_width / 2;
    
    results.monitor_points = [
        pillar_x, pillar_y, 0.1;
        pillar_x, pillar_y, params.pillar_height/2;
        pillar_x, pillar_y, params.pillar_height;
    ];
    
    % 创建示例位移数据（简谐振动）
    omega = 2*pi*1.2; % 1.2Hz振动
    A1 = 0.001; % 底部振幅
    A2 = 0.005; % 中部振幅
    A3 = 0.010; % 顶部振幅
    
    results.displacement = cell(3, 1);
    
    % 点1：底部
    results.displacement{1} = [
        A1*sin(omega*t);           % X方向
        A1*cos(omega*t)*0.5;       % Y方向
        0.1*A1*sin(omega*t*0.5);   % Z方向
        A1*ones(size(t));          % 总位移
    ];
    
    % 点2：中部
    results.displacement{2} = [
        A2*sin(omega*t);           % X方向
        A2*cos(omega*t)*0.7;       % Y方向
        0.2*A2*sin(omega*t*0.8);   % Z方向
        A2*ones(size(t));          % 总位移
    ];
    
    % 点3：顶部
    results.displacement{3} = [
        A3*sin(omega*t + 0.1);     % X方向
        A3*cos(omega*t + 0.1)*0.9; % Y方向
        0.3*A3*sin(omega*t*0.6);   % Z方向
        A3*ones(size(t));          % 总位移
    ];
    
    % 创建示例应力数据
    results.stress_top = 1.5e6 + 0.8e6*sin(omega*t + 0.2);
    
    % 创建示例压力数据
    results.pressure_front = 15 + 8*sin(omega*t*0.8);
    results.pressure_back = -8 + 4*sin(omega*t*0.8 + 0.5);
    
end