function create_visualizations(results, params)
% 在MATLAB中创建可视化图形
    
    fprintf('   在MATLAB中创建可视化...\n');
    
    % 图1：位移时间历程
    figure('Position', [50, 50, 1200, 800], 'Name', '位移分析');
    
    % 子图1：顶部位移
    subplot(2, 3, 1);
    plot(results.time, results.displacement{3}(4, :), 'b-', 'LineWidth', 2);
    xlabel('时间 (s)');
    ylabel('位移 (m)');
    title('柱子顶部位移');
    grid on;
    xlim([0, params.total_time]);
    
    % 添加统计信息
    max_disp = max(results.displacement{3}(4, :));
    min_disp = min(results.displacement{3}(4, :));
    mean_disp = mean(results.displacement{3}(4, :));
    
    text(0.05, 0.95, sprintf('最大: %.3f mm', max_disp*1000), ...
        'Units', 'normalized', 'FontSize', 10);
    text(0.05, 0.85, sprintf('平均: %.3f mm', mean_disp*1000), ...
        'Units', 'normalized', 'FontSize', 10);
    
    % 子图2：多点位移对比
    subplot(2, 3, 2);
    hold on;
    colors = {'b', 'r', 'g'};
    labels = {'底部', '中部', '顶部'};
    
    for i = 1:3
        plot(results.time, results.displacement{i}(4, :), ...
            colors{i}, 'LineWidth', 1.5, 'DisplayName', labels{i});
    end
    
    xlabel('时间 (s)');
    ylabel('位移 (m)');
    title('多点位移对比');
    legend('Location', 'best');
    grid on;
    hold off;
    xlim([0, params.total_time]);
    
    % 子图3：应力时间历程
    subplot(2, 3, 3);
    plot(results.time, results.stress_top/1e6, 'r-', 'LineWidth', 2);
    xlabel('时间 (s)');
    ylabel('von Mises应力 (MPa)');
    title('柱子顶部应力');
    grid on;
    xlim([0, params.total_time]);
    
    % 添加屈服强度线
    yield_stress_mpa = params.yield_strength / 1e6;
    hold on;
    yline(yield_stress_mpa, '--', 'Color', [0.5, 0, 0], ...
        'LineWidth', 1.5, 'DisplayName', sprintf('屈服强度: %.0f MPa', yield_stress_mpa));
    hold off;
    legend('Location', 'best');
    
    % 子图4：频谱分析
    subplot(2, 3, 4);
    
    if length(results.time) > 10
        % 计算采样频率
        Fs = 1 / (results.time(2) - results.time(1));
        L = length(results.time);
        
        % 执行FFT
        Y = fft(results.displacement{3}(4, :));
        P2 = abs(Y/L);
        P1 = P2(1:floor(L/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = Fs*(0:(L/2))/L;
        
        % 找到主频率
        [max_amp, max_idx] = max(P1(2:end)); % 跳过直流分量
        main_freq = f(max_idx+1);
        
        % 绘制频谱
        plot(f, P1, 'g-', 'LineWidth', 2);
        hold on;
        plot(main_freq, max_amp, 'ro', 'MarkerSize', 10, ...
            'MarkerFaceColor', 'r');
        hold off;
        
        xlabel('频率 (Hz)');
        ylabel('振幅');
        title(sprintf('频谱分析 (主频: %.2f Hz)', main_freq));
        grid on;
        xlim([0, 10]);
        
        % 添加频率信息
        text(0.05, 0.95, sprintf('主频率: %.2f Hz', main_freq), ...
            'Units', 'normalized', 'FontSize', 10);
    else
        text(0.5, 0.5, '数据不足\n进行频谱分析', ...
            'HorizontalAlignment', 'center', 'FontSize', 12);
    end
    
    % 子图5：位移轨迹（X-Y平面）
    subplot(2, 3, 5);
    plot(results.displacement{3}(1, :), results.displacement{3}(2, :), ...
        'b-', 'LineWidth', 1.5);
    hold on;
    plot(results.displacement{3}(1, 1), results.displacement{3}(2, 1), ...
        'go', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
    plot(results.displacement{3}(1, end), results.displacement{3}(2, end), ...
        'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
    hold off;
    
    xlabel('X位移 (m)');
    ylabel('Y位移 (m)');
    title('顶部位移轨迹 (X-Y平面)');
    legend('轨迹', '起点', '终点', 'Location', 'best');
    grid on;
    axis equal;
    
    % 添加轨迹统计
    mean_x = mean(results.displacement{3}(1, :));
    mean_y = mean(results.displacement{3}(2, :));
    text(0.05, 0.95, sprintf('中心: (%.1e, %.1e)', mean_x, mean_y), ...
        'Units', 'normalized', 'FontSize', 9);
    
    % 子图6：压力差分析
    subplot(2, 3, 6);
    if isfield(results, 'pressure_front') && isfield(results, 'pressure_back')
        pressure_diff = results.pressure_front - results.pressure_back;
        plot(results.time, pressure_diff, 'm-', 'LineWidth', 2);
        xlabel('时间 (s)');
        ylabel('压差 (Pa)');
        title('柱子前后压差');
        grid on;
        xlim([0, params.total_time]);
        
        % 添加统计
        mean_pdiff = mean(pressure_diff);
        max_pdiff = max(pressure_diff);
        text(0.05, 0.95, sprintf('平均压差: %.1f Pa', mean_pdiff), ...
            'Units', 'normalized', 'FontSize', 10);
        text(0.05, 0.85, sprintf('最大压差: %.1f Pa', max_pdiff), ...
            'Units', 'normalized', 'FontSize', 10);
    else
        text(0.5, 0.5, '压力数据\n不可用', ...
            'HorizontalAlignment', 'center', 'FontSize', 12);
    end
    
    sgtitle(sprintf('风-柱流固耦合振动分析 (风速=%.1f m/s, 柱高=%.1f m)', ...
        params.wind_speed, params.pillar_height), ...
        'FontSize', 16, 'FontWeight', 'bold');
    
    % 图2：三维位移轨迹
    figure('Position', [100, 100, 800, 600], 'Name', '三维位移轨迹');
    
    if size(results.displacement{3}, 2) > 10
        % 创建三维轨迹
        plot3(results.displacement{3}(1, :), ...
            results.displacement{3}(2, :), ...
            results.displacement{3}(3, :), ...
            'b-', 'LineWidth', 2);
        hold on;
        
        % 标记起点和终点
        plot3(results.displacement{3}(1, 1), ...
            results.displacement{3}(2, 1), ...
            results.displacement{3}(3, 1), ...
            'go', 'MarkerSize', 12, 'MarkerFaceColor', 'g');
        
        plot3(results.displacement{3}(1, end), ...
            results.displacement{3}(2, end), ...
            results.displacement{3}(3, end), ...
            'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
        
        hold off;
        
        xlabel('X位移 (m)');
        ylabel('Y位移 (m)');
        zlabel('Z位移 (m)');
        title('柱子顶部三维位移轨迹');
        grid on;
        
        % 设置视角
        view(45, 30);
        
        % 添加图例
        legend('轨迹', '起点', '终点', 'Location', 'best');
    else
        text(0.5, 0.5, '三维轨迹数据不足', ...
            'HorizontalAlignment', 'center', 'FontSize', 14);
    end
    
    fprintf('     MATLAB可视化完成\n');
    
end