function generate_report(results, params)
% 生成分析报告
    
    fprintf('   生成分析报告...\n');
    
    % 创建报告文件
    report_filename = sprintf('wind_pillar_report_%s.txt', datestr(now, 'yyyymmdd_HHMMSS'));
    
    fid = fopen(report_filename, 'w');
    
    if fid == -1
        fprintf('     无法创建报告文件\n');
        return;
    end
    
    % 写入报告头部
    fprintf(fid, '==================================================\n');
    fprintf(fid, '风-柱流固耦合振动模拟分析报告\n');
    fprintf(fid, '生成时间: %s\n', datestr(now));
    fprintf(fid, '==================================================\n\n');
    
    % 写入模拟参数
    fprintf(fid, '1. 模拟参数\n');
    fprintf(fid, '   柱子几何:\n');
    fprintf(fid, '     - 高度: %.2f m\n', params.pillar_height);
    fprintf(fid, '     - 半径: %.2f m\n', params.pillar_radius);
    fprintf(fid, '     - 体积: %.4f m³\n', pi*params.pillar_radius^2*params.pillar_height + 2/3*pi*params.hemisphere_radius^3);
    
    fprintf(fid, '\n   风场参数:\n');
    fprintf(fid, '     - 参考风速: %.1f m/s\n', params.wind_speed);
    fprintf(fid, '     - 参考高度: %.1f m\n', params.wind_ref_height);
    fprintf(fid, '     - 空气密度: %.4f kg/m³\n', params.air_density);
    
    fprintf(fid, '\n   材料参数:\n');
    fprintf(fid, '     - 杨氏模量: %.0f GPa\n', params.youngs_modulus/1e9);
    fprintf(fid, '     - 泊松比: %.2f\n', params.poissons_ratio);
    fprintf(fid, '     - 密度: %.0f kg/m³\n', params.density);
    fprintf(fid, '     - 屈服强度: %.0f MPa\n', params.yield_strength/1e6);
    
    fprintf(fid, '\n   模拟设置:\n');
    fprintf(fid, '     - 总模拟时间: %.1f s\n', params.total_time);
    fprintf(fid, '     - 时间步长: %.3f s\n', params.time_step);
    fprintf(fid, '     - 流体域尺寸: %.1f × %.1f × %.1f m\n', ...
        params.upstream_length + params.downstream_length, ...
        params.domain_width, params.domain_height);
    
    % 写入结果分析
    if isfield(results, 'stats')
        stats = results.stats;
        
        fprintf(fid, '\n2. 结果分析\n');
        fprintf(fid, '   位移分析:\n');
        fprintf(fid, '     - 最大位移: %.3f mm\n', stats.max_displacement*1000);
        fprintf(fid, '     - 最小位移: %.3f mm\n', stats.min_displacement*1000);
        fprintf(fid, '     - 平均位移: %.3f mm\n', stats.mean_displacement*1000);
        fprintf(fid, '     - 位移标准差: %.3f mm\n', stats.std_displacement*1000);
        
        fprintf(fid, '\n   应力分析:\n');
        fprintf(fid, '     - 最大应力: %.1f MPa\n', stats.max_stress/1e6);
        fprintf(fid, '     - 最小应力: %.1f MPa\n', stats.min_stress/1e6);
        fprintf(fid, '     - 平均应力: %.1f MPa\n', stats.mean_stress/1e6);
        fprintf(fid, '     - 屈服安全系数: %.2f\n', stats.safety_factor_yield);
        
        fprintf(fid, '\n   振动特性:\n');
        if ~isnan(stats.dominant_frequency)
            fprintf(fid, '     - 主频率: %.2f Hz\n', stats.dominant_frequency);
            fprintf(fid, '     - 振动周期: %.3f s\n', stats.vibration_period);
            fprintf(fid, '     - 斯特劳哈尔数: %.4f\n', stats.strouhal_number);
        end
        
        if ~isnan(stats.dynamic_amplification_factor)
            fprintf(fid, '     - 动态放大系数: %.2f\n', stats.dynamic_amplification_factor);
        end
        
        fprintf(fid, '\n3. 安全评估\n');
        if stats.safety_factor_yield > 1.5
            fprintf(fid, '   结论: 结构安全，安全裕度充足。\n');
        elseif stats.safety_factor_yield > 1.0
            fprintf(fid, '   结论: 结构安全，但安全裕度较小。\n');
        else
            fprintf(fid, '   警告: 应力可能超过屈服强度，需要加固！\n');
        end
        
        if stats.max_displacement < 0.01 * params.pillar_height
            fprintf(fid, '   位移在可接受范围内 (<1%% 柱高)。\n');
        else
            fprintf(fid, '   警告: 位移较大，可能需要考虑加固或减小风载。\n');
        end
    else
        fprintf(fid, '\n2. 结果分析\n');
        fprintf(fid, '   注: 详细结果分析不可用。\n');
    end
    
    % 写入建议
    fprintf(fid, '\n4. 建议\n');
    fprintf(fid, '   - 对于长期风载作用，建议进行疲劳分析。\n');
    fprintf(fid, '   - 考虑不同风速和风向角的组合工况。\n');
    fprintf(fid, '   - 实际设计中应包含适当的安全系数。\n');
    fprintf(fid, '   - 定期检查结构是否有疲劳裂纹。\n');
    
    % 写入文件列表
    fprintf(fid, '\n5. 生成文件\n');
    fprintf(fid, '   - wind_pillar_fsi_model.mph (COMSOL模型文件)\n');
    fprintf(fid, '   - wind_pillar_fsi_results.mat (MATLAB数据文件)\n');
    fprintf(fid, '   - 多个MATLAB图形窗口\n');
    fprintf(fid, '   - COMSOL图形窗口\n');
    
    fprintf(fid, '\n==================================================\n');
    fprintf(fid, '报告结束\n');
    fprintf(fid, '==================================================\n');
    
    fclose(fid);
    
    fprintf('     报告已保存: %s\n', report_filename);
    
end