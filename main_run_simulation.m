%% ========================================================================
% 主运行脚本：风-柱流固耦合振动模拟
% 使用方法：直接运行此脚本
% ========================================================================

clear variables;
close all;
clc;

fprintf('==================================================\n');
fprintf('风-柱流固耦合振动模拟 - 主运行脚本\n');
fprintf('开始时间: %s\n', datestr(now));
fprintf('==================================================\n\n');

%% 选项设置
% 选择运行模式
run_mode = 'full';  % 'full': 完整模拟, 'quick': 快速测试, 'simplified': 简化版本

switch run_mode
    case 'full'
        fprintf('运行模式: 完整模拟\n');
        % 运行主函数
        wind_pillar_fsi_simulation();
        
    case 'quick'
        fprintf('运行模式: 快速测试\n');
        % 运行简化版本
        run_simplified_version();
        
    case 'simplified'
        fprintf('运行模式: 简化版本\n');
        % 创建并运行简化模型
        run_simplified_model();
        
    otherwise
        fprintf('未知模式，运行完整模拟\n');
        wind_pillar_fsi_simulation();
end

fprintf('\n==================================================\n');
fprintf('所有模拟完成！\n');
fprintf('结束时间: %s\n', datestr(now));
fprintf('==================================================\n');

%% 打开结果文件夹
if ispc
    % 在Windows中打开当前文件夹
    winopen(pwd);
elseif ismac
    % 在Mac中打开当前文件夹
    system('open .');
else
    fprintf('当前工作目录: %s\n', pwd);
end

%% 显示生成的文件
fprintf('\n生成的文件:\n');
dir('*.mph')
dir('*.mat')
dir('*.txt')
dir('*.m')