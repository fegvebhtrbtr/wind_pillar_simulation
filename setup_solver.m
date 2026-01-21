function model = setup_solver(model, params)
% 设置求解器
    
    % 创建稳态研究（先求稳态流场）
    model.study.create('std1');
    model.study('std1').create('stat', 'Steady');
    model.study('std1').feature('stat').set('activate', {'spf' 'on' 'solid' 'off' 'fsi' 'off'});
    
    % 创建瞬态研究（流固耦合）
    model.study.create('std2');
    model.study('std2').create('time', 'Transient');
    
    % 设置时间步长
    tlist_str = sprintf('range(0,%f,%f)', params.time_step, params.total_time);
    model.study('std2').feature('time').set('tlist', tlist_str);
    model.study('std2').feature('time').set('activate', {'spf' 'on' 'solid' 'on' 'fsi' 'on'});
    
    % 稳态求解器
    model.sol.create('sol1');
    model.sol('sol1').study('std1');
    model.sol('sol1').attach('std1');
    
    model.sol('sol1').create('st1', 'StudyStep');
    model.sol('sol1').create('v1', 'Variables');
    model.sol('sol1').create('s1', 'Stationary');
    
    model.sol('sol1').feature('s1').create('fc1', 'FullyCoupled');
    model.sol('sol1').feature('s1').feature('fc1').set('linsolver', 'pardiso');
    model.sol('sol1').feature('s1').feature('fc1').set('dtech', 'const');
    model.sol('sol1').feature('s1').feature('fc1').set('termonres', 'on');
    model.sol('sol1').feature('s1').feature('fc1').set('maxiter', num2str(params.max_iterations));
    
    % 瞬态求解器
    model.sol.create('sol2');
    model.sol('sol2').study('std2');
    model.sol('sol2').attach('std2');
    
    model.sol('sol2').create('st1', 'StudyStep');
    model.sol('sol2').create('v1', 'Variables');
    model.sol('sol2').create('t1', 'Time');
    
    model.sol('sol2').feature('t1').set('tlist', tlist_str);
    model.sol('sol2').feature('t1').set('atol', num2str(params.absolute_tolerance));
    model.sol('sol2').feature('t1').set('rtol', num2str(params.relative_tolerance));
    
    model.sol('sol2').feature('t1').create('fc1', 'FullyCoupled');
    model.sol('sol2').feature('t1').feature('fc1').set('linsolver', 'pardiso');
    model.sol('sol2').feature('t1').feature('fc1').set('dtech', 'const');
    model.sol('sol2').feature('t1').feature('fc1').set('maxiter', num2str(params.max_iterations));
    
    % 设置初始值（使用稳态解）
    model.sol('sol2').feature('v1').set('control', 'sol1');
    
end