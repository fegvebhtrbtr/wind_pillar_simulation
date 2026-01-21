function analyze_results(results, params)
% 分析结果并生成报告
    
    fprintf('   分析结果...\n');
    
    % 提取顶部位移数据
    top_disp = results.displacement{3}(4, :); % 总位移
    top_disp_x = results.displacement{3}(1, :); % X方向位移
    top_disp_y = results.displacement{3}(2, :); % Y方向位移
    
    % 计算统计量
    stats.max_displacement = max(top_disp);
    stats.min_displacement = min(top_disp);
    stats.mean_displacement = mean(top_disp);
    stats.std_displacement = std(top_disp);
    
    stats.max_stress = max(results.stress_top);
    stats.min_stress = min(results.stress_top);
    stats.mean_stress = mean(results.stress_top);
    
    % 计算动态放大系数（DAF）
    static_disp_estimate = params.wind_speed^2 * params.pillar_height^4 / ...
        (8 * params.youngs_modulus * params.pillar_radius^2);
    
    if static_disp_estimate > 0
        stats.dynamic_amplification_factor = stats.max_displacement / static_disp_estimate;
    else
        stats.dynamic_amplification_factor = NaN;
    end
    
    % 频谱分析
    if length(results.time) > 10
        Fs = 1 / (results.time(2) - results.time(1));
        L = length(results.time);
        Y = fft(top_disp);
        P2 = abs(Y/L);
        P1 = P2(1:floor(L/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = Fs*(0:(L/2))/L;
        
        % 找到主频率（跳过直流分量）
        [~, idx] = max(P1(2:end));
        stats.dominant_frequency = f(idx+1);
        
        % 计算斯特劳哈尔数
        stats.strouhal_number = stats.dominant_frequency * 2 * params.pillar_radius / params.wind_speed;
    else
        stats.dominant_frequency = NaN;
        stats.strouhal_number = NaN;
    end
    
    % 安全系数
    stats.safety_factor_yield = params.yield_strength / stats.max_stress;
    
    % 计算振动周期
    if ~isnan(stats.dominant_frequency) && stats.dominant_frequency > 0
        stats.vibration_period = 1 / stats.dominant_frequency;
    else
        stats.vibration_period = NaN;
    end
    
    % 打印分析结果
    fprintf('\n   === 结果分析报告 ===\n');
    fprintf('   位移分析:\n');
    fprintf('     - 最大位移: %.3f mm\n', stats.max_displacement*1000);
    fprintf('     - 平均位移: %.3f mm\n', stats.mean_displacement*1000);
    fprintf('     - 位移标准差: %.3f mm\n', stats.std_displacement*1000);
    
    fprintf('\n   应力分析:\n');
    fprintf('     - 最大应力: %.1f MPa\n', stats.max_stress/1e6);
    fprintf('     - 平均应力: %.1f MPa\n', stats.mean_stress/1e6);
    fprintf('     - 屈服安全系数: %.2f\n', stats.safety_factor_yield);
    
    if stats.safety_factor_yield > 1
        fprintf('     - 状态: 安全 (应力低于屈服强度)\n');
    else
        fprintf('     - 警告: 应力可能超过屈服强度！\n');
    end
    
    fprintf('\n   振动特性:\n');
    if ~isnan(stats.dominant_frequency)
        fprintf('     - 主频率: %.2f Hz\n', stats.dominant_frequency);
        fprintf('     - 振动周期: %.3f s\n', stats.vibration_period);
        fprintf('     - 斯特劳哈尔数: %.4f\n', stats.strouhal_number);
        
        % 解释斯特劳哈尔数
        if stats.strouhal_number > 0.1 && stats.strouhal_number < 0.3
            fprintf('     - 流动状态: 可能发生涡激振动\n');
        end
    end
    
    if ~isnan(stats.dynamic_amplification_factor)
        fprintf('     - 动态放大系数: %.2f\n', stats.dynamic_amplification_factor);
    end
    
    fprintf('\n   结论:\n');
    if stats.max_displacement < 0.01 * params.pillar_height
        fprintf('     - 位移在可接受范围内 (<1%% 柱高)\n');
    else
        fprintf('     - 警告: 位移较大，可能需要加固\n');
    end
    
    % 保存统计结果
    results.stats = stats;
    
end