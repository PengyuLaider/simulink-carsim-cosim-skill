function run = vehicle_longitudinal_demo(outputFolder)
% Build, save, reopen and simulate an editable longitudinal vehicle in Simulink.
% run = vehicle_longitudinal_demo(tempname) uses a fresh output directory.
% The saved model runs by itself with Run. All example inputs live in its
% model workspace. Positive force drives the car forwards on a level road.
arguments
    outputFolder (1,1) string {mustBeNonzeroLengthText}
end
model = 'axletrace_longitudinal';
if isfile(outputFolder)
    error('AxleTrace:OutputPath', 'Output folder is a file: %s', outputFolder);
end
if ~isfolder(outputFolder)
    [ok, message] = mkdir(outputFolder);
    if ~ok
        error('AxleTrace:OutputPath', '%s', message);
    end
end
[ok, info] = fileattrib(outputFolder);
if ~ok
    error('AxleTrace:OutputPath', 'Cannot resolve output folder: %s', outputFolder);
end
modelFile = fullfile(info.Name, [model '.slx']);
if isfile(modelFile) || bdIsLoaded(model) || ~isempty(which(model))
    error('AxleTrace:ModelExists', ...
        'Use a fresh folder and a session without an existing %s model on its path.', model);
end

load_system('simulink');
new_system(model, 'Model', 'ErrorIfShadowed');
cleanup = onCleanup(@() closeOwnedModel(model)); %#ok<NASGU>
set_param(model, 'SolverType','Fixed-step', 'Solver','ode4', 'FixedStep','0.05', ...
    'StartTime','0', 'StopTime','30', 'ReturnWorkspaceOutputs','on', ...
    'Description','Level-road teaching plant. SI units. Commanded force acts at the wheels.');
ws = get_param(model, 'ModelWorkspace');
% Illustrative passenger-car values, independent of any vendor database.
p = struct('mass',1500, 'gravity',9.81, 'crr',0.012, 'rho',1.225, ...
    'cdA',0.65, 'vSmooth',0.2, 'kp',900, 'driveMax',3500, 'brakeMax',4500);
assignin(ws, 'p', p);
assignin(ws, 'speedCommand', [0 0; 3 12; 18 0; 30 0]);

block(model,'simulink/Sources/From Workspace','Speed reference',[30 75 145 111], ...
    'VariableName','speedCommand','Interpolate','off', ...
    'OutputAfterFinalValue','Holding final value','SampleTime','0.05');
block(model,'simulink/Signal Routing/From','Speed to driver',[35 150 145 178], ...
    'GotoTag','vehicle_speed_mps');
block(model,'built-in/Subsystem','Driver',[220 83 342 164], ...
    'Description','Proportional speed control. Positive wheel force drives, negative brakes.');
block(model,'simulink/Signal Routing/From','Speed to loads',[35 260 145 288], ...
    'GotoTag','vehicle_speed_mps');
block(model,'built-in/Subsystem','Road loads',[220 246 342 307], ...
    'Description','Signed rolling and aerodynamic loads in N. Open to inspect the equations.');
block(model,'built-in/Subsystem','Vehicle body',[510 103 642 190], ...
    'Description','Net wheel force divided by mass gives acceleration in m/s^2.');
block(model,'simulink/Signal Routing/Goto','Measured speed',[710 130 820 158], ...
    'GotoTag','vehicle_speed_mps','TagVisibility','local');
driverBlocks([model '/Driver']);
loadBlocks([model '/Road loads']);
bodyBlocks([model '/Vehicle body']);
logBlock(model,'Reference log','reference_mps',[220 16 342 46]);
logBlock(model,'Drive log','drive_N',[501 34 625 64]);
logBlock(model,'Road log','road_N',[505 264 627 294]);
logBlock(model,'Speed log','speed_mps',[705 60 825 90]);
wire(model,'Speed reference/1','Driver/1','reference_mps');
wire(model,'Speed reference/1','Reference log/1');
wire(model,'Speed to driver/1','Driver/2');
wire(model,'Speed to loads/1','Road loads/1');
wire(model,'Driver/1','Vehicle body/1','drive_N');
wire(model,'Driver/1','Drive log/1');
wire(model,'Road loads/1','Vehicle body/2','road_N');
wire(model,'Road loads/1','Road log/1');
wire(model,'Vehicle body/1','Measured speed/1','speed_mps');
wire(model,'Vehicle body/1','Speed log/1');

save_system(model, modelFile);
close_system(model, 0);
load_system(modelFile);
out = sim(model);
speed = out.get('speed_mps');
reference = out.get('reference_mps');
drive = out.get('drive_N');
road = out.get('road_N');
rolling = out.get('rolling_N');
aero = out.get('aero_N');
assert(isequal(speed.Time,reference.Time,drive.Time,road.Time,rolling.Time,aero.Time), ...
    'AxleTrace:TimeBase', 'Expected all logs on the same fixed-step time grid.');
