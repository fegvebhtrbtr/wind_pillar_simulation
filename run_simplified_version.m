function run_simplified_version()
% 运行简化版本的流固耦合模拟
    
    fprintf('\n==================================================\n');
    fprintf('运行简化版本的风-柱流固耦合模拟\n');
    fprintf('开始时间: %s\n', datestr(now));
    fprintf('==================================================\n\n');
    
    %% 简化参数
    params.pillar_height = 5.0;     % 柱高 [m]
    params.pillar_radius = 0.2;     % 柱半径 [m]
    params.wind_speed = 10.0;       % 风速 [m/s]
    params.total_time = 2.0;        % 模拟时间 [s]
    params.time_step = 0.1;         % 时间步长 [s]
    
    fprintf('简化参数:\n');
    fprintf('  柱高: %.1f m\n', params.pillar_height);
    fprintf('  柱半径: %.1f m\n', params.pillar_radius);
    fprintf('  风速: %.1f m/s\n', params.wind_speed);
    fprintf('  模拟时间: %.1f s\n', params.total_time);
    
    %% 创建简化模型
    try
        model = mphcreate('Simplified_Pillar');
        
        % 创建几何
        model.geom.create('geom1', 3);
        model.geom('geom1').create('cyl1', 'Cylinder');
        model.geom('geom1').feature('cyl1').set('r', params.pillar_radius);
        model.geom('geom1').feature('cyl1').set('h', params.pillar_height);
        model.geom('geom1').run;
        
        fprintf('  几何创建成功\n');
        
        % 显示几何
        mphgeom(model);
        
        % 保存简化模型
        mphsave(model, 'simplified_pillar_model.mph');
        fprintf('  简化模型已保存: simplified_pillar_model.mph\n');
        
    catch ME
        fprintf('  简化模型创建失败: %s\n', ME.message);
    end
    
    fprintf('\n==================================================\n');
    fprintf('简化版本完成\n');
    fprintf('结束时间: %s\n', datestr(now));
    fprintf('==================================================\n');
    
end