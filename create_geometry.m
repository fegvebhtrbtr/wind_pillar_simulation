function model = create_geometry(model, params)
% 创建几何模型
    
    % 柱子位置（位于流体域中心偏上游）
    pillar_x = params.upstream_length + params.pillar_radius;
    pillar_y = params.domain_width / 2;
    pillar_z_bottom = 0;
    
    % 创建3D几何
    model.geom.create('geom1', 3);
    model.geom('geom1').lengthUnit('m');
    
    % 创建柱子（圆柱部分）
    model.geom('geom1').create('cyl1', 'Cylinder');
    model.geom('geom1').feature('cyl1').set('pos', [pillar_x, pillar_y, pillar_z_bottom]);
    model.geom('geom1').feature('cyl1').set('r', params.pillar_radius);
    model.geom('geom1').feature('cyl1').set('h', params.pillar_height);
    model.geom('geom1').feature('cyl1').set('axis', [0, 0, 1]);
    
    % 创建半球顶部
    model.geom('geom1').create('sph1', 'Sphere');
    model.geom('geom1').feature('sph1').set('pos', [pillar_x, pillar_y, pillar_z_bottom + params.pillar_height]);
    model.geom('geom1').feature('sph1').set('r', params.hemisphere_radius);
    
    % 合并柱子和半球
    model.geom('geom1').create('uni1', 'Union');
    model.geom('geom1').feature('uni1').selection('input').set({'cyl1', 'sph1'});
    model.geom('geom1').feature('uni1').set('intbnd', 'off');
    
    % 创建流体域（长方体）
    total_length = params.upstream_length + params.downstream_length;
    model.geom('geom1').create('blk1', 'Block');
    model.geom('geom1').feature('blk1').set('pos', [0, 0, 0]);
    model.geom('geom1').feature('blk1').set('size', [total_length, params.domain_width, params.domain_height]);
    
    % 从流体域中减去柱子
    model.geom('geom1').create('dif1', 'Difference');
    model.geom('geom1').feature('dif1').selection('input').set('blk1');
    model.geom('geom1').feature('dif1').selection('input2').set('uni1');
    model.geom('geom1').feature('dif1').set('intbnd', 'on');
    
    % 运行几何构建
    model.geom('geom1').run;
    
end