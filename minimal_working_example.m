%% minimal_working_example.m - 最小工作示例
clear; clc;

fprintf('最小工作示例 - 验证COMSOL基本功能\n\n');

% 1. 添加路径
addpath('C:\Program Files\COMSOL\COMSOL63\Multiphysics\mli');

% 2. 启动COMSOL
try
    mphstart();
catch
    fprintf('COMSOL已启动\n');
end

% 3. 导入包
import com.comsol.model.*
import com.comsol.model.util.*

% 4. 创建模型
model = ModelUtil.create('MinimalExample');

% 5. 创建几何
model.geom.create('geom1', 3);
model.geom('geom1').create('cyl1', 'Cylinder');
model.geom('geom1').feature('cyl1').set('r', '0.1');
model.geom('geom1').feature('cyl1').set('h', '1');
model.geom('geom1').run;

% 6. 创建材料
model.material.create('mat1');
model.material('mat1').propertyGroup('def').set('youngsmodulus', '200e9');
model.material('mat1').propertyGroup('def').set('poissonsratio', '0.3');
model.material('mat1').propertyGroup('def').set('density', '7850');

% 7. 创建固体力学
model.physics.create('solid', 'SolidMechanics', 'geom1');

% 8. 添加固定约束（使用Fixed）
model.physics('solid').create('fix1', 'Fixed', 2);
model.physics('solid').feature('fix1').selection.set([1]); % 底部

% 9. 添加压力载荷
model.physics('solid').create('load1', 'BoundaryLoad', 2);
model.physics('solid').feature('load1').selection.set([2]); % 侧面
model.physics('solid').feature('load1').set('pressure', '1000'); % 1 kPa压力

% 10. 创建网格
model.mesh.create('mesh1', 'geom1');
model.mesh('mesh1').run;

% 11. 创建研究
model.study.create('std1');
model.study('std1').create('stat', 'Stationary');

% 12. 创建求解器
model.sol.create('sol1');
model.sol('sol1').study('std1');

% 13. 求解
model.sol('sol1').runAll;

% 14. 提取结果
disp = mphglobal(model, 'solid.disp');
stress = mphglobal(model, 'solid.mises');

fprintf('\n结果:\n');
fprintf('最大位移: %.6f m (%.3f mm)\n', max(abs(disp)), max(abs(disp))*1000);
fprintf('最大应力: %.2f Pa (%.4f MPa)\n', max(stress), max(stress)/1e6);

% 15. 后处理
model.result.dataset.create('dset1', 'Solution');
model.result.create('pg1', 'PlotGroup3D');
model.result('pg1').create('surf1', 'Surface');
model.result('pg1').feature('surf1').set('expr', 'solid.disp');
mphplot(model, 'pg1');

% 16. 保存
mphsave(model, 'minimal_example.mph');

fprintf('\n最小示例完成！模型已保存: minimal_example.mph\n');