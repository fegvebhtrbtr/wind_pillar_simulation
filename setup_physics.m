function model = setup_physics(model, params)
% 设置物理场
    
    % 流体物理场（使用湍流k-ε模型）
    model.physics.create('spf', 'SinglePhaseFlow', 'geom1');
    model.physics('spf').feature('comp1').set('turbulence', 'kepsilon');
    model.physics('spf').selection.set('dif1');
    
    % 固体力学物理场
    model.physics.create('solid', 'SolidMechanics', 'geom1');
    model.physics('solid').selection.set('uni1');
    
    % 流固耦合物理场（双向耦合）
    model.physics.create('fsi', 'FluidStructureInteraction', {'spf', 'solid'});
    
    % 为流固耦合设置更稳定的参数
    model.physics('fsi').feature('fsi1').set('fsitype', 'TwoWay');
    model.physics('fsi').feature('fsi1').set('coupling', 'Full');
    
end