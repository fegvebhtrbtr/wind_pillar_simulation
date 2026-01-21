function create_comsol_plots(model, params)
% 在COMSOL中创建图形
    
    % 创建位移数据集
    model.result.dataset.create('dset1', 'Solution');
    model.result.dataset('dset1').set('solution', 'sol2');
    
    % 创建位移云图
    model.result.create('pg1', 'PlotGroup3D');
    model.result('pg1').set('data', 'dset1');
    model.result('pg1').label('位移分布');
    
    model.result('pg1').create('surf1', 'Surface');
    model.result('pg1').feature('surf1').set('expr', 'solid.disp');
    model.result('pg1').feature('surf1').set('unit', 'm');
    model.result('pg1').feature('surf1').set('descr', '位移幅值');
    
    % 创建应力云图
    model.result.create('pg2', 'PlotGroup3D');
    model.result('pg2').set('data', 'dset1');
    model.result('pg2').label('应力分布');
    
    model.result('pg2').create('surf1', 'Surface');
    model.result('pg2').feature('surf1').set('expr', 'solid.mises');
    model.result('pg2').feature('surf1').set('unit', 'Pa');
    model.result('pg2').feature('surf1').set('descr', 'von Mises应力');
    
    % 创建流线图
    model.result.create('pg3', 'PlotGroup3D');
    model.result('pg3').set('data', 'dset1');
    model.result('pg3').label('流速流线');
    
    model.result('pg3').create('slice1', 'Slice');
    model.result('pg3').feature('slice1').set('expr', 'spf.U');
    model.result('pg3').feature('slice1').set('plane', 'xy');
    model.result('pg3').feature('slice1').set('pos', params.pillar_height/2);
    
    model.result('pg3').create('str1', 'Streamline');
    model.result('pg3').feature('str1').set('expr', {'spf.U' 'spf.V' 'spf.W'});
    model.result('pg3').feature('str1').set('linecolor', 'cyclical');
    
    % 创建压力分布图
    model.result.create('pg4', 'PlotGroup3D');
    model.result('pg4').set('data', 'dset1');
    model.result('pg4').label('压力分布');
    
    model.result('pg4').create('surf1', 'Surface');
    model.result('pg4').feature('surf1').set('expr', 'spf.p');
    model.result('pg4').feature('surf1').set('unit', 'Pa');
    model.result('pg4').feature('surf1').set('descr', '压力');
    
    % 显示位移云图
    mphplot(model, 'pg1');
    
end