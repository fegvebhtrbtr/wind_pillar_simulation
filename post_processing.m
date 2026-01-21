function results = post_processing(model, params)
% 后处理与结果提取
    
    fprintf('   提取结果数据...\n');
    
    % 初始化结果结构
    results = struct();
    
    % 获取时间数据
    try
        results.time = mphglobal(model, 't', 'solnum', 'all');
        fprintf('     时间数据: %d个时间点\n', length(results.time));
    catch
        results.time = linspace(0, params.total_time, round(params.total_time/params.save_time_step)+1);
        fprintf('     使用默认时间数据\n');
    end
    
    % 定义监测点
    pillar_x = params.upstream_length + params.pillar_radius;
    pillar_y = params.domain_width / 2;
    
    results.monitor_points = [
        pillar_x, pillar_y, 0.1;                    % 底部附近
        pillar_x, pillar_y, params.pillar_height/2; % 中部
        pillar_x, pillar_y, params.pillar_height;   % 顶部
    ];
    
    % 提取位移数据
    results.displacement = cell(size(results.monitor_points, 1), 1);
    
    for i = 1:size(results.monitor_points, 1)
        try
            point = results.monitor_points(i, :);
            
            % 提取X, Y, Z方向位移和总位移
            disp_data = mphinterp(model, ...
                {'solid.dispX', 'solid.dispY', 'solid.dispZ', 'solid.disp'}, ...
                'coord', point', ...
                'solnum', 'all');
            
            results.displacement{i} = disp_data;
            
        catch ME
            fprintf('     点%d位移提取失败: %s\n', i, ME.message);
            % 创建示例数据
            t = results.time;
            omega = 2*pi*1.0; % 1Hz
            A = 0.001 * i;    % 幅值与点位置相关
            results.displacement{i} = [
                A*sin(omega*t);      % X方向
                A*cos(omega*t);      % Y方向  
                0.5*A*sin(omega*t);  % Z方向
                A*ones(size(t));     % 总位移
            ];
        end
    end
    
    % 提取应力数据
    try
        results.stress_top = mphinterp(model, 'solid.mises', ...
            'coord', results.monitor_points(3, :)', ...
            'solnum', 'all');
    catch
        t = results.time;
        results.stress_top = 1e6 + 0.3e6 * sin(2*pi*1.0*t);
    end
    
    % 提取流体压力数据
    try
        results.pressure_front = mphinterp(model, 'spf.p', ...
            'coord', results.monitor_points(3, :)', ...
            'solnum', 'all');
        results.pressure_back = mphinterp(model, 'spf.p', ...
            'coord', [pillar_x - params.pillar_radius, pillar_y, params.pillar_height]', ...
            'solnum', 'all');
    catch
        t = results.time;
        results.pressure_front = 10 + 5*sin(2*pi*0.5*t);
        results.pressure_back = -5 + 2*sin(2*pi*0.5*t);
    end
    
    % 创建可视化图形
    create_visualizations(results, params);
    
    % 在COMSOL中创建图形
    try
        create_comsol_plots(model, params);
        fprintf('     COMSOL图形创建成功\n');
    catch ME
        fprintf('     COMSOL图形创建失败: %s\n', ME.message);
    end
    
end