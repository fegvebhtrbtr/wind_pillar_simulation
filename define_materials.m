function model = define_materials(model, params)
% 定义材料属性
    
    % 柱子材料（钢）
    model.material.create('matSolid');
    model.material('matSolid').selection.set('uni1');
    model.material('matSolid').propertyGroup('def').set('youngsmodulus', sprintf('%e[Pa]', params.youngs_modulus));
    model.material('matSolid').propertyGroup('def').set('poissonsratio', num2str(params.poissons_ratio));
    model.material('matSolid').propertyGroup('def').set('density', sprintf('%e[kg/m^3]', params.density));
    model.material('matSolid').label('Steel Pillar');
    
    % 流体材料（空气）
    model.material.create('matFluid');
    model.material('matFluid').selection.set('dif1');
    model.material('matFluid').propertyGroup('def').set('dynamicviscosity', sprintf('%e[Pa*s]', params.air_viscosity));
    model.material('matFluid').propertyGroup('def').set('density', sprintf('%e[kg/m^3]', params.air_density));
    model.material('matFluid').label('Air');
    
end