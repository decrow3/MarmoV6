classdef hartley_closure_triad < stimuli.fourierplaid_procedural
    % Three distinct carriers with k3=k1+k2, phi1+phi2-phi3=Phi.
    properties
        coarseFrequency = 0.75
        openingDeg = 90
        orientationDeg = 0
        phaseOrder = []
        phaseCursor = Inf
        layoutId = 0
        baseOrientation = 0
        basePhases = [0 0]
        manifests = {}
        design = []
    end
    methods
        function obj = hartley_closure_triad(winPtr,varargin)
            obj = obj@stimuli.fourierplaid_procedural(winPtr,varargin{:});
            assert(obj.K==3,'Closure triads require K=3.');
            obj.schemaVersion = 'hartley_closure_triad_v2';
            obj.phaseConvention = 'cos; k3=k1+k2; Phi=phi1+phi2-phi3; x right y up';
            obj.bankMode = 'closure_triad';
            obj.bankDefinitionVersion = 'snap_two_then_sum_v1';
            % Shader colors are raw OpenGL floats. Keep the surrounding
            % foraging protocol's ordinary PTB color units for probes/ITI.
            Screen('ColorRange',obj.winPtr,obj.oldmaximumvalue, ...
                obj.oldclampcolors,obj.oldapplyToDoubleInputMakeTexture);
        end
        function bank = buildBank(~)
            % Explicit vectors are drawn per layout; no large unused atom bank.
            bank = [];
        end
        function beforeTrial(obj)
            % Continue the 512-condition factorial block across trials.
            validateattributes(obj.updateEveryNFrames,{'numeric'},{'scalar','integer','positive'});
            if isempty(obj.phaseOrder)
                obj.setRandomSeed();
            end
            obj.trialSeed = obj.rng.Seed;
            obj.trialInitialState = obj.rng.State;
            obj.manifests = {};
            newDesign = [obj.coarseFrequency obj.openingDeg obj.orientationDeg ...
                obj.contrast obj.updateEveryNFrames obj.pixPerDeg obj.screenRect];
            if ~isequal(obj.design,newDesign)
                obj.phaseCursor = Inf; % Changed settings start a new block.
                obj.design = newDesign;
            end
            obj.frameUpdate = 0;
        end
        function afterFrame(obj)
            if obj.frameUpdate==0, obj.sampleComponents(); end
            obj.frameUpdate = mod(obj.frameUpdate+1,obj.updateEveryNFrames);
        end
        function beforeFrame(obj)
            [maximum,clamp,apply] = Screen('ColorRange',obj.winPtr,1,0);
            restore = onCleanup(@() Screen('ColorRange',obj.winPtr,maximum,clamp,apply));
            beforeFrame@stimuli.fourierplaid_procedural(obj);
        end
        function sampleComponents(obj)
            if obj.phaseCursor>=size(obj.phaseOrder,1)
                obj.layoutId = obj.layoutId+1;
                obj.baseOrientation = deg2rad(obj.orientationDeg);
                obj.phaseOrder = stimuli.closureTriadSchedule(obj.rng);
                obj.phaseCursor = 0;
            end
            obj.phaseCursor = obj.phaseCursor+1;
            entry = obj.phaseOrder(obj.phaseCursor,:);
            condition = entry(1);
            obj.basePhases = entry(2:3)*pi/4;
            obj.current = stimuli.closureTriadParameters( ...
                RectWidth(obj.screenRect)/obj.pixPerDeg,RectHeight(obj.screenRect)/obj.pixPerDeg, ...
                obj.coarseFrequency,obj.openingDeg,obj.baseOrientation, ...
                obj.basePhases,condition*pi/4,obj.contrast);
            obj.current.layoutId = obj.layoutId;
            obj.current.condition = condition;
            obj.current.phi = condition*pi/4;
            obj.current.nuisanceBins = entry(2:3);
            obj.current.sampleId = 1+condition+8*entry(2)+64*entry(3);
            obj.manifests{end+1} = obj.current;
        end
        function row = currentLogRowNumeric(obj,t)
            row = [currentLogRowNumeric@stimuli.fourierplaid_procedural(obj,t) ...
                obj.current.layoutId obj.current.condition obj.current.phi ...
                obj.current.nuisanceBins obj.current.sampleId];
        end
    end
end
