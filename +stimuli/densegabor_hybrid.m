classdef densegabor_hybrid < stimuli.densegabornoise
    % Matched-layout octave compounds using the existing additive Gabor draw.
    properties
        replacementFraction = 0.05
        compoundSigmaDeg = 0.5/0.75
        compoundWidthMode = 'fixed'
        compoundContrast = 0.10
        backgroundWidthMode = 'inverse_frequency'
        backgroundSigmaRange = [.05 .175]
        backgroundSupportDeg = Inf
        backgroundLuminance = .5
        matchedConditions = true
        coarseFrequency = 0.75
        bankSeed = 20261202
        numLayouts = 32
        layouts = {}
        presentationOrder = []
        cursor = 0
        cycle = 0
        current = struct()
        schemaVersion = 'hybrid_gabor_v2'
        designId = 0
        designManifest = struct()
        balanceAudit = struct()
        referenceProvenance = struct()
        savedBankOnce = false
        bankId = ''
        phaseConvention = 'cos; x right y down; fine=2*alpha-Phi; shader=cosine+90deg'
    end
    methods
        function obj = densegabor_hybrid(winPtr,varargin)
            obj = obj@stimuli.densegabornoise(winPtr,varargin{:});
        end
        function updateTextures(obj)
            obj.savedBankOnce = false;
            obj.bankId = char(java.util.UUID.randomUUID);
            validateattributes(obj.numLayouts,{'numeric'},{'scalar','integer','positive'});
            validateattributes(obj.compoundSigmaDeg,{'numeric'},{'scalar','positive','finite'});
            obj.setRandomSeed(obj.bankSeed);
            obj.layouts = cell(1,obj.numLayouts);
            for j=1:obj.numLayouts
                obj.layouts{j} = stimuli.hybridGaborLayout(obj.rng,obj.numGabors, ...
                    obj.position,obj.radius,obj.pixPerDeg,obj.minSF,obj.sfRange,obj.scaleRange, ...
                    obj.backgroundWidthMode,obj.backgroundSigmaRange,mod(j-1,16));
            end
            obj.presentationOrder = randperm(obj.rng,obj.conditionsPerLayout()*obj.numLayouts);
            obj.cursor = 0; obj.cycle = 1;
            % Preserve the legacy support for standard patches; enlarge for
            % compounds to at least +/-4 sigma. No per-frame normalization.
            obj.texWidth = obj.requiredSupport();
            obj.CloseUp();
            obj.tex = CreateProceduralGabor(obj.winPtr,2*obj.texWidth,2*obj.texWidth, ...
                [],obj.modulateColor,obj.disableNormalization,obj.contrastPreMultiplicator);
        end
        function beforeTrial(obj)
            % Keep the bank cursor across trials, including interrupted sweeps.
            validateattributes(obj.numLayouts,{'numeric'},{'scalar','integer','positive'});
            validateattributes(obj.updateEveryNFrames,{'numeric'},{'scalar','integer','positive'});
            required = obj.requiredSupport();
            if required~=obj.texWidth
                obj.CloseUp();
                obj.texWidth = required;
                obj.tex = CreateProceduralGabor(obj.winPtr,2*required,2*required, ...
                    [],obj.modulateColor,obj.disableNormalization,obj.contrastPreMultiplicator);
            end
            design = struct('fraction',obj.replacementFraction,'sigmaDeg',obj.compoundSigmaDeg, ...
                'compoundWidthMode',obj.compoundWidthMode,'coarseFrequency',obj.coarseFrequency, ...
                'backgroundContrast',obj.contrast,'compoundContrast',obj.compoundContrast, ...
                'supportPixels',obj.texWidth,'bankSeed',obj.bankSeed,'numLayouts',obj.numLayouts, ...
                'backgroundWidthMode',obj.backgroundWidthMode,'backgroundSigmaRange',obj.backgroundSigmaRange, ...
                'backgroundSupportDeg',obj.backgroundSupportDeg, ...
                'backgroundLuminance',obj.backgroundLuminance, ...
                'matchedConditions',obj.matchedConditions,'pixPerDeg',obj.pixPerDeg, ...
                'position',obj.position,'fieldWidthPixels',obj.radius, ...
                'minSF',obj.minSF,'sfRange',obj.sfRange,'scaleRange',obj.scaleRange, ...
                'updateEveryNFrames',obj.updateEveryNFrames);
            if ~isequal(design,obj.designManifest)
                obj.designId = obj.designId+1;
                obj.designManifest = design;
                obj.balanceAudit = stimuli.hybridGaborBalance(obj.layouts,obj.replacementFraction);
                % A complete new cycle is needed to assess each new design.
                obj.presentationOrder = randperm(obj.rng,obj.conditionsPerLayout()*obj.numLayouts);
                obj.cursor = 0;
                obj.cycle = 1;
            end
            obj.frameUpdate = 0;
        end
        function n = conditionsPerLayout(obj)
            if obj.matchedConditions, n=8; else, n=1; end
            assert(obj.matchedConditions || obj.replacementFraction==0, ...
                'Independent reference mode requires fraction zero.');
        end
        function width = requiredSupport(obj)
            % Use a fixed support for every arm, including fraction zero.
            if strcmp(obj.backgroundWidthMode,'inverse_frequency')
                backgroundSupport=(2*1.5/obj.minSF*obj.pixPerDeg+1)/2;
            else
                backgroundSupport=4*max(obj.backgroundSigmaRange)*obj.pixPerDeg;
            end
            % Also retain the fixed candidate support in inherit mode so
            % backgrounds remain pixel-identical when comparing width modes.
            width=ceil(max(backgroundSupport,4*obj.compoundSigmaDeg*obj.pixPerDeg));
        end
        function afterFrame(obj)
            if obj.frameUpdate==0
                obj.cursor = obj.cursor+1;
                if obj.cursor>numel(obj.presentationOrder)
                    obj.presentationOrder = randperm(obj.rng,obj.conditionsPerLayout()*obj.numLayouts);
                    obj.cursor = 1; obj.cycle = obj.cycle+1;
                end
                id = obj.presentationOrder(obj.cursor);
                layoutId = floor((id-1)/obj.conditionsPerLayout())+1;
                condition = mod(id-1,obj.conditionsPerLayout());
                phi = condition*pi/4;
                obj.current = stimuli.hybridGaborParameters(obj.layouts{layoutId}, ...
                    obj.replacementFraction,obj.compoundSigmaDeg,obj.coarseFrequency, ...
                    obj.contrast,phi,obj.pixPerDeg,obj.compoundContrast,obj.compoundWidthMode);
                obj.current.supportPixels = repmat(min(obj.texWidth,obj.backgroundSupportDeg*obj.pixPerDeg),size(obj.current.x));
                compoundCarriers=[obj.current.compoundSlots obj.numGabors+(1:numel(obj.current.compoundSlots))];
                obj.current.supportPixels(compoundCarriers)=min(obj.texWidth,4*obj.current.sigma(compoundCarriers)*obj.pixPerDeg);
                obj.current.frameId = id;
                obj.current.layoutId = layoutId;
                obj.current.condition = condition;
                obj.current.phi = phi;
                obj.current.designId = obj.designId;
                obj.x = obj.current.x; obj.y = obj.current.y;
                % PTB procedural texture y points up; stored screen y points
                % down. Parent adds 90 degrees in DrawTextures.
                obj.orientation = -rad2deg(obj.current.theta)-90;
                obj.mypars = obj.current.mypars;
            end
            obj.frameUpdate = mod(obj.frameUpdate+1,obj.updateEveryNFrames);
        end
        function row = currentLogRowNumeric(obj,t)
            row = [t obj.current.frameId obj.current.layoutId obj.current.condition ...
                obj.current.phi obj.cycle obj.designId];
        end
        function drawGabors(obj)
            if isempty(obj.tex), return; end
            % Crop each procedural quad without rescaling its carrier. This
            % preserves standard-patch support when compound widths change.
            half=obj.current.supportPixels;
            src=[obj.texWidth-half;obj.texWidth-half;obj.texWidth+half;obj.texWidth+half];
            dst=[obj.x-half;obj.y-half;obj.x+half;obj.y+half];
            [source,destination]=Screen('BlendFunction',obj.winPtr,GL_ONE,GL_ONE);
            restore=onCleanup(@() Screen('BlendFunction',obj.winPtr,source,destination));
            Screen('DrawTextures',obj.winPtr,obj.tex,src,dst,90+obj.orientation, ...
                [],[],[],[],kPsychDontDoRotation,obj.mypars);
        end
        function I = getImage(obj,rect,binSize)
            % CPU reference in normalized luminance; add then clip once.
            if nargin<2 || isempty(rect)
                rect = obj.position([1 2 1 2])+[-1 -1 1 1]*obj.radius/2;
            end
            if nargin<3, binSize=1; end
            [X,Y] = meshgrid(rect(1):binSize:rect(3)-1,rect(2):binSize:rect(4)-1);
            I = zeros(size(X));
            c = obj.current;
            for j=1:numel(c.x)
                dx = X-c.x(j); dy = Y-c.y(j);
                support = abs(dx)<=c.supportPixels(j) & abs(dy)<=c.supportPixels(j);
                u = (dx*cos(c.theta(j))+dy*sin(c.theta(j)))/obj.pixPerDeg;
                envelope = exp(-(dx.^2+dy.^2)/(2*(c.sigma(j)*obj.pixPerDeg)^2));
                I = I+support.*envelope.*c.contrast(j).*cos(2*pi*c.frequency(j)*u+c.phase(j))/2;
            end
            I = uint8(round(255*min(max(obj.backgroundLuminance+I,0),1)));
        end
    end
end
