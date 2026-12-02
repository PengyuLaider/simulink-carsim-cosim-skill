function run_vehicle_demo_test()
% Regression for the shipped build -> saved SLX -> real Simulink run.
testRoot = fileparts(fileparts(mfilename('fullpath')));
scriptDir = fullfile(testRoot,'skills','simulink-carsim-cosim','scripts');
originalPath = path;
restorePath = onCleanup(@() path(originalPath)); %#ok<NASGU>
addpath(scriptDir);
folder = tempname;
r = vehicle_longitudinal_demo(folder);
cleanup = onCleanup(@() removeFixture(r.ModelFile,folder)); %#ok<NASGU>
t = r.Log;
assert(isequal(t.Properties.VariableNames, ...
    {'time_s','reference_mps','speed_mps','drive_N','road_N','rolling_N','aero_N'}));
assert(height(t)==601 && max(abs(t.time_s-(0:0.05:30)')) < 1e-10);
assert(all(isfinite(t{:,:}),'all'));
assert(isequal(t.reference_mps,12*double(t.time_s>=3 & t.time_s<18)));
atRest = t.time_s < 3;
assert(all(t.speed_mps(atRest)==0 & t.road_N(atRest)==0 & t.drive_N(atRest)==0));
assert(t.speed_mps(t.time_s==17)>11 && max(t.speed_mps)<12);
assert(max(t.drive_N)==3500 && min(t.drive_N)==-4500);
assert(abs(t.speed_mps(end))<0.05);
v = t.speed_mps;
rolling = 1500*9.81*0.012*max(-1,min(1,v/0.2));
aero = 0.5*1.225*0.65*v.*abs(v);
assert(max(abs(t.road_N-rolling-aero))<1e-8);
assert(max(abs(t.rolling_N-rolling))<1e-8 && max(abs(t.aero_N-aero))<1e-8);
% Trapezoidal integration smears the two force jumps by at most one sample each.
impulse = cumtrapz(t.time_s,t.drive_N-t.road_N);
assert(max(abs(1500*(v-v(1))-impulse))<2*0.05*4500);

[~,model] = fileparts(r.ModelFile);
assert(~bdIsLoaded(model));
try
    vehicle_longitudinal_demo(folder);
    error('AxleTrace:TestFailed','Expected the existing demo to be preserved.');
catch err
    assert(strcmp(err.identifier,'AxleTrace:ModelExists'));
end
% Move only the saved model to another directory and use its normal entry.
path(originalPath);
if any(strcmp(strsplit(path,pathsep),scriptDir))
    rmpath(scriptDir);
end
copyFolder = tempname;
mkdir(copyFolder);
copyFile = fullfile(copyFolder,[model '.slx']);
copyCleanup = onCleanup(@() removeFixture(copyFile,copyFolder)); %#ok<NASGU>
copyfile(r.ModelFile,copyFile);
load_system(copyFile);
closeFixture = onCleanup(@() close_system(model,0)); %#ok<NASGU>
out = sim(model);
assert(isequal(out.speed_mps.Time,t.time_s) && isequal(out.speed_mps.Data(:),v));
ws = get_param(model,'ModelWorkspace');
p = getVariable(ws,'p');
p.mass = 2*p.mass;
assignin(ws,'p',p);
heavier = sim(model);
[~,early] = min(abs(t.time_s-5));
assert(heavier.speed_mps.Data(early) < 0.65*v(early));
fprintf('VEHICLE_DEMO_TEST_PASS n=%d peak=%.6f final=%.8f maxLoad=%.6f N\n', ...
    height(t),max(v),v(end),max(t.road_N));
clear closeFixture
end

function removeFixture(modelFile,folder)
if isfile(modelFile)
    delete(modelFile);
end
if isfolder(folder)
    rmdir(folder);
end
end
