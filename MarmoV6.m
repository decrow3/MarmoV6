classdef MarmoV6 < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        MarmoV6UIFigure       matlab.ui.Figure
        ResetGUI              matlab.ui.control.Button
        Image                 matlab.ui.control.Image
        ParameterPanel        matlab.ui.container.Panel
        Refresh_Trials        matlab.ui.control.Button
        TrialMaxEdit          matlab.ui.control.EditField
        TrialMaxText          matlab.ui.control.Label
        TrialCountText        matlab.ui.control.Label
        TrialMaxLabel         matlab.ui.control.Label
        TrialCountLabel       matlab.ui.control.Label
        ParameterEdit         matlab.ui.control.EditField
        ParameterText         matlab.ui.control.Label
        Parameters            matlab.ui.control.ListBox
        AuthorText            matlab.ui.control.Label
        StatusText            matlab.ui.control.Label
        TaskPerformancePanel  matlab.ui.container.Panel
        DataPlot4             matlab.ui.control.UIAxes
        DataPlot3             matlab.ui.control.UIAxes
        DataPlot2             matlab.ui.control.UIAxes
        DataPlot1             matlab.ui.control.UIAxes
        OutputPanel           matlab.ui.container.Panel
        OutputFile            matlab.ui.control.Label
        OutputSuffixLabel     matlab.ui.control.Label
        OutputDateLabel       matlab.ui.control.Label
        OutputSubjectLabel    matlab.ui.control.Label
        OutputPrefixLabel     matlab.ui.control.Label
        OutputSuffixEdit      matlab.ui.control.EditField
        OutputDateEdit        matlab.ui.control.EditField
        OutputSubjectEdit     matlab.ui.control.EditField
        OutputPrefixEdit      matlab.ui.control.EditField
        EyeTrackerPanel       matlab.ui.container.Panel
        text31                matlab.ui.control.Label
        slider_P4radius       matlab.ui.control.Slider
        slider_P4intensity    matlab.ui.control.Slider
        text30                matlab.ui.control.Label
        GraphZoomOut          matlab.ui.control.Button
        GraphZoomIn           matlab.ui.control.Button
        text29                matlab.ui.control.Label
        ResetCalibration      matlab.ui.control.Button
        GainText              matlab.ui.control.Label
        CenterText            matlab.ui.control.Label
        CenterEye             matlab.ui.control.Button
        CalibFilename         matlab.ui.control.Label
        GainSize              matlab.ui.control.EditField
        GainUpY               matlab.ui.control.Button
        GainDownY             matlab.ui.control.Button
        GainDownX             matlab.ui.control.Button
        GainUpX               matlab.ui.control.Button
        text7                 matlab.ui.control.Label
        text2                 matlab.ui.control.Label
        ShiftSize             matlab.ui.control.EditField
        ShiftUp               matlab.ui.control.Button
        ShiftDown             matlab.ui.control.Button
        ShiftLeft             matlab.ui.control.Button
        ShiftRight            matlab.ui.control.Button
        EyeTrace              matlab.ui.control.UIAxes
        SettingsPanel         matlab.ui.container.Panel
        Background_Image      matlab.ui.control.Button
        Calib_Screen          matlab.ui.control.Button
        SettingsFile          matlab.ui.control.Label
        ClearSettings         matlab.ui.control.Button
        Initialize            matlab.ui.control.Button
        ChooseSettings        matlab.ui.control.Button
        ProtocolTitle         matlab.ui.control.Label
        CloseGui              matlab.ui.control.Button
        ControlsPanel         matlab.ui.container.ButtonGroup
        FlipFrame             matlab.ui.control.Button
        JuiceVolumeText       matlab.ui.control.Label
        JuiceVolumeEdit       matlab.ui.control.EditField
        GiveJuice             matlab.ui.control.Button
        PauseTrial            matlab.ui.control.Button
        RunTrial              matlab.ui.control.Button
        TaskLight             matlab.ui.control.UIAxes
        Title                 matlab.ui.control.Label
    end

    properties (GetAccess = public, SetAccess = public)
        %Properties that can be stored to app, but can be changed by other
        %functions. Eg calibration mats run on the fly
        A
    end

    properties (GetAccess = public, SetAccess = private)
        %We need the stimuli and protocol code to have access to the data
        %in the app, but we want to ensure that everything is predetermined
        %and stored before jumping into a protocol to draw a frame. Ie we
        %don't want to set stimuli parameters then have the protocol
        %overwrite them each trial
        %
        taskPath
        settingsPath
        outputPath
        recordingPath = '' % File actually opened by this session
        supportPath
        settingsFile
        eyeTraceRadius
        
        S
        P
        PR

        SI
        PI
        PRI

        FC

        inputs
        outputs
        reward
        eyetrack
        eyetrackername

        outputSubject % is this suppose to be a text property 
        C
        shiftSize
        gainSize
        calibFile

        pNames
        pList

        % Can we intialise here instead of openfnc?
        runTask = false;
        stopTask = false;
        %******** New parameters for running background image
        runOneTrial = false;
        runImage = false;
        lastRunWasImage = false;

        %Holdover, we should just call the fields directly?
        outputPrefix = [];
        outputDateEdit = [];
        outputSuffixEdit = [];
        outputDate
        outputSuffix

    end
    
    
    methods (Access = private)
        function ChangeLight(app, h, col)
                % THIS FUNCTION CHANGES THE TASK LIGHT
                scatter(h,.5,.5,600,'o','MarkerEdgeColor','k','MarkerFaceColor',col);
                axis(h,[0 1 0 1]); bkgd = [.931 .931 .931];
                set(h,'XColor',bkgd,'YColor',bkgd,'Color',bkgd);
        end
        
        function CondenseAppendedData(app)
            file = app.recordingPath;
            if isempty(file) || ~isfile(file), return; end
            try
                source = which(char(app.S.protocol_class));
                destination = marmoview.condenseRecording(file,source);
                fprintf('Condensed %s to %s\n',file,destination);
            catch err
                % An export failure must not prevent device shutdown.
                warning('MarmoV6:ExportFailed','Raw recording retained at %s. %s',file,err.message);
            end
        end

        function refreshParameters(app)
            for i = 1:numel(app.pNames)
                name = app.pNames{i};
                app.pList{i,1} = sprintf('%s = %2g',name,app.P.(name));
            end
            app.Parameters.Items = app.pList;
        end

        function showParameter(app)
            index = app.Parameters.Value;
            if isempty(index), return; end
            name = app.pNames{index};
            description = name;
            if isfield(app.S,name), description = app.S.(name); end
            app.ParameterText.Text = description;
            app.ParameterEdit.Value = num2str(app.P.(name));
        end

        function EnableEyeCalibration(app, state)
            app.CenterEye.Enable = state;
            app.ShiftUp.Enable = state;
            app.ShiftDown.Enable = state;
            app.ShiftLeft.Enable = state;
            app.ShiftRight.Enable = state;
            app.GainUpY.Enable = state;
            app.GainDownY.Enable = state;
            app.GainUpX.Enable = state;
            app.GainDownX.Enable = state;
            app.ShiftSize.Enable = state;
            app.GainSize.Enable = state;
            app.ResetCalibration.Enable = state;
            app.GraphZoomIn.Enable = state;
            app.GraphZoomOut.Enable = state;
        end
        
        function UpdateEyePlot(app)
            if ~app.runTask && app.A.j > 1   % At least 1 trial must be complete in order to plot the trace
                subplot(app.EyeTrace); hold off;  % clear old plot
                if ~app.lastRunWasImage
                    app.PR.plot_trace(app); hold on; % command to plot on eye traces
                else
                    app.PRI.plot_trace(app); hold on; % command to plot on eye traces
                end
                app.FC.plot_eye_trace_and_flips(app);  %plot the eye traces
            end
        end

        function UpdateEyeText(app)
            set(app.CenterText,'Text',sprintf('[%.3g %.3g]',app.A.c(1),app.A.c(2)));
            dx = app.A.dx; dy = app.A.dy; %Not multiplying anymore (used to be 100x for readability)
            set(app.GainText,'Text',sprintf('[%.3g %.3g]',dx,dy));
        end

        function UpdateOutputFilename(app)
            % Generate the file name
            if (~isempty(app.outputPrefix) && ~isempty(app.outputSubject) && ...
                    ~isempty(app.outputDate) && ~isempty(app.outputSuffix) )
                app.A.outputFile = strcat(app.outputPrefix,'_',app.outputSubject,...
                    '_',app.outputDate,'_',app.outputSuffix,'.mat');
                set(app.OutputFile,'Text',app.A.outputFile);
                % If the file name already exists, provide a warning that data will be
                % overwritten
                if isfile(fullfile(app.outputPath,app.A.outputFile))
                    w=warndlg('File exists. Choose an unused suffix for a new recording.');
                    set(w,'Position',[441.75 -183 270.75 75.75]);
                end
                % Note that a new output file is being used. For example, someone might
                % want to be sure the trials list is started over if the output file name
                % changes. Currently I don't have any protocols implementing this.
                app.A.newOutput = 1;
            else
                if ( ~isempty(app.outputSubject) && ~strcmp(app.outputSubject,'none') )
                    %****** then it should be possible to initialize a protocol with name
                    set(app.SettingsPanel,'Visible', 1);
                    if ~isfile(fullfile(app.settingsPath,app.settingsFile))
                        set(app.Initialize,'Enable', 0);
                        tstring = 'Please select a settings file...';
                    else
                        set(app.Initialize,'Enable', 1);
                        tstring = 'Ready to initialize protocol...';
                    end
                    % Update GUI status
                    set(app.StatusText,'Text',tstring);
                    %*******************************************
                end
            end
            

        
        end
      
    end


    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            % Ensure that the app appears on screen when run
            movegui(app.MarmoV6UIFigure, 'onscreen');
            
        
            %%%%% IMPORTANT GROUNDWORK FOR THE GUI IS PLACED HERE %%%%%%%%%%%%%%%%%%%%%
        
            % GET SOME CRUCIAL DIRECTORIES -- THESE DIRECTORIES MUST EXIST!!
            % Present working directory, location of all GUIs
            app.taskPath = fileparts(mfilename('fullpath'));
            % Settings directory, settings files should be kept here
            app.settingsPath = fullfile(app.taskPath, 'Settings');
            % Output directory, all data will be saved here!
            app.outputPath = fullfile(app.taskPath, 'Output');
            % Support data directory, data to support MarmoV6 or its protocols can be
            % kept here unintrusively (e.g. eye calibration values or marmoset images)
            app.supportPath = fullfile(app.taskPath, 'SupportData');
            %****** start with no settings file
            app.settingsFile = 'none';
            set(app.SettingsFile,'Text',app.settingsFile);
        
        
            app.eyeTraceRadius = 15;
            % This C structure is never changed until a protocol is cleared or
            % MarmoV6 is exited, until then, it may be reset to the C values using
            % the ResetCalib callback.
        
            % CREATE THE STRUCTURES USED BY ALL PROTOCOLS
            app.A = struct; % Values necessary for protocols to run current trial
            app.S = struct; % Settings for the protocol, NOT changed while running
            app.P = struct; % Parameters for the current protocol, changeable
        
        
            % TODO: do we want to handle the images this way??
            app.SI = app.S;
            app.PI = struct;
        
            %****** AT SOME POINT THIS TASK CONTROL MAY INCLUDE EPHYS TIMING WRAPPER
            app.FC = marmoview.FrameControl();   % create generic task control
        
            % LOAD RIG SETTINGS TO S, THIS IS RELOADED FOR EACH PROTOCOL, SO IT SHOULD
            % BE LOCATED IN A DIRECTORY IN MATLAB'S PATH, I SUGGEST THE
            % 'MarmoV6\SupportFunctions' DIRECTORY
            app.outputSubject = 'none';
            S = MarmoViewRigSettings;
            S.subject = app.outputSubject;
            app.S = S;
        
        
        
            % Add in the plot handles to A in case handles isn't available
            % e.g. while running protocols)
            app.A.EyeTrace = app.EyeTrace;
            app.A.DataPlot1 = app.DataPlot1;
            app.A.DataPlot2 = app.DataPlot2;
            app.A.DataPlot3 = app.DataPlot3;
            app.A.DataPlot4 = app.DataPlot4;
            app.A.outputFile = 'none';
            app.recordingPath = '';
        
        
            % -------------------------------------------------------------------------
            % --- Inputs (e.g., eyetracking, treadmill, mouse, etc.)
            numInputs = numel(S.inputs);
            app.inputs = cell(numInputs,1);
        
            eyechecker=0;
            for i = 1:numInputs
                assert(isfield(S,S.inputs{i}),'Missing settings for input %s.',S.inputs{i});
                app.inputs{i} = marmoview.(app.S.inputs{i})(app.S.(app.S.inputs{i}));
        
                %cellfun
                if app.inputs{i}.UseAsEyeTracker
                    %Set up app.eyetrack for direct calls later
                    app.eyetrack=app.inputs{i};
                    app.eyetrackername=app.S.inputs{i};
                    eyechecker=eyechecker+1;
        
                    %Will load calibration after subject is entered
                end
            end
            assert(eyechecker==1,'Exactly one input must be the active eye tracker.')
        

        
        
            % -------------------------------------------------------------------------
            % --- Outputs (e.g., datapixx, synchronization routines, etc.)
            numOutputs = numel(S.outputs);
            app.outputs = cell(numOutputs,1);
            for i = 1:numOutputs
                assert(isfield(S,S.outputs{i}),'Missing settings for output %s.',S.outputs{i});
                app.outputs{i} = marmoview.(app.S.outputs{i})(app.S.(app.S.outputs{i}));
            end
        
            app.reward = marmoview.(app.S.feedback{1})(app.S.(app.S.feedback{1}));
            % TODO: Figure out best way to do this
        
            app.A.juiceVolume   = app.reward.volume;
            app.A.juiceUnits    = app.reward.units;
        
            app.A.juiceCounter = 0;

            app.runTask = false;
            app.stopTask = false;
            %******** New parameters for running background image
            app.runOneTrial = false;
            app.runImage = false;
            app.lastRunWasImage = false;
        
            % SET ACCESS TO GUI CONTROLS
            app.Initialize.Enable = 'Off';
            app.ClearSettings.Enable = 'Off';
            app.RunTrial.Enable = 'Off';
            app.PauseTrial.Enable = 'Off';
            app.FlipFrame.Enable = 'Off';
            app.Background_Image.Enable = 'Off';
            app.Calib_Screen.Enable = 'Off';
            app.ParameterPanel.Visible = 'Off';
            app.EyeTrackerPanel.Visible = 'Off';
            app.TaskPerformancePanel.Visible = 'Off';
            app.SettingsPanel.Visible = 'Off';
        
            % Force to select subject name first thing
            app.OutputPrefixEdit.Enable = false;
            app.OutputSubjectEdit.Value = 'none';
            app.outputSubject = 'none';
        
            app.OutputDateEdit.Enable = false;
            app.OutputSuffixEdit.Enable = false;
            %****** set names to empty for starting
            app.outputPrefix = [];
            app.outputDateEdit = [];
            app.outputSuffixEdit = [];
            %**************
            tstring = 'Please select SUBJECT to begin';
            app.StatusText.Text = tstring;

            % For the protocol title, note that no protocol has been loaded yet
            app.ProtocolTitle.Text = 'No protocol is loaded.';

            %TODO add back in functions
            % The task light is a neutral gray when no protocol is loaded
            ChangeLight(app, app.TaskLight,[.5 .5 .5]);
           % UpdateEyeText(app)
            
        end

        % Button pushed function: Background_Image
        function Background_ImageButtonPushed(app, eventdata)
            runImageTrial(app,eventdata,false);
        end

        function runImageTrial(app,eventdata,calibration)
            app.runImage = true;
            app.runOneTrial = true;
            restore = onCleanup(@() finishImageTrial(app,calibration));
            if calibration
                app.PRI.load_image_dir(fullfile('SupportData','ForagePoint'));
            end
            RunTrialButtonPushed(app,eventdata);
        end

        function finishImageTrial(app,calibration)
            app.runImage = false;
            app.runOneTrial = false;
            if calibration, app.PRI.load_image_dir(app.SI.ImageDirectory); end
        end

        % Value changed function: OutputSubjectEdit
        function OutputSubjectEditValueChanged(app, event)
            value = app.OutputSubjectEdit.Value;
            app.outputSubject = value;
            app.S.subject = value;
            UpdateOutputFilename(app);


            
            folder = fullfile(app.supportPath,'Calibrations');
            [values,app.calibFile] = marmoview.loadEyeCalibration( ...
                folder,app.eyetrackername,app.outputSubject);
            if isempty(values)
                app.C = app.eyetrack.calibinit(app.S);
            else
                app.C.dx = values.dx;
                app.C.dy = values.dy;
                app.C.c = values.c;
            end
            % Load calibration variables into the A structure to be changed if needed
            app.A.dx = app.C.dx;
            app.A.dy = app.C.dy;
            app.A.c = app.C.c;

            UpdateEyeText(app);
            app.shiftSize = str2double(get(app.ShiftSize,'Value'));
            app.gainSize = str2double(get(app.GainSize,'Value'));

        end

        % Button pushed function: Initialize
        function InitializeButtonPushed(app, event)
            args = {};
            isColorGabor = strcmpi(app.settingsFile,'Forage_ColorGaborium.m');
            if isColorGabor || strcmpi(app.settingsFile,'Forage_FullscreenColorGratings.m')
                observers = {'sweep','T_556_563','T_543_556','T_543_563','all','human'};
                choices = {'Red-green phenotype sweep','Marmoset 556/563 nm (Delta 7)', ...
                    'Marmoset 543/556 nm (Delta 13)','Marmoset 543/563 nm (Delta 20)', ...
                    'All three marmoset trichromats','Human LMS'};
                if isColorGabor
                    observers(1) = [];
                    choices(1) = [];
                end
                [idx,ok] = listdlg('SelectionMode','single','ListSize',[340 145], ...
                    'PromptString','Choose the color observer before calibration', ...
                    'ListString',choices);
                if ~ok, return; end
                args = observers(idx);
            end
            % Resolve settings before opening a display or disabling controls.
            try
                [settings,params] = marmoview.loadSettings(app.settingsPath,app.settingsFile,args{:});
                [imageSettings,imageParams] = marmoview.loadSettings( ...
                    fullfile(app.taskPath,'Settings'),'BackImage.m');
            catch err
                uialert(app.MarmoV6UIFigure,err.message,'Protocol setup');
                return
            end

            % Update GUI status
            set(app.StatusText,'Text','Initializing...');
            % The task light is blue only during protocol initialization
            ChangeLight(app, app.TaskLight,[.2 .2 1]);
        
            % TURN OFF BUTTONS TO PREVENT FIDDLING DURING INITIALIZATION
            set(app.ChooseSettings,'Enable', 0);
            set(app.Initialize,'Enable', 0);
            set(app.OutputSubjectEdit,'Enable', 0); % subject already set
            % Effect these changes on the GUI immediately
            %guidata(hObject, handles); drawnow;
        
            app.S = settings;
            app.P = params;
            app.S.subject = app.outputSubject;
            app.SI = imageSettings;
            app.PI = imageParams;
            % Legacy protocols resolve SupportData relative to the project.
            cd(app.taskPath);

            % MOVE THE GUI OFF OF THE VISUAL STIMULUS SCREEN TO THE CONSOLE SCREEN
            % THIS IS CHANGED IN PROTOCOL SETTINGS AND IS NOT A NECESSARY SETTING
            if isfield(app.S,'guiLocation')
                set(app.MarmoV6UIFigure,'Position',app.S.guiLocation);
            end
        
            % SHOW THE PROTOCOL TITLE
            set(app.ProtocolTitle,'Text',app.S.protocolTitle);
        
            % OPEN THE PTB SCREEN
            app.A = marmoview.openScreen(app.S,app.A);
        
            app.PR = feval(app.S.protocol_class,app.A.window);
            app.PR.generate_trialsList(app.S,app.P);
            app.PR.initFunc(app.S,app.P);
            app.PRI = protocols.PR_BackImage(app.A.window);
            app.PRI.generate_trialsList(app.SI,app.PI);
            app.PRI.initFunc(app.SI,app.PI);

            % INITIALIZE THE TASK CONTROLLER FOR THE TRIAL
            app.FC.initialize(app.A.window, app.P, app.C, app.S);
        
            % SET UP THE OUTPUT PANEL
            % Get the output file name components
            app.outputPrefix = app.S.protocol;
            set(app.OutputPrefixEdit,'Value',app.outputPrefix);
            set(app.OutputSubjectEdit,'Value',app.outputSubject);
            app.outputDate = char(datetime('today', 'format', 'ddMMyy'));
            set(app.OutputDateEdit,'Value',app.outputDate);
            [app.A.outputFile,app.outputSuffix] = marmoview.nextRecordingName( ...
                app.outputPath,app.outputPrefix,app.outputSubject,app.outputDate);

            % --- initialize inputs
            % This should start recording on the eye trackers / make sure
            % synchronization is ready
            for i = 1:numel(app.inputs)
                app.inputs{i}.startfile(); %app.A.outputFile
            end
            
