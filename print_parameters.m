function print_parameters(params)
% 打印模拟参数
    
    fprintf('   柱子参数:\n');
    fprintf('     - 高度: %.2f m\n', params.pillar_height);
    fprintf('     - 半径: %.2f m\n', params.pillar_radius);
    fprintf('     - 体积: %.4f m³\n', pi*params.pillar_radius^2*params.pillar_height + 2/3*pi*params.hemisphere_radius^3);
    
    fprintf('   风场参数:\n');
    fprintf('     - 参考风速: %.1f m/s\n', params.wind_speed);
    fprintf('     - 参考高度: %.1f m\n', params.wind_ref_height);
    fprintf('     - 空气密度: %.4f kg/m³\n', params.air_density);
    
    fprintf('   材料参数:\n');
    fprintf('     - 杨氏模量: %.0f GPa\n', params.youngs_modulus/1e9);
    fprintf('     - 密度: %.0f kg/m³\n', params.density);
    fprintf('     - 屈服强度: %.0f MPa\n', params.yield_strength/1e6);
    
    fprintf('   模拟参数:\n');
    fprintf('     - 总时间: %.1f s\n', params.total_time);
    fprintf('     - 时间步长: %.3f s\n', params.time_step);
    fprintf('     - 流体域尺寸: %.1f × %.1f × %.1f m\n', ...
        params.upstream_length + params.downstream_length, ...
        params.domain_width, params.domain_height);
    
    % 计算雷诺数
    Re = params.air_density * params.wind_speed * 2 * params.pillar_radius / params.air_viscosity;
    fprintf('   无量纲参数:\n');
    fprintf('     - 雷诺数 (Re): %.0f\n', Re);
    
    if Re > 4000
        fprintf('     - 流动状态: 湍流\n');
    else
        fprintf('     - 流动状态: 层流或过渡流\n');
    end
end