run.ModelFile = modelFile;
run.Log = table(speed.Time(:), reference.Data(:), speed.Data(:), drive.Data(:), road.Data(:), ...
    rolling.Data(:), aero.Data(:), 'VariableNames', ...
    {'time_s','reference_mps','speed_mps','drive_N','road_N','rolling_N','aero_N'});
end

function driverBlocks(s)
block(s,'built-in/Inport','Reference mps',[25 40 55 58],'Port','1');
block(s,'built-in/Inport','Speed mps',[25 100 55 118],'Port','2');
block(s,'simulink/Math Operations/Sum','Speed error',[95 45 120 98],'Inputs','+-');
block(s,'simulink/Math Operations/Gain','Driver gain',[165 55 245 91],'Gain','p.kp');
block(s,'simulink/Discontinuities/Saturation','Wheel force limits',[290 55 370 91], ...
    'UpperLimit','p.driveMax','LowerLimit','-p.brakeMax');
block(s,'built-in/Outport','Drive N',[425 65 455 83],'Port','1');
wire(s,'Reference mps/1','Speed error/1');
wire(s,'Speed mps/1','Speed error/2');
wire(s,'Speed error/1','Driver gain/1');
wire(s,'Driver gain/1','Wheel force limits/1');
wire(s,'Wheel force limits/1','Drive N/1');
end

function loadBlocks(s)
block(s,'built-in/Inport','Speed mps',[25 100 55 118],'Port','1');
block(s,'simulink/Math Operations/Gain','Scale near zero',[105 32 185 64],'Gain','1/p.vSmooth');
block(s,'simulink/Discontinuities/Saturation','Rolling sign',[225 32 293 64], ...
    'LowerLimit','-1','UpperLimit','1');
block(s,'simulink/Math Operations/Gain','Rolling N',[345 30 455 66],'Gain','p.mass*p.gravity*p.crr');
block(s,'simulink/Math Operations/Abs','Absolute speed',[110 170 177 200]);
block(s,'simulink/Math Operations/Product','Signed speed squared',[235 120 275 168]);
block(s,'simulink/Math Operations/Gain','Aero N',[345 125 455 161],'Gain','0.5*p.rho*p.cdA');
block(s,'simulink/Math Operations/Sum','Total load',[510 65 535 127],'Inputs','++');
block(s,'built-in/Outport','Road N',[595 88 625 106],'Port','1');
logBlock(s,'Rolling log','rolling_N',[595 15 685 45]);
logBlock(s,'Aero log','aero_N',[595 153 685 183]);
wire(s,'Speed mps/1','Scale near zero/1');
wire(s,'Scale near zero/1','Rolling sign/1');
wire(s,'Rolling sign/1','Rolling N/1');
wire(s,'Speed mps/1','Signed speed squared/1');
wire(s,'Speed mps/1','Absolute speed/1');
wire(s,'Absolute speed/1','Signed speed squared/2');
wire(s,'Signed speed squared/1','Aero N/1');
wire(s,'Rolling N/1','Total load/1');
wire(s,'Aero N/1','Total load/2');
wire(s,'Rolling N/1','Rolling log/1');
wire(s,'Aero N/1','Aero log/1');
wire(s,'Total load/1','Road N/1');
end

function bodyBlocks(s)
block(s,'built-in/Inport','Drive N',[25 35 55 53],'Port','1');
block(s,'built-in/Inport','Road N',[25 103 55 121],'Port','2');
block(s,'simulink/Math Operations/Sum','Net force N',[105 44 133 102],'Inputs','+-');
block(s,'simulink/Math Operations/Gain','Inverse mass',[185 55 273 89],'Gain','1/p.mass');
block(s,'simulink/Continuous/Integrator','Speed state',[320 53 373 91],'InitialCondition','0');
block(s,'built-in/Outport','Speed mps',[425 63 455 81],'Port','1');
wire(s,'Drive N/1','Net force N/1');
wire(s,'Road N/1','Net force N/2');
wire(s,'Net force N/1','Inverse mass/1');
wire(s,'Inverse mass/1','Speed state/1');
wire(s,'Speed state/1','Speed mps/1');
end

function block(parent,library,name,position,varargin)
add_block(library, [parent '/' name], 'Position',position, varargin{:});
end

function wire(parent,source,destination,name)
line = add_line(parent,source,destination,'autorouting','on');
if nargin == 4
    set_param(line,'Name',name);
end
end

function logBlock(parent,name,variable,position)
block(parent,'simulink/Sinks/To Workspace',name,position, ...
    'VariableName',variable,'SaveFormat','Timeseries','SampleTime','0.05');
end

function closeOwnedModel(model)
if bdIsLoaded(model)
    close_system(model,0);
end
end