%             % initialize outputs
%             for i = 1:numel(app.outputs)
%                 app.outputs{i}.init(app);
%             end
        %
        
            % Show the file name on the GUI
            app.OutputSuffixEdit.Value = app.outputSuffix;
            app.OutputFile.Text = app.A.outputFile;
        
            % Note that a new output file is being used
            app.A.newOutput = 1;
        
            % SET UP THE PARAMETERS PANEL
            % Trial counting section of the parameters
            app.A.j = 1; app.A.finish = app.S.finish;
            app.TrialCountText.Text = ['Trial ' num2str(app.A.j-1)];
            app.TrialMaxText.Text = num2str(app.A.finish);
            app.TrialMaxEdit.Value = '';
        
            app.pNames = fieldnames(app.P);
            app.pList = cell(size(app.pNames));
            app.Parameters.ItemsData = [];
            refreshParameters(app);
            app.Parameters.ItemsData = 1:numel(app.pNames);
            if ~isempty(app.pNames)
                app.Parameters.Value = 1;
                showParameter(app);
            end

            % UPDATE ACCESS TO CONTROLS
            app.RunTrial.Enable = 'on';
            app.FlipFrame.Enable = 'On';
            app.ClearSettings.Enable ='On';
            app.ParameterPanel.Visible ='On';
            app.EyeTrackerPanel.Visible = 'On';
            app.OutputPanel.Visible = 'On';
            app.OutputSubjectEdit.Enable = 'Off';
            app.OutputPrefixEdit.Enable = 'Off';
            app.OutputDateEdit.Enable = 'Off';
            app.OutputSuffixEdit.Enable = 'Off';
            app.TaskPerformancePanel.Visible = 'On';
            app.Background_Image.Enable = 'On';
            app.Calib_Screen.Enable = 'On';
        
            %******* allow for graph zoom in and out
            app.GraphZoomIn.Enable = 'On';
            app.GraphZoomOut.Enable = 'On';
        
            %*******Blank the eyetrace plot
            h = app.EyeTrace;
            eyeRad = app.eyeTraceRadius;
            set(h,'NextPlot','Replace');
            plot(h,0,0,'+k','LineWidth',2);
            set(h,'NextPlot','Add');
            plot(h,[-eyeRad eyeRad],[0 0],'--','Color',[.5 .5 .5]);
            plot(h,[0 0],[-eyeRad eyeRad],'--','Color',[.5 .5 .5]);
            axis(h,[-eyeRad eyeRad -eyeRad eyeRad]);
            %*************************
        
       
        
            % UPDATE GUI STATUS
            set(app.StatusText,'Text','Protocol is ready to run trials.');
            % Now that a protocol is loaded (but not running), task light is red
            ChangeLight(app, app.TaskLight,[1 0 0]);
        
            % FINALLY, RESET THE JUICE COUNTER WHENEVER A NEW PROTOCOL IS LOADED
            app.A.juiceCounter = 0;
        
            % Bring gui to front, does this actually work?
            movegui(app.MarmoV6UIFigure, 'onscreen');

            % UPDATE HANDLES STRUCTURE
            %guidata(hObject,handles);
        end

        % Button pushed function: ChooseSettings
        function ChooseSettingsButtonPushed(app, event)
            %create a dummy figure so that uigetfile doesn't minimize our GUI
            decoy = figure('Position', [-100 -100 0 0]); 

            [file,folder] = uigetfile(fullfile(app.settingsPath,'*.m'));
            delete(decoy);
            if isequal(file,0), return; end
            app.settingsPath = folder;
            app.settingsFile = file;
            app.SettingsFile.Text = file;
            ready = ~strcmp(app.outputSubject,'none') && ~isempty(app.outputSubject);
            app.Initialize.Enable = ready;
            if ready
                tstring = 'Ready to initialize protocol...';
            else
                tstring = 'Please select SUBJECT NAME >>>';
            end

            % Regardless, update status
            set(app.StatusText,'Text',tstring);
        
            % Bring gui to front, should stay now that we aren't
            % changing directories. But still disappears!
            movegui(app.MarmoV6UIFigure, 'onscreen');
            
           
            % Update handles structure
            %guidata(hObject, handles);            
        end

        % Button pushed function: RunTrial
        function RunTrialButtonPushed(app, event)
            file = fullfile(app.outputPath,app.A.outputFile);
            try
                marmoview.prepareRecording(file,app.S,app.A.j);
                app.recordingPath = file;
            catch err
                uialert(app.MarmoV6UIFigure,err.message,'Recording setup');
                return
            end

            % Lock session settings while the trial loop owns the devices.
            app.runTask = true;
            app.lastRunWasImage = app.runImage;
            ChangeLight(app, app.TaskLight,[0 1 0]);
            app.RunTrial.Enable = 'Off';
            app.FlipFrame.Enable ='Off';
            app.Background_Image.Enable = 'Off';
            app.Calib_Screen.Enable = 'Off';
            app.CloseGui.Enable = 'Off';
            app.ClearSettings.Enable = 'Off';
            app.ChooseSettings.Enable = 'Off';
            app.Initialize.Enable = 'Off';
            app.OutputPrefixEdit.Enable = 'Off';
            app.OutputDateEdit.Enable = 'Off';
            app.OutputSuffixEdit.Enable = 'Off';
            app.Parameters.Enable = 'Off';
            app.TrialMaxEdit.Enable = 'Off';
            app.JuiceVolumeEdit.Enable = 'Off';
            app.ChooseSettings.Enable = 'Off';
            app.Initialize.Enable = 'Off';
            app.ParameterEdit.Enable = 'Off';
            if isfield(app.P,'InTrialCalib') && app.P.InTrialCalib==1
                EnableEyeCalibration(app,'On');
                app.GraphZoomIn.Enable = 'On';
                app.GraphZoomOut.Enable = 'On';
                UpdateEyeText(app);
            else
              EnableEyeCalibration(app,'Off');
              UpdateEyeText(app);
            end
            app.PauseTrial.Enable = 'On';

            % Pause inputs on both normal return and exception.
            pauseGuard = onCleanup(@() pauseInputs(app));
            for i = 1:numel(app.inputs)
                app.inputs{i}.unpause(app.inputs{i});
            end
            set(app.StatusText,'Text','Protocol trials are running.');
            app.A.juiceCounter = 0;

            % Snapshot session state. Process callback changes at explicit synchronization points.
            A = app.A;
            if ~app.runImage
                S = app.S;
                P = app.P;
            else
                S = app.SI;
                P = app.PI;
            end
            app.FC.update_eye_calib(A.c,A.dx,A.dy);
            app.FC.update_args_from_Pstruct(P);
            CorCount = 0;   % count consecutive correct trials (for BackImage interleaving)
            SetRunBack = 0; % flag for swapping to interleaved image trials and back

            % Trial loop. Only complete trials advance the recording index.
            while app.runTask && A.j <= A.finish

                % Interleaved images use their own settings and parameters.
                if isfield(app.P,'CycleBackImage')
                    if app.P.CycleBackImage > 0
                        if ~mod((CorCount+1),app.P.CycleBackImage)
                            app.runImage = true;
                            SetRunBack = 1;
                            S = app.SI;
                            P = app.PI;
                        end
                    end
                end

                % Save the generator state before the protocol selects its next trial.
                P.rng_before_trial = rng(); % save current state of the random number generator
                if app.runImage
                    PR = app.PRI;
                else
                    PR = app.PR;
                end
                P = PR.next_trial(S,P);
                if app.A.juiceVolume ~= A.juiceVolume
                    app.A.juiceVolume = A.juiceVolume;
                end
                pause(.001);

                % Prepare the state plot and identify time-sensitive states.
                [FP,TS] = PR.prep_run_trial();
                app.FC.set_task(FP,TS);  % load values into class for plotting (FP)
                app.eyetrack.readinput();
                [ex,ey] = app.eyetrack.getgaze();
                pupil = app.eyetrack.getpupil();

                % Synchronize device messages with the initial flip.
                STARTCLOCK = app.FC.prep_run_trial([ex,ey],pupil);
                STARTCLOCKTIME = GetSecs;
                for i=1:length(app.inputs)
                    app.inputs{i}.starttrial(STARTCLOCK,STARTCLOCKTIME);
                end
                for i=1:length(app.outputs)
                    app.outputs{i}.starttrial(STARTCLOCK,STARTCLOCKTIME);
                end

                % Frame loop. Keep file operations and parameter formatting outside this loop.
                rewardtimes = [];
                runloop = 1;
                screenTime = GetSecs;
                frameTime = (0.5/app.S.frameRate);
                holdrop = 0;
                dropreject = 0;
                while runloop

                    % Sample inputs against the state before the update.
                    state = PR.get_state();
                    for i=1:length(app.inputs)
                        app.inputs{i}.readinput(app.inputs{i});
                    end
                    [ex,ey] = app.eyetrack.getgaze();
                    pupil = app.eyetrack.getpupil();
                    [currentTime,x,y] = app.FC.grabeye_run_trial(state,[ex,ey],pupil);

                    % Let the protocol draw and let inputs contribute reward requests.
                    drop = PR.state_and_screen_update(currentTime,x,y,app.inputs);
                    for i=1:length(app.inputs)
                        drop = app.inputs{i}.afterFrame(currentTime, drop);
                    end

                    % Defer a reward when too little frame time remains.
                    if ( drop > 0)
                        holdrop = 1;
                        dropreject = 0;
                    end
                    if  (holdrop > 0)
                        droptime = GetSecs;
                        if ( (droptime-screenTime) < frameTime) || (dropreject > 12)
                            holdrop = 0;

                            % Frame loop. Keep file operations and parameter formatting outside this loop.
                            rewardtimes = [rewardtimes droptime];
                            app.reward.deliver();
                        else
                            dropreject = dropreject + 1
                        end
                    end

                    % Read the state again so the flip log reflects the image just drawn.
                    state = PR.get_state();

                    % Flip using the updated state. Only yield in non-critical states.
                    [updateGUI,screenTime] = app.FC.screen_update_run_trial(state);
                    if updateGUI
                        drawnow;  % regrettable that this has to be included to grab the pause button hit
                        A.c = app.A.c;
                        A.dx = app.A.dx;
                        A.dy = app.A.dy;
                        [A.c,A.dx,A.dy] ;
                        app.FC.update_eye_calib(A.c,A.dx,A.dy);
                    end
                    runloop = PR.continue_run_trial(screenTime);
                end

                % Blank the display before sending end-of-trial messages.
                ENDCLOCK = app.FC.last_screen_flip();   % set screen to gray, trial over, start ITI
                ENDCLOCKTIME = GetSecs;
                for i=1:length(app.inputs)
                    app.inputs{i}.endtrial((app.inputs{i}),ENDCLOCK,ENDCLOCKTIME);
                end
                for i=1:length(app.outputs)
                    app.outputs{i}.endtrial(ENDCLOCK,ENDCLOCKTIME);
                end

                % Let the protocol finish, then update the plots during the intertrial interval.
                Iti = PR.end_run_trial();
                itiStart = GetSecs;
                hold(app.EyeTrace,'off')
                PR.plot_trace(app); hold(app.EyeTrace,'on')%hold on; % command to plot on eye traces
                app.FC.plot_eye_trace_and_flips(app);  %plot the eye traces
                while (GetSecs < (itiStart + Iti))
                    drawnow;   % grab GUI events while running ITI interval
                end
                pause(.001);

                % Assemble the legacy trial record before advancing the counter.
                D = struct;
                D.P = P; % THE TRIAL PARAMETERS
                D.STARTCLOCKTIME = STARTCLOCKTIME;
                D.ENDCLOCKTIME = ENDCLOCKTIME;
                D.STARTCLOCK = STARTCLOCK;
                D.ENDCLOCK = ENDCLOCK;
                D.PR = PR.end_plots(P,A);   %if critical trial info save as D.PR
                if ~app.runImage
                    D.PR.name = app.S.protocol;
                    if (D.PR.error == 0)
                        CorCount = CorCount + 1;
                    end
                else
                    D.PR.name = 'BackImage';
                end
                D.eyeData = app.FC.upload_eyeData();
                [c,dx,dy] = app.FC.upload_C();
                D.c = c;
                D.dx = dx;
                D.dy = dy;
                D.rewardtimes = rewardtimes;    % log the time of juice pulses
                D.juiceButtonCount = app.A.juiceCounter;
                D.juiceVolume = app.A.juiceVolume;
                D.inputs = (app.inputs);
                D.outputs = (app.outputs);
                D.C=    app.C;
                app.A.c=app.FC.c;
                UpdateEyeText(app);
                UpdateEyePlot(app);

                % Commit the completed trial before publishing the next trial number.
                marmoview.appendTrial(file,S,A.j,D);
                clear D
                A.j = A.j+1;
                app.TrialCountText.Text = num2str(A.j-1);
                if ~app.runOneTrial
                    A.finish = app.A.finish;
                    app.TrialMaxText.Text = num2str(A.finish);
                end
                if app.A.juiceVolume ~= A.juiceVolume
                    fprintf(A.pump,['0 VOL ' num2str(A.juiceVolume/1000)]);
                    set(app.JuiceVolumeText,'Text',[num2str(A.juiceVolume) A.juiceUnits]);
                end

                % Return session state and protocol-specific changes to the GUI.
                app.A = A;
                if ~app.runImage
                    app.S = S;
                    app.P = P;
                else
                    app.SI = S;
                    app.PI = P;
                end

                % Restore the main protocol after an interleaved image.
                if (SetRunBack == 1)
                    app.runImage = false;
                    SetRunBack = 0;
                    S = app.S;
                    P = app.P;
                    CorCount = 0;
                end
                refreshParameters(app);
                pause(.001);
                if app.stopTask || app.runOneTrial
                    app.runTask = false;
                end
            end

            % Pause devices before re-enabling trial controls.
            clear pauseGuard
            refreshParameters(app);
            app.RunTrial.Enable = 'On';
            app.FlipFrame.Enable = 'On';
            app.Background_Image.Enable = 'On';
            app.Calib_Screen.Enable = 'On';
            app.CloseGui.Enable = 'On';
            app.ClearSettings.Enable = 'On';
            app.OutputPrefixEdit.Enable = 'Off';
            app.OutputDateEdit.Enable = 'Off';
            app.OutputSuffixEdit.Enable = 'Off';
            app.Parameters.Enable = 'On';
            app.TrialMaxEdit.Enable = 'On';
            app.JuiceVolumeEdit.Enable = 'On';
            app.ChooseSettings.Enable = 'Off';
            app.Initialize.Enable = 'Off';
            app.ParameterEdit.Enable = 'On';
            set(app.PauseTrial,'Enable','Off');
            UpdateEyeText(app);
            app.StatusText.Text = 'Protocol is ready to run trials.';
            ChangeLight(app, app.TaskLight,[1 0 0]);
        end

        function pauseInputs(app)
            app.runTask = false;
            app.stopTask = false;
            app.runImage = false;
            app.CloseGui.Enable = 'On';
            app.ClearSettings.Enable = 'On';
            app.PauseTrial.Enable = 'Off';
            for i = 1:numel(app.inputs)
                app.tryCleanup(class(app.inputs{i}),@() app.inputs{i}.pause());
            end
        end

        % Button pushed function: ClearSettings
        function ClearSettingsButtonPushed(app, event)
            % DISABLE RUNNING THINGS WHILE CLEARING
            app.RunTrial.Enable = 'Off';
            app.FlipFrame.Enable = 'Off';
            app.ClearSettings.Enable = 'Off';
            app.ChooseSettings.Enable = 'On';
            app.Initialize.Enable = 'On';
            app.OutputPanel.Visible = 'Off';
            app.ParameterPanel.Visible = 'Off';
            app.EyeTrackerPanel.Visible = 'Off';
            app.OutputPanel.Visible = 'Off';
            app.TaskPerformancePanel.Visible = 'Off';
            app.Background_Image.Enable = 'Off';
            app.Calib_Screen.Enable = 'Off';
            
            % Clear plots
            plot(app.DataPlot1,0,0,'+k');
            plot(app.DataPlot2,0,0,'+k');
            plot(app.DataPlot3,0,0,'+k');
            plot(app.DataPlot4,0,0,'+k');
            
            % Eye trace needs to be treated differently to maintain important
            % properties
            plot(app.EyeTrace,0,0,'+k');
            app.EyeTrace.UserData = 15; % 15 degrees of visual arc is default
            
            
            %INPUT/OUTPUT closefiles
            for i=1:length(app.inputs)
                app.inputs{i}.closefile();
            end
            
            for i=1:length(app.outputs)
                app.outputs{i}.closefile();
            end
            
            %****** ADDED VIA SHAUN **********
            %%% SC: eye posn data
            % tell ViewPoint to close the eye posn data file
            % TODO: fix eye tracker specific
            %     app.eyetrack.closefile();
            %*************************
            
            % DE-INITIALIZE PROTOCOL (remove screens or objects created on init)
            app.PR.closeFunc();  % de-initialize any objects
            app.PRI.closeFunc(); % close the back-ground image protocol
            app.lastRunWasImage = false;
            
            
            % REFORMAT DATA FILES TO CONDENSED STRUCT
            CondenseAppendedData(app)
            
            % Close all screens from ptb
            sca;
            
            % Save the eye calibration values at closing time to the MarmoViewLastCalib
            c = app.A.c;
            dx = app.A.dx;
            dy = app.A.dy;
            
            % TODO: how do we want to handle calibration?
            %     if ~app.S.DummyEye
            %         save([app.supportPath 'MarmoViewLastCalib.mat'],'c','dx','dy');
            %     end
            % Create a structure for A that maintains only basic values required
            % outside the protocol
            app.C.c = c; app.C.dx = dx; app.C.dy = dy;
            A = app.C;
            A.EyeTrace = app.EyeTrace;
            A.DataPlot1 = app.DataPlot1;
            A.DataPlot2 = app.DataPlot2;
            A.DataPlot3 = app.DataPlot3;
            A.DataPlot4 = app.DataPlot4;
            A.outputFile = 'none';
            app.recordingPath = '';
            
            % Reset structures
            app.A = A;
            app.S = MarmoViewRigSettings;
            app.S.subject = app.outputSubject;
            app.P = struct;
            app.SI = app.S;
            app.PI = struct;
            
            % If juice delivery volume was changed during the previous protocol,
            % return it to default. Also add the juice counter for the juice button.
            % fprintf(app.A.pump,['0 VOL ' num2str(app.S.pumpDefVol)]);
            % app.reward.volume = app.S.pumpDefVol; % milliliters
            app.A.juiceVolume = app.reward.volume;
            app.A.juiceCounter = 0;
            set(app.JuiceVolumeText,'Text',sprintf('%3i ul',app.A.juiceVolume));
            
            
            % RE-ENABLE CONTROLS
            app.ChooseSettings.Enable = 'On';
            % Initialize is only available if the settings file exists
            app.settingsFile = get(app.SettingsFile,'Text');
            if ~isfile(fullfile(app.settingsPath,app.settingsFile))
                app.Initialize.Enable = 'off';
                tstring = 'Please select a settings file...';
            else
                app.Initialize.Enable = 'on';
                tstring = 'Ready to initialize protocol...';
            end
            % Update GUI status
            app.StatusText.Text = tstring;
            % For the protocol title, note that no protocol is now loaded
            app.ProtocolTitle.Text = 'No protocol is loaded.';
            % The task light is a neutral gray when no protocol is loaded
            ChangeLight(app, app.TaskLight,[.5 .5 .5]);
            
            %****** RE-ENABLE THE SUBJECT ENTRY, in case want to change subject and
            %****** continue the program without closing MarmoV6 (should be rare)
            app.OutputPanel.Visible = 'On';
            app.OutputPrefixEdit.Enable = 'Off';
            app.OutputSubjectEdit.Enable = 'On';   %user can edit this!
            app.OutputDateEdit.Enable = 'Off';
            app.OutputSuffixEdit.Enable = 'Off';
        end

        % Button pushed function: PauseTrial
        function PauseTrialButtonPushed(app, event)
            % Pause button can also act as an unpause button
            if ~app.stopTask
                app.stopTask = true;
                % SET TASK LIGHT TO ORANGE
                ChangeLight(app, app.TaskLight,[.9 .7 .2]);
            end
        end

        % Button pushed function: CloseGui
        function shutdownSession(app)
            % Finish independent cleanup steps even if one device disconnects.
            app.tryCleanup('display',@() sca());
            CondenseAppendedData(app);
            app.tryCleanup('reward report',@() app.reward.report());
            app.tryCleanup('reward device',@() delete(app.reward));
            app.reward = NaN;
            if isfield(app.A,'c')
                app.tryCleanup('eye calibration',@() saveCalibration(app));
            end
            for i = 1:numel(app.inputs)
                app.tryCleanup(class(app.inputs{i}),@() app.inputs{i}.close());
            end
            for i = 1:numel(app.outputs)
                app.tryCleanup(class(app.outputs{i}),@() app.outputs{i}.close());
            end
            app.tryCleanup('IOPort',@() IOPort('CloseAll'));
        end

        function saveCalibration(app)
            folder = fullfile(app.supportPath,'Calibrations');
            if ~isfolder(folder), mkdir(folder); end
            name = [app.eyetrackername '_' app.outputSubject '_Calib.mat'];
            c = app.A.c;
            dx = app.A.dx;
            dy = app.A.dy;
            save(fullfile(folder,name),'c','dx','dy');
        end

        function tryCleanup(~,label,action)
            try
                action();
            catch err
                warning('MarmoV6:CleanupFailed','Could not finish %s. %s',label,err.message);
            end
        end

        function CloseGuiButtonPushed(app, event)
            shutdownSession(app);
            % Close the gui window
            close(app.MarmoV6UIFigure);
        end

        % Button pushed function: Calib_Screen
        function Calib_ScreenButtonPushed(app, eventdata)
            runImageTrial(app,eventdata,true);
        end

        % Button pushed function: CenterEye
        function CenterEyeButtonPushed(app, event)
            [x,y] = app.eyetrack.getgaze();
            app.A.c = [x,y];
            %guidata(hObject,handles);
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: FlipFrame
        function FlipFrameButtonPushed(app, event)
            % If a bkgd parameter exists, flip frame with background color value
            if isfield(app.P,'bkgd')
                Screen('FillRect',app.A.window,uint8(app.P.bkgd));
            end
            Screen('Flip',app.A.window);
        end

        % Value changed function: ParameterEdit
        function ParameterEditValueChanged(app, event)
            index = app.Parameters.Value;
            if isempty(index), return; end
            name = app.pNames{index};
            [value,ok] = marmoview.parseParameter(app.ParameterEdit.Value);
            if ok
                app.P.(name) = value;
                if ~app.runTask, refreshParameters(app); end
            else
                showParameter(app);
                app.StatusText.Text = ['Invalid numeric value for ' name '. Previous value retained.'];
            end
        end

        function ParametersValueChanged(app, event)
            showParameter(app);
        end

        % Button pushed function: GiveJuice
        function GiveJuiceButtonPushed(app, event)
                app.reward.deliver();
                app.A.juiceCounter = app.A.juiceCounter + 1;
        end

        % Value changed function: JuiceVolumeEdit
        function JuiceVolumeEditValueChanged(app, event)
            vol=app.JuiceVolumeEdit.Value;
            volUL = str2double(vol);
            if ~isreal(volUL) || ~isfinite(volUL) || volUL<0
                app.JuiceVolumeEdit.Value = num2str(app.A.juiceVolume);
                return
            end
        
            % fprintf(app.A.pump,['0 VOL ' volML]);
            app.reward.volume = volUL; % milliliters
            if app.S.solenoid
                %set(app.JuiceVolumeText.Text,'String',[vol ' ms']); % displayed in microliters!!
                app.JuiceVolumeText.Text=[vol ' ms'];
            else
                %set(app.JuiceVolumeText.Text,'String',[vol ' ul']);
                app.JuiceVolumeText.Text=[vol ' ul'];
            end
            %set(hObject,'String',''); % why?
            app.A.juiceVolume = volUL; % <-- A.juiceVolume should *always* be in milliliters!
            
        end

        % Button pushed function: GainDownX
        function GainDownXButtonPushed(app, event)
            app.A.dx = (1+app.gainSize)*app.A.dx;
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: GainUpX
        function GainUpXButtonPushed(app, event)
            % Note we divide by dx, so reducing dx increases gain
            app.A.dx = (1-app.gainSize)*app.A.dx;
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: GainDownY
        function GainDownYButtonPushed(app, event)
            app.A.dy = (1+app.gainSize)*app.A.dy;
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: GainUpY
        function GainUpYButtonPushed(app, event)
            app.A.dy = (1-app.gainSize)*app.A.dy;
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Value changed function: GainSize
        function GainSizeValueChanged(app, event)
            value = str2double(app.GainSize.Value);
            if isreal(value) && isfinite(value)
                app.gainSize = value;
            else
                app.GainSize.Value = num2str(app.gainSize);
            end
        end

        % Button pushed function: GraphZoomIn
        function GraphZoomInButtonPushed(app, event)
                % hObject    handle to GraphZoomIn (see GCBO)
                % eventdata  reserved - to be defined in a future version of MATLAB
                % handles    structure with handles and user data (see GUIDATA)
                if app.eyeTraceRadius > 2.5
                    app.eyeTraceRadius = app.eyeTraceRadius-2.5;
                end
                %guidata(hObject,handles);
                UpdateEyePlot(app);            
        end

        % Button pushed function: GraphZoomOut
        function GraphZoomOutButtonPushed(app, event)
                % hObject    handle to GraphZoomOut (see GCBO)
                % eventdata  reserved - to be defined in a future version of MATLAB
                % handles    structure with handles and user data (see GUIDATA)
                if app.eyeTraceRadius < 30
                    app.eyeTraceRadius = app.eyeTraceRadius+2.5;
                end
                %guidata(hObject,handles);
                UpdateEyePlot(app);            
        end

        % Value changed function: OutputDateEdit
        function OutputDateEditValueChanged(app, event)
            app.outputDate = app.OutputDateEdit.Value;
            UpdateOutputFilename(app);
            %guidata(hObject,handles);            
        end

        % Value changed function: OutputSuffixEdit
        function OutputSuffixEditValueChanged(app, event)
            app.outputSuffix = app.OutputSuffixEdit.Value;
            UpdateOutputFilename(app);           
        end

        % Value changed function: OutputPrefixEdit
        function OutputPrefixEditValueChanged(app, event)
            app.outputPrefix = app.OutputPrefixEdit.Value;
            UpdateOutputFilename(app);           
        end

        % Button pushed function: Refresh_Trials
        function Refresh_TrialsButtonPushed(app, event)
            %REBUILD A NEW TRIALS LIST FROM CURRENT PARAMS
            app.PR.generate_trialsList(app.S,app.P);
            % DE-INITIALIZE OBJECTS (may need to make new if Param changed)
            app.PR.closeFunc();
            % RE-INITIALIZE OBJECTS (may need to make new if Param changed)
            app.PR.initFunc(app.S,app.P);
        end

        % Button pushed function: ResetCalibration
        function ResetCalibrationButtonPushed(app, event)
            app.A.dx = app.C.dx;
            app.A.dy = app.C.dy;
            app.A.c = app.C.c;
            %guidata(hObject,handles);
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: ShiftRight
        function ShiftRightButtonPushed(app, event)
            app.A.c(1) = app.A.c(1) - ...
                app.shiftSize*app.A.dx*app.S.pixPerDeg;
            %guidata(hObject);
            %app.A.c(1)
            UpdateEyeText(app);
            UpdateEyePlot(app);            
        end

        % Button pushed function: ShiftLeft
        function ShiftLeftButtonPushed(app, event)
            app.A.c(1) = app.A.c(1) + ...
                app.shiftSize*app.A.dx*app.S.pixPerDeg;
            %guidata(hObject);
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: ShiftDown
        function ShiftDownButtonPushed(app, event)
            app.A.c(2) = app.A.c(2) + ...
                app.shiftSize*app.A.dy*app.S.pixPerDeg;
            %guidata(hObject);
            UpdateEyeText(app);
            UpdateEyePlot(app);
        end

        % Button pushed function: ShiftUp
        function ShiftUpButtonPushed(app, event)
            app.A.c(2) = app.A.c(2) - ...
                app.shiftSize*app.A.dy*app.S.pixPerDeg;
            %guidata(hObject);
            UpdateEyeText(app);
            UpdateEyePlot(app);            
        end

        % Value changed function: ShiftSize
        function ShiftSizeValueChanged(app, event)
            value = app.ShiftSize.Value;
            shiftSize = str2double(value);
            if isreal(shiftSize) && isfinite(shiftSize)
                app.shiftSize = shiftSize;
            else
                app.ShiftSize.Value = num2str(app.shiftSize);
            end
        end

        % Value changed function: slider_P4intensity
        function slider_P4intensityValueChanged(app, event)
            value = app.slider_P4intensity.Value;
            if isa(app.eyetrack, 'marmoview.eyetrack_ddpi')
                app.eyetrack.p4intensity = value;
                ddpiM('setP4Template', [app.eyetrack.p4intensity, app.eyetrack.p4radius]);
                fprintf('Setting P4 intensity to: %f\n',  app.eyetrack.p4intensity)
            end
        end

        % Value changed function: slider_P4radius
        function slider_P4radiusValueChanged(app, event)
            value = app.slider_P4radius.Value;
            if isa(app.eyetrack, 'marmoview.eyetrack_ddpi')
                app.eyetrack.p4radius = value;
                ddpiM('setP4Template', [app.eyetrack.p4intensity, app.eyetrack.p4radius]);
                fprintf('Setting P4 radius to: %f\n',  app.eyetrack.p4radius)
            end
        end

        % Button pushed function: ResetGUI
        function ResetGUIButtonPushed(app, event)
            shutdownSession(app);

            % Clear plots
            plot(app.DataPlot1,0,0,'+k');
            plot(app.DataPlot2,0,0,'+k');
            plot(app.DataPlot3,0,0,'+k');
            plot(app.DataPlot4,0,0,'+k');
            
            % Eye trace needs to be treated differently to maintain important
            % properties
            plot(app.EyeTrace,0,0,'+k');
            app.EyeTrace.UserData = 15; % 15 degrees of visual arc is default
            
            % Restart the gui window
            app.OutputSubjectEdit.Enable= "on";
            app.ChooseSettings.Enable= "on";
            startupFcn(app)
        end

        % Value changed function: TrialMaxEdit
        function TrialMaxEditValueChanged(app, event)
            value = app.TrialMaxEdit.Value;

            % Get the new count
            newFinal = round(str2double(value));
            % Make sure the new final trial is a positive integer
            if isreal(newFinal) && isfinite(newFinal) && newFinal > 0
                % Update the final trial
                app.A.finish = newFinal;
                % Set the count
                app.TrialMaxText.Text=num2str(newFinal);
            end
            % Clear the edit string
            app.TrialMaxEdit.Value='';
            
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Get the file path for locating images
            pathToMLAPP = fileparts(mfilename('fullpath'));

            % Create MarmoV6UIFigure and hide until all components are created
            app.MarmoV6UIFigure = uifigure('Visible', 'off');
            app.MarmoV6UIFigure.Position = [100 100 914 670];
            app.MarmoV6UIFigure.Name = 'MarmoV6';

            % Create Title
            app.Title = uilabel(app.MarmoV6UIFigure);
            app.Title.Tag = 'Title';
            app.Title.VerticalAlignment = 'top';
            app.Title.WordWrap = 'on';
            app.Title.FontSize = 18.6666666666667;
            app.Title.FontWeight = 'bold';
            app.Title.Position = [26 629 200 28];
            app.Title.Text = 'MarmoView  v.6';

            % Create ControlsPanel
            app.ControlsPanel = uibuttongroup(app.MarmoV6UIFigure);
            app.ControlsPanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.ControlsPanel.Title = 'Trial Control';
            app.ControlsPanel.Tag = 'ControlsPanel';
            app.ControlsPanel.FontWeight = 'bold';
            app.ControlsPanel.FontSize = 16;
            app.ControlsPanel.Position = [26 387 265 90];

            % Create TaskLight
            app.TaskLight = uiaxes(app.ControlsPanel);
            app.TaskLight.FontSize = 10.6666666666667;
            app.TaskLight.NextPlot = 'replace';
            app.TaskLight.Tag = 'TaskLight';
            app.TaskLight.Position = [-4 7 59 62];

            % Create RunTrial
            app.RunTrial = uibutton(app.ControlsPanel, 'push');
            app.RunTrial.ButtonPushedFcn = createCallbackFcn(app, @RunTrialButtonPushed, true);
            app.RunTrial.Tag = 'RunTrial';
            app.RunTrial.FontSize = 13.3333333333333;
            app.RunTrial.Position = [54 39 70 24];
            app.RunTrial.Text = 'Run';

            % Create PauseTrial
            app.PauseTrial = uibutton(app.ControlsPanel, 'push');
            app.PauseTrial.ButtonPushedFcn = createCallbackFcn(app, @PauseTrialButtonPushed, true);
            app.PauseTrial.Tag = 'PauseTrial';
            app.PauseTrial.FontSize = 13.3333333333333;
            app.PauseTrial.Position = [54 11 70 24];
            app.PauseTrial.Text = 'Pause';

            % Create GiveJuice
            app.GiveJuice = uibutton(app.ControlsPanel, 'push');
            app.GiveJuice.ButtonPushedFcn = createCallbackFcn(app, @GiveJuiceButtonPushed, true);
            app.GiveJuice.Tag = 'GiveJuice';
            app.GiveJuice.FontSize = 13.3333333333333;
            app.GiveJuice.Position = [132 39 70 24];
            app.GiveJuice.Text = 'Juice';

            % Create JuiceVolumeEdit
            app.JuiceVolumeEdit = uieditfield(app.ControlsPanel, 'text');
            app.JuiceVolumeEdit.ValueChangedFcn = createCallbackFcn(app, @JuiceVolumeEditValueChanged, true);
            app.JuiceVolumeEdit.Tag = 'JuiceVolumeEdit';
            app.JuiceVolumeEdit.HorizontalAlignment = 'center';
            app.JuiceVolumeEdit.FontSize = 13.3333333333333;
            app.JuiceVolumeEdit.Position = [211 41 41 22];

            % Create JuiceVolumeText
            app.JuiceVolumeText = uilabel(app.ControlsPanel);
            app.JuiceVolumeText.Tag = 'JuiceVolumeText';
            app.JuiceVolumeText.HorizontalAlignment = 'center';
            app.JuiceVolumeText.VerticalAlignment = 'top';
            app.JuiceVolumeText.WordWrap = 'on';
            app.JuiceVolumeText.FontSize = 13.3333333333333;
            app.JuiceVolumeText.Position = [206 18 52 18];
            app.JuiceVolumeText.Text = '10 ul';

            % Create FlipFrame
            app.FlipFrame = uibutton(app.ControlsPanel, 'push');
            app.FlipFrame.ButtonPushedFcn = createCallbackFcn(app, @FlipFrameButtonPushed, true);
            app.FlipFrame.Tag = 'FlipFrame';
            app.FlipFrame.FontSize = 13.3333333333333;
            app.FlipFrame.Position = [132 11 70 24];
            app.FlipFrame.Text = 'Flip Frame';

            % Create CloseGui
            app.CloseGui = uibutton(app.MarmoV6UIFigure, 'push');
            app.CloseGui.ButtonPushedFcn = createCallbackFcn(app, @CloseGuiButtonPushed, true);
            app.CloseGui.Tag = 'CloseGui';
            app.CloseGui.FontSize = 18.6666666666667;
            app.CloseGui.Position = [701 632 200 29];
            app.CloseGui.Text = {'Close MarmoView'; 'GUI'};

            % Create ProtocolTitle
            app.ProtocolTitle = uilabel(app.MarmoV6UIFigure);
            app.ProtocolTitle.Tag = 'ProtocolTitle';
            app.ProtocolTitle.VerticalAlignment = 'top';
            app.ProtocolTitle.WordWrap = 'on';
            app.ProtocolTitle.FontSize = 16;
            app.ProtocolTitle.FontWeight = 'bold';
            app.ProtocolTitle.FontColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.ProtocolTitle.Position = [26 602 265 22];
            app.ProtocolTitle.Text = 'Protocol Title';

            % Create SettingsPanel
            app.SettingsPanel = uipanel(app.MarmoV6UIFigure);
            app.SettingsPanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.SettingsPanel.Title = 'Settings File';
            app.SettingsPanel.Visible = 'off';
            app.SettingsPanel.Tag = 'SettingsPanel';
            app.SettingsPanel.FontWeight = 'bold';
            app.SettingsPanel.FontSize = 16;
            app.SettingsPanel.Position = [26 492 265 84];

            % Create ChooseSettings
            app.ChooseSettings = uibutton(app.SettingsPanel, 'push');
            app.ChooseSettings.ButtonPushedFcn = createCallbackFcn(app, @ChooseSettingsButtonPushed, true);
            app.ChooseSettings.Tag = 'ChooseSettings';
            app.ChooseSettings.FontSize = 13.3333333333333;
            app.ChooseSettings.Position = [5 5 75 24];
            app.ChooseSettings.Text = 'Browse';

            % Create Initialize
            app.Initialize = uibutton(app.SettingsPanel, 'push');
            app.Initialize.ButtonPushedFcn = createCallbackFcn(app, @InitializeButtonPushed, true);
            app.Initialize.Tag = 'Initialize';
            app.Initialize.FontSize = 13.3333333333333;
            app.Initialize.Position = [84 5 75 24];
            app.Initialize.Text = 'Initialize';

            % Create ClearSettings
            app.ClearSettings = uibutton(app.SettingsPanel, 'push');
            app.ClearSettings.ButtonPushedFcn = createCallbackFcn(app, @ClearSettingsButtonPushed, true);
            app.ClearSettings.Tag = 'ClearSettings';
            app.ClearSettings.FontSize = 13.3333333333333;
            app.ClearSettings.Position = [163 5 96 24];
            app.ClearSettings.Text = 'Save & Clear';

            % Create SettingsFile
            app.SettingsFile = uilabel(app.SettingsPanel);
            app.SettingsFile.Tag = 'SettingsFile';
            app.SettingsFile.VerticalAlignment = 'top';
            app.SettingsFile.WordWrap = 'on';
            app.SettingsFile.FontSize = 13.3333333333333;
            app.SettingsFile.Position = [10 36 232 18];
            app.SettingsFile.Text = 'SettingsFile.m';

            % Create Calib_Screen
            app.Calib_Screen = uibutton(app.SettingsPanel, 'push');
            app.Calib_Screen.ButtonPushedFcn = createCallbackFcn(app, @Calib_ScreenButtonPushed, true);
            app.Calib_Screen.Tag = 'Calib_Screen';
            app.Calib_Screen.FontSize = 10.6666666666667;
            app.Calib_Screen.Position = [140 35 40.8333333333333 23.2142857142857];
            app.Calib_Screen.Text = 'Calib';

            % Create Background_Image
            app.Background_Image = uibutton(app.SettingsPanel, 'push');
            app.Background_Image.ButtonPushedFcn = createCallbackFcn(app, @Background_ImageButtonPushed, true);
            app.Background_Image.Tag = 'Background_Image';
            app.Background_Image.FontSize = 10.6666666666667;
            app.Background_Image.Position = [188 35 69.1666666666667 23.2142857142857];
            app.Background_Image.Text = 'Backgrnd';

            % Create EyeTrackerPanel
            app.EyeTrackerPanel = uipanel(app.MarmoV6UIFigure);
            app.EyeTrackerPanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.EyeTrackerPanel.Title = 'Eye Tracker Control';
            app.EyeTrackerPanel.Visible = 'off';
            app.EyeTrackerPanel.Tag = 'EyeTrackerPanel';
            app.EyeTrackerPanel.FontWeight = 'bold';
            app.EyeTrackerPanel.FontSize = 16;
            app.EyeTrackerPanel.Position = [301 17 310 490];

            % Create EyeTrace
            app.EyeTrace = uiaxes(app.EyeTrackerPanel);
            app.EyeTrace.XLim = [-15 15];
            app.EyeTrace.YLim = [-15 15];
            app.EyeTrace.XDir = 'reverse'; 
            app.EyeTrace.YDir ="reverse";
            app.EyeTrace.FontSize = 12;
            app.EyeTrace.NextPlot = 'replace';
            app.EyeTrace.BusyAction = 'cancel';
            app.EyeTrace.Tag = 'EyeTrace';
            app.EyeTrace.Position = [28 230 242 208];

            % Create ShiftRight
            app.ShiftRight = uibutton(app.EyeTrackerPanel, 'push');
            app.ShiftRight.ButtonPushedFcn = createCallbackFcn(app, @ShiftRightButtonPushed, true);
            app.ShiftRight.Tag = 'ShiftRight';
            app.ShiftRight.FontSize = 18.6666666666667;
            app.ShiftRight.Position = [107 124 34 34];
            app.ShiftRight.Text = 'R';

            % Create ShiftLeft
            app.ShiftLeft = uibutton(app.EyeTrackerPanel, 'push');
            app.ShiftLeft.ButtonPushedFcn = createCallbackFcn(app, @ShiftLeftButtonPushed, true);
            app.ShiftLeft.Tag = 'ShiftLeft';
            app.ShiftLeft.FontSize = 18.6666666666667;
            app.ShiftLeft.Position = [36 125 34 34];
            app.ShiftLeft.Text = 'L';

            % Create ShiftDown
            app.ShiftDown = uibutton(app.EyeTrackerPanel, 'push');
            app.ShiftDown.ButtonPushedFcn = createCallbackFcn(app, @ShiftDownButtonPushed, true);
            app.ShiftDown.Tag = 'ShiftDown';
            app.ShiftDown.FontSize = 18.6666666666667;
            app.ShiftDown.Position = [72 87 34 34];
            app.ShiftDown.Text = 'D';

            % Create ShiftUp
            app.ShiftUp = uibutton(app.EyeTrackerPanel, 'push');
            app.ShiftUp.ButtonPushedFcn = createCallbackFcn(app, @ShiftUpButtonPushed, true);
            app.ShiftUp.Tag = 'ShiftUp';
            app.ShiftUp.FontSize = 18.6666666666667;
            app.ShiftUp.Position = [72 159 34 34];
            app.ShiftUp.Text = 'U';

            % Create ShiftSize
            app.ShiftSize = uieditfield(app.EyeTrackerPanel, 'text');
            app.ShiftSize.ValueChangedFcn = createCallbackFcn(app, @ShiftSizeValueChanged, true);
            app.ShiftSize.Tag = 'ShiftSize';
            app.ShiftSize.HorizontalAlignment = 'center';
            app.ShiftSize.FontSize = 10.6666666666667;
            app.ShiftSize.Position = [73 126 32 30];
            app.ShiftSize.Value = '.2';

            % Create text2
            app.text2 = uilabel(app.EyeTrackerPanel);
            app.text2.Tag = 'text2';
            app.text2.HorizontalAlignment = 'center';
            app.text2.VerticalAlignment = 'top';
            app.text2.WordWrap = 'on';
            app.text2.FontSize = 13.3333333333333;
            app.text2.Position = [24 209 98 18];
            app.text2.Text = 'Shift Eye Center';

            % Create text7
            app.text7 = uilabel(app.EyeTrackerPanel);
            app.text7.Tag = 'text7';
            app.text7.HorizontalAlignment = 'center';
            app.text7.VerticalAlignment = 'top';
            app.text7.WordWrap = 'on';
            app.text7.FontSize = 13.3333333333333;
            app.text7.Position = [183 210 111 18];
            app.text7.Text = 'Change Eye Gain';

            % Create GainUpX
            app.GainUpX = uibutton(app.EyeTrackerPanel, 'push');
            app.GainUpX.ButtonPushedFcn = createCallbackFcn(app, @GainUpXButtonPushed, true);
            app.GainUpX.Tag = 'GainUpX';
            app.GainUpX.FontSize = 18.6666666666667;
            app.GainUpX.Position = [239 123 34 34];
            app.GainUpX.Text = '+';

            % Create GainDownX
            app.GainDownX = uibutton(app.EyeTrackerPanel, 'push');
            app.GainDownX.ButtonPushedFcn = createCallbackFcn(app, @GainDownXButtonPushed, true);
            app.GainDownX.Tag = 'GainDownX';
            app.GainDownX.FontSize = 18.6666666666667;
            app.GainDownX.Position = [168 125 34 34];
            app.GainDownX.Text = '-';

            % Create GainDownY
            app.GainDownY = uibutton(app.EyeTrackerPanel, 'push');
            app.GainDownY.ButtonPushedFcn = createCallbackFcn(app, @GainDownYButtonPushed, true);
            app.GainDownY.Tag = 'GainDownY';
            app.GainDownY.FontSize = 18.6666666666667;
            app.GainDownY.Position = [204 87 34 34];
            app.GainDownY.Text = '-';

            % Create GainUpY
            app.GainUpY = uibutton(app.EyeTrackerPanel, 'push');
            app.GainUpY.ButtonPushedFcn = createCallbackFcn(app, @GainUpYButtonPushed, true);
            app.GainUpY.Tag = 'GainUpY';
            app.GainUpY.FontSize = 18.6666666666667;
            app.GainUpY.Position = [204 159 34 34];
            app.GainUpY.Text = '+';

            % Create GainSize
            app.GainSize = uieditfield(app.EyeTrackerPanel, 'text');
            app.GainSize.ValueChangedFcn = createCallbackFcn(app, @GainSizeValueChanged, true);
            app.GainSize.Tag = 'GainSize';
            app.GainSize.HorizontalAlignment = 'center';
            app.GainSize.FontSize = 10.6666666666667;
            app.GainSize.Position = [205 126 32 30];
            app.GainSize.Value = '.05';

            % Create CalibFilename
            app.CalibFilename = uilabel(app.EyeTrackerPanel);
            app.CalibFilename.Tag = 'CalibFilename';
            app.CalibFilename.HorizontalAlignment = 'right';
            app.CalibFilename.VerticalAlignment = 'top';
            app.CalibFilename.WordWrap = 'on';
            app.CalibFilename.FontSize = 13.3333333333333;
            app.CalibFilename.Position = [41 8 193 17];
            app.CalibFilename.Text = 'CalibFilename';

            % Create CenterEye
            app.CenterEye = uibutton(app.EyeTrackerPanel, 'push');
            app.CenterEye.ButtonPushedFcn = createCallbackFcn(app, @CenterEyeButtonPushed, true);
            app.CenterEye.Tag = 'CenterEye';
            app.CenterEye.FontSize = 16;
            app.CenterEye.Position = [120 177 73 27];
            app.CenterEye.Text = 'Center';

            % Create CenterText
            app.CenterText = uilabel(app.EyeTrackerPanel);
            app.CenterText.Tag = 'CenterText';
            app.CenterText.HorizontalAlignment = 'center';
            app.CenterText.VerticalAlignment = 'top';
            app.CenterText.WordWrap = 'on';
            app.CenterText.FontSize = 10.6666666666667;
            app.CenterText.Position = [107 102 78 15];
            app.CenterText.Text = '[cx, cy]';

            % Create GainText
            app.GainText = uilabel(app.EyeTrackerPanel);
            app.GainText.Tag = 'GainText';
            app.GainText.HorizontalAlignment = 'center';
            app.GainText.VerticalAlignment = 'top';
            app.GainText.WordWrap = 'on';
            app.GainText.FontSize = 10.6666666666667;
            app.GainText.Position = [107 88 78 14];
            app.GainText.Text = '[dx, dy]';

            % Create ResetCalibration
            app.ResetCalibration = uibutton(app.EyeTrackerPanel, 'push');
            app.ResetCalibration.ButtonPushedFcn = createCallbackFcn(app, @ResetCalibrationButtonPushed, true);
            app.ResetCalibration.Tag = 'ResetCalibration';
            app.ResetCalibration.FontSize = 13.3333333333333;
            app.ResetCalibration.Position = [247 4 52 25];
            app.ResetCalibration.Text = 'Reset';

            % Create text29
            app.text29 = uilabel(app.EyeTrackerPanel);
            app.text29.Tag = 'text29';
            app.text29.HorizontalAlignment = 'center';
            app.text29.VerticalAlignment = 'top';
            app.text29.WordWrap = 'on';
            app.text29.FontSize = 13.3333333333333;
            app.text29.Position = [110 437 90 21.6666666666666];
            app.text29.Text = 'Graph Zoom';

            % Create GraphZoomIn
            app.GraphZoomIn = uibutton(app.EyeTrackerPanel, 'push');
            app.GraphZoomIn.ButtonPushedFcn = createCallbackFcn(app, @GraphZoomInButtonPushed, true);
            app.GraphZoomIn.Tag = 'GraphZoomIn';
            app.GraphZoomIn.FontSize = 13.3333333333333;
            app.GraphZoomIn.Position = [203 434 50.8333333333333 26];
            app.GraphZoomIn.Text = 'in';

            % Create GraphZoomOut
            app.GraphZoomOut = uibutton(app.EyeTrackerPanel, 'push');
            app.GraphZoomOut.ButtonPushedFcn = createCallbackFcn(app, @GraphZoomOutButtonPushed, true);
            app.GraphZoomOut.Tag = 'GraphZoomOut';
            app.GraphZoomOut.FontSize = 13.3333333333333;
            app.GraphZoomOut.Position = [60 434 45 26];
            app.GraphZoomOut.Text = 'out';

            % Create text30
            app.text30 = uilabel(app.EyeTrackerPanel);
            app.text30.Tag = 'text30';
            app.text30.HorizontalAlignment = 'center';
            app.text30.VerticalAlignment = 'top';
            app.text30.WordWrap = 'on';
            app.text30.FontSize = 13.3333333333333;
            app.text30.Position = [4 60 72.5 16.7142857142857];
            app.text30.Text = 'P4 intensity';

            % Create slider_P4intensity
            app.slider_P4intensity = uislider(app.EyeTrackerPanel);
            app.slider_P4intensity.Limits = [1 255];
            app.slider_P4intensity.MajorTicks = [];
            app.slider_P4intensity.ValueChangedFcn = createCallbackFcn(app, @slider_P4intensityValueChanged, true);
            app.slider_P4intensity.MinorTicks = [];
            app.slider_P4intensity.Tag = 'slider_P4intensity';
            app.slider_P4intensity.FontSize = 13.3333333333333;
            app.slider_P4intensity.Position = [80 60 152.5 3];
            app.slider_P4intensity.Value = 200;

            % Create slider_P4radius
            app.slider_P4radius = uislider(app.EyeTrackerPanel);
            app.slider_P4radius.Limits = [0.1 7];
            app.slider_P4radius.MajorTicks = [];
            app.slider_P4radius.ValueChangedFcn = createCallbackFcn(app, @slider_P4radiusValueChanged, true);
            app.slider_P4radius.MinorTicks = [];
            app.slider_P4radius.Tag = 'slider_P4radius';
            app.slider_P4radius.FontSize = 13.3333333333333;
            app.slider_P4radius.Position = [79 31 152.5 3];
            app.slider_P4radius.Value = 0.3;

            % Create text31
            app.text31 = uilabel(app.EyeTrackerPanel);
            app.text31.Tag = 'text31';
            app.text31.HorizontalAlignment = 'center';
            app.text31.VerticalAlignment = 'top';
            app.text31.WordWrap = 'on';
            app.text31.FontSize = 13.3333333333333;
            app.text31.Position = [4 30 60 16.7142857142857];
            app.text31.Text = 'P4 radius';

            % Create OutputPanel
            app.OutputPanel = uipanel(app.MarmoV6UIFigure);
            app.OutputPanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.OutputPanel.Title = 'Output File';
            app.OutputPanel.Tag = 'OutputPanel';
            app.OutputPanel.FontWeight = 'bold';
            app.OutputPanel.FontSize = 16;
            app.OutputPanel.Position = [301 517 310 112];

            % Create OutputPrefixEdit
            app.OutputPrefixEdit = uieditfield(app.OutputPanel, 'text');
            app.OutputPrefixEdit.ValueChangedFcn = createCallbackFcn(app, @OutputPrefixEditValueChanged, true);
            app.OutputPrefixEdit.Tag = 'OutputPrefixEdit';
            app.OutputPrefixEdit.HorizontalAlignment = 'center';
            app.OutputPrefixEdit.FontSize = 13.3333333333333;
            app.OutputPrefixEdit.Position = [66 42 80 22];

            % Create OutputSubjectEdit
            app.OutputSubjectEdit = uieditfield(app.OutputPanel, 'text');
            app.OutputSubjectEdit.ValueChangedFcn = createCallbackFcn(app, @OutputSubjectEditValueChanged, true);
            app.OutputSubjectEdit.Tag = 'OutputSubjectEdit';
            app.OutputSubjectEdit.HorizontalAlignment = 'center';
            app.OutputSubjectEdit.FontSize = 13.3333333333333;
            app.OutputSubjectEdit.Position = [66 16 80 22];

            % Create OutputDateEdit
            app.OutputDateEdit = uieditfield(app.OutputPanel, 'text');
            app.OutputDateEdit.ValueChangedFcn = createCallbackFcn(app, @OutputDateEditValueChanged, true);
            app.OutputDateEdit.Tag = 'OutputDateEdit';
            app.OutputDateEdit.HorizontalAlignment = 'center';
            app.OutputDateEdit.FontSize = 13.3333333333333;
            app.OutputDateEdit.Position = [205 40 80 24];

            % Create OutputSuffixEdit
            app.OutputSuffixEdit = uieditfield(app.OutputPanel, 'text');
            app.OutputSuffixEdit.ValueChangedFcn = createCallbackFcn(app, @OutputSuffixEditValueChanged, true);
            app.OutputSuffixEdit.Tag = 'OutputSuffixEdit';
            app.OutputSuffixEdit.HorizontalAlignment = 'center';
            app.OutputSuffixEdit.FontSize = 13.3333333333333;
            app.OutputSuffixEdit.Position = [205 16 80 22];

            % Create OutputPrefixLabel
            app.OutputPrefixLabel = uilabel(app.OutputPanel);
            app.OutputPrefixLabel.Tag = 'OutputPrefixLabel';
            app.OutputPrefixLabel.HorizontalAlignment = 'right';
            app.OutputPrefixLabel.VerticalAlignment = 'top';
            app.OutputPrefixLabel.WordWrap = 'on';
            app.OutputPrefixLabel.FontSize = 13.3333333333333;
            app.OutputPrefixLabel.Position = [12 43 52 18];
            app.OutputPrefixLabel.Text = 'Prefix:';

            % Create OutputSubjectLabel
            app.OutputSubjectLabel = uilabel(app.OutputPanel);
            app.OutputSubjectLabel.Tag = 'OutputSubjectLabel';
            app.OutputSubjectLabel.HorizontalAlignment = 'right';
            app.OutputSubjectLabel.VerticalAlignment = 'top';
            app.OutputSubjectLabel.WordWrap = 'on';
            app.OutputSubjectLabel.FontSize = 13.3333333333333;
            app.OutputSubjectLabel.Position = [12 17 52 18];
            app.OutputSubjectLabel.Text = 'Subject:';

            % Create OutputDateLabel
            app.OutputDateLabel = uilabel(app.OutputPanel);
            app.OutputDateLabel.Tag = 'OutputDateLabel';
            app.OutputDateLabel.HorizontalAlignment = 'right';
            app.OutputDateLabel.VerticalAlignment = 'top';
            app.OutputDateLabel.WordWrap = 'on';
            app.OutputDateLabel.FontSize = 13.3333333333333;
            app.OutputDateLabel.Position = [163 42 39 18];
            app.OutputDateLabel.Text = 'Date:';

            % Create OutputSuffixLabel
            app.OutputSuffixLabel = uilabel(app.OutputPanel);
            app.OutputSuffixLabel.Tag = 'OutputSuffixLabel';
            app.OutputSuffixLabel.HorizontalAlignment = 'right';
            app.OutputSuffixLabel.VerticalAlignment = 'top';
            app.OutputSuffixLabel.WordWrap = 'on';
            app.OutputSuffixLabel.FontSize = 13.3333333333333;
            app.OutputSuffixLabel.Position = [163 17 39 18];
            app.OutputSuffixLabel.Text = 'Suffix:';

            % Create OutputFile
            app.OutputFile = uilabel(app.OutputPanel);
            app.OutputFile.Tag = 'OutputFile';
            app.OutputFile.VerticalAlignment = 'top';
            app.OutputFile.WordWrap = 'on';
            app.OutputFile.FontSize = 13.3333333333333;
            app.OutputFile.Position = [10 69 284 18];
            app.OutputFile.Text = 'OutputFile.mat';

            % Create TaskPerformancePanel
            app.TaskPerformancePanel = uipanel(app.MarmoV6UIFigure);
            app.TaskPerformancePanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.TaskPerformancePanel.Title = 'Task Performance';
            app.TaskPerformancePanel.Visible = 'off';
            app.TaskPerformancePanel.Tag = 'TaskPerformancePanel';
            app.TaskPerformancePanel.FontWeight = 'bold';
            app.TaskPerformancePanel.FontSize = 16;
            app.TaskPerformancePanel.Position = [621 17 280 612];

            % Create DataPlot1
            app.DataPlot1 = uiaxes(app.TaskPerformancePanel);
            app.DataPlot1.FontSize = 10.6666666666667;
            app.DataPlot1.NextPlot = 'replace';
            app.DataPlot1.Tag = 'DataPlot1';
            app.DataPlot1.Position = [36 433 226 69];

            % Create DataPlot2
            app.DataPlot2 = uiaxes(app.TaskPerformancePanel);
            app.DataPlot2.FontSize = 12;
            app.DataPlot2.NextPlot = 'replace';
            app.DataPlot2.Tag = 'DataPlot2';
            app.DataPlot2.Position = [36 238 224 191];

            % Create DataPlot3
            app.DataPlot3 = uiaxes(app.TaskPerformancePanel);
            app.DataPlot3.FontSize = 12;
            app.DataPlot3.NextPlot = 'replace';
            app.DataPlot3.Tag = 'DataPlot3';
            app.DataPlot3.Position = [36 67 227 191];

            % Create DataPlot4
            app.DataPlot4 = uiaxes(app.TaskPerformancePanel);
            app.DataPlot4.FontSize = 10.6666666666667;
            app.DataPlot4.NextPlot = 'replace';
            app.DataPlot4.Tag = 'DataPlot4';
            app.DataPlot4.Position = [44 511 191 61];

            % Create StatusText
            app.StatusText = uilabel(app.MarmoV6UIFigure);
            app.StatusText.Tag = 'StatusText';
            app.StatusText.VerticalAlignment = 'top';
            app.StatusText.WordWrap = 'on';
            app.StatusText.FontSize = 16;
            app.StatusText.FontWeight = 'bold';
            app.StatusText.FontColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.StatusText.Position = [26 575 265 22];
            app.StatusText.Text = 'Protocol Status';

            % Create AuthorText
            app.AuthorText = uilabel(app.MarmoV6UIFigure);
            app.AuthorText.Tag = 'AuthorText';
            app.AuthorText.VerticalAlignment = 'top';
            app.AuthorText.WordWrap = 'on';
            app.AuthorText.FontSize = 10.6666666666667;
            app.AuthorText.FontWeight = 'bold';
            app.AuthorText.FontAngle = 'italic';
            app.AuthorText.Position = [311 633 190 21];
            app.AuthorText.Text = 'marmolab@bcs.rochester.edu';

            % Create ParameterPanel
            app.ParameterPanel = uipanel(app.MarmoV6UIFigure);
            app.ParameterPanel.ForegroundColor = [0.203921568627451 0.301960784313725 0.494117647058824];
            app.ParameterPanel.Title = 'Parameters';
            app.ParameterPanel.Visible = 'off';
            app.ParameterPanel.Tag = 'ParameterPanel';
            app.ParameterPanel.FontWeight = 'bold';
            app.ParameterPanel.FontSize = 16;
            app.ParameterPanel.Position = [26 17 265 354];

            % Create Parameters
            app.Parameters = uilistbox(app.ParameterPanel);
            app.Parameters.Items = {'Parameters'};
            app.Parameters.ValueChangedFcn = createCallbackFcn(app, @ParametersValueChanged, true);
            app.Parameters.Tag = 'Parameters';
            app.Parameters.FontSize = 13.3333333333333;
            app.Parameters.Position = [9 62 241 245];
            app.Parameters.Value = 'Parameters';

            % Create ParameterText
            app.ParameterText = uilabel(app.ParameterPanel);
            app.ParameterText.Tag = 'ParameterText';
            app.ParameterText.HorizontalAlignment = 'right';
            app.ParameterText.VerticalAlignment = 'top';
            app.ParameterText.WordWrap = 'on';
            app.ParameterText.FontSize = 13.3333333333333;
            app.ParameterText.Position = [12 41 189 18];
            app.ParameterText.Text = 'Parameter text:';

            % Create ParameterEdit
            app.ParameterEdit = uieditfield(app.ParameterPanel, 'text');
            app.ParameterEdit.ValueChangedFcn = createCallbackFcn(app, @ParameterEditValueChanged, true);
            app.ParameterEdit.Tag = 'ParameterEdit';
            app.ParameterEdit.HorizontalAlignment = 'center';
            app.ParameterEdit.FontSize = 13.3333333333333;
            app.ParameterEdit.Position = [203 37 45 23.2142857142857];

            % Create TrialCountLabel
            app.TrialCountLabel = uilabel(app.ParameterPanel);
            app.TrialCountLabel.Tag = 'TrialCountLabel';
            app.TrialCountLabel.HorizontalAlignment = 'right';
            app.TrialCountLabel.VerticalAlignment = 'top';
            app.TrialCountLabel.WordWrap = 'on';
            app.TrialCountLabel.FontSize = 13.3333333333333;
            app.TrialCountLabel.Position = [4 309 67 18];
            app.TrialCountLabel.Text = 'Trial count';

            % Create TrialMaxLabel
            app.TrialMaxLabel = uilabel(app.ParameterPanel);
            app.TrialMaxLabel.Tag = 'TrialMaxLabel';
            app.TrialMaxLabel.HorizontalAlignment = 'right';
            app.TrialMaxLabel.VerticalAlignment = 'top';
            app.TrialMaxLabel.WordWrap = 'on';
            app.TrialMaxLabel.FontSize = 13.3333333333333;
            app.TrialMaxLabel.Position = [115 309 50 18];
            app.TrialMaxLabel.Text = 'Stop at';

            % Create TrialCountText
            app.TrialCountText = uilabel(app.ParameterPanel);
            app.TrialCountText.Tag = 'TrialCountText';
            app.TrialCountText.HorizontalAlignment = 'right';
            app.TrialCountText.VerticalAlignment = 'top';
            app.TrialCountText.WordWrap = 'on';
            app.TrialCountText.FontSize = 13.3333333333333;
            app.TrialCountText.Position = [70 309 32 18];
            app.TrialCountText.Text = '0';

            % Create TrialMaxText
            app.TrialMaxText = uilabel(app.ParameterPanel);
            app.TrialMaxText.Tag = 'TrialMaxText';
            app.TrialMaxText.HorizontalAlignment = 'right';
            app.TrialMaxText.VerticalAlignment = 'top';
            app.TrialMaxText.WordWrap = 'on';
            app.TrialMaxText.FontSize = 13.3333333333333;
            app.TrialMaxText.Position = [165 308 32 18];
            app.TrialMaxText.Text = '200';

            % Create TrialMaxEdit
            app.TrialMaxEdit = uieditfield(app.ParameterPanel, 'text');
            app.TrialMaxEdit.ValueChangedFcn = createCallbackFcn(app, @TrialMaxEditValueChanged, true);
            app.TrialMaxEdit.Tag = 'TrialMaxEdit';
            app.TrialMaxEdit.HorizontalAlignment = 'center';
            app.TrialMaxEdit.FontSize = 13.3333333333333;
            app.TrialMaxEdit.Position = [201 308 51 22];

            % Create Refresh_Trials
            app.Refresh_Trials = uibutton(app.ParameterPanel, 'push');
            app.Refresh_Trials.ButtonPushedFcn = createCallbackFcn(app, @Refresh_TrialsButtonPushed, true);
            app.Refresh_Trials.Tag = 'Refresh_Trials';
            app.Refresh_Trials.FontSize = 10.6666666666667;
            app.Refresh_Trials.Position = [8 10 84 24];
            app.Refresh_Trials.Text = 'Refresh Trials';

            % Create Image
            app.Image = uiimage(app.MarmoV6UIFigure);
            app.Image.Position = [210 620 80 41];
            app.Image.ImageSource = fullfile(pathToMLAPP, 'SupportData', 'MarmosetPicture.png');

            % Create ResetGUI
            app.ResetGUI = uibutton(app.MarmoV6UIFigure, 'push');
            app.ResetGUI.ButtonPushedFcn = createCallbackFcn(app, @ResetGUIButtonPushed, true);
            app.ResetGUI.Tag = 'CloseGui';
            app.ResetGUI.FontSize = 18.6666666666667;
            app.ResetGUI.Position = [784 603 117 29];
            app.ResetGUI.Text = 'Reset GUI';

            % Show the figure after all components are created
            app.MarmoV6UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = MarmoV6

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.MarmoV6UIFigure)

            % Execute the startup function
            runStartupFcn(app, @startupFcn)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.MarmoV6UIFigure)
        end
    end
end
