function model = create_mesh(model, params)
% 创建网格
    
    model.mesh.create('mesh1', 'geom1');
    
    % 全局网格尺寸
    model.mesh('mesh1').create('size1', 'Size');
    model.mesh('mesh1').feature('size1').set('hauto', 3); % 中等网格密度
    
    % 柱子周围网格细化
    model.mesh('mesh1').create('size2', 'Size');
    model.mesh('mesh1').feature('size2').selection.set('uni1');
    model.mesh('mesh1').feature('size2').set('hauto', 2); % 更细的网格
    
    % 边界层网格（流体靠近柱子处）
    model.mesh('mesh1').create('bl1', 'BoundaryLayer');
    model.mesh('mesh1').feature('bl1').selection.set([1]); % 柱子外表面
    model.mesh('mesh1').feature('bl1').set('nlayer', 5); % 5层边界层
    model.mesh('mesh1').feature('bl1').set('thickness', sprintf('%f', params.pillar_radius * 0.2)); % 边界层厚度
    model.mesh('mesh1').feature('bl1').set('thicknessfactor', '1.2'); % 增长率
    
    % 流体域网格
    model.mesh('mesh1').create('ftet1', 'FreeTet');
    model.mesh('mesh1').feature('ftet1').selection.set('dif1');
    
    % 固体域网格
    model.mesh('mesh1').create('ftet2', 'FreeTet');
    model.mesh('mesh1').feature('ftet2').selection.set('uni1');
    
    % 生成网格
    model.mesh('mesh1').run;
    
end