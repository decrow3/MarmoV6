classdef densegabor_color < stimuli.stimulus
    properties
        bank
        cfg
        win
        buffer = []
        tex = []
        drawProgram = []
        encodeProgram = []
        mode = 0
        order = []
        block = 0
        axisIndex = 0
        id = 0
        tick = 0
        current = []
        dirty = false
    end
    methods
        function o = densegabor_color(win,S)
            o@stimuli.stimulus('seed',20261212);
            c = S.colorGratingCalibration;
            o.bank = marmoview.colorGratingBank(c,S.colorGratingObserver);
            assert(isfield(o.bank,'LMSRows'),'Select a trichromat or human.');
            ref = stimuli.nov02GaborReference;
            o.cfg = struct('ppd',S.pixPerDeg,'center',S.centerPix,'hz',S.frameRate, ...
                'widthDeg',ref.fieldWidthDeg,'sigmaDeg',ref.sigmaRangeDeg, ...
                'half',ceil(ref.supportHalfWidthDeg*S.pixPerDeg), ...
                'minSF',ref.minSF,'maxSF',min(ref.minSF+ref.sfRange,.45*S.pixPerDeg));
            assert(o.cfg.maxSF>o.cfg.minSF,'Insufficient pixels per degree.');
            o.win = win;
            if isempty(win), return; end
            try
                o.prepare(c,S.screenRect);
            catch err
                if ismember(win,Screen('Windows')), o.CloseUp(); end
                rethrow(err);
            end
        end
        function prepare(o,c,rect)
            global GL
            assert(isequal(Screen('Rect',o.win),rect) && ...
                abs(Screen('GetFlipInterval',o.win)*o.cfg.hz-1)<.005, ...
                'Screen geometry or refresh differs from the configured rig.');
            folder = fileparts(which('stimuli.densegabor_color'));
            o.buffer = Screen('OpenOffscreenWindow',o.win,0,rect,128);
            Screen('GetWindowInfo',o.win);
            o.drawProgram = LoadGLSLProgramFromFiles({fullfile(folder,'colorGabor.vert'), ...
                fullfile(folder,'colorGabor.frag')});
            o.encodeProgram = LoadGLSLProgramFromFiles({fullfile(folder,'colorGaborEncode.frag')});
            assert(o.drawProgram>0 && o.encodeProgram>0,'Color shader compilation failed.');
            lut = zeros(3,255);
            for k=1:3
                [v,j] = unique(c.GammaLinearOutput{k});
                lut(k,:) = interp1(c.GammaDeviceInput{k}(j),v, ...
                    ((1:255)-.5)/255,'linear','extrap');
            end
            glUseProgram(o.encodeProgram);
            b = o.bank.Background;
            glUniform3f(glGetUniformLocation(o.encodeProgram,'background'),b(1),b(2),b(3));
            glUniform3fv(glGetUniformLocation(o.encodeProgram,'thresholds[0]'),255,single(lut));
            glUseProgram(0);
            side = 2*o.cfg.half;
            o.tex = Screen('SetOpenGLTexture',o.win,[],0,GL.TEXTURE_RECTANGLE_EXT, ...
                side,side,1,o.drawProgram);
        end
        function beforeTrial(o,P)
            validateattributes(P.colorNoiseMode,{'numeric'},{'scalar','integer','>=',1,'<=',3});
            validateattributes(P.numGabors,{'numeric'},{'scalar','positive','integer','finite'});
            validateattributes(P.colorNoiseGain,{'numeric'},{'scalar','positive','<=',1});
            validateattributes(P.colorNoiseSeed,{'numeric'},{'scalar','integer','>=',0,'<',2^32});
            validateattributes(P.noiseFrameRate,{'numeric'},{'scalar','positive','finite'});
            assert(mod(o.cfg.hz,P.noiseFrameRate)==0,'Update rate must divide refresh rate.');
            o.cfg.holdFrames = o.cfg.hz/P.noiseFrameRate;
            o.cfg.count = P.numGabors;
            o.cfg.gain = P.colorNoiseGain;
            o.cfg.seed = P.colorNoiseSeed;
            if o.mode~=P.colorNoiseMode
                o.order = [];
                o.mode = P.colorNoiseMode;
            end
            o.cfg.mode = o.mode;
            if isempty(o.order)
                switch o.mode
                    case 1, ids = 1:numel(o.bank.Labels);
                    case 2, ids = 0; % Primary noise is independent of observer.
                    case 3, ids = find(strcmp(o.bank.Labels,'L'));
                end
                o.order = ids(randperm(o.rng,numel(ids)));
                o.block = o.block+1;
            end
            o.axisIndex = o.order(1);
            o.order(1) = [];
            o.tick = 0;
        end
        function afterFrame(o)
            if o.tick==0
                o.id = o.id+1;
                o.current = stimuli.colorGaborField(o.cfg,o.bank,o.id,o.axisIndex);
                o.dirty = true;
            end
            o.tick = mod(o.tick+1,o.cfg.holdFrames);
        end
        function beforeFrame(o)
            if o.dirty
                xy = o.current.xy;
                dst = [xy-o.cfg.half; xy+o.cfg.half];
                Screen('BlendFunction',o.buffer,'GL_ONE','GL_ZERO');
                Screen('FillRect',o.buffer,0);
                Screen('BlendFunction',o.buffer,'GL_ONE','GL_ONE');
                Screen('DrawTextures',o.buffer,o.tex,[],dst,0,0,[],[],[],[],o.current.pars);
                o.dirty = false;
            end
            Screen('DrawTexture',o.win,o.buffer,[],[],0,0,[],[],o.encodeProgram);
        end
        function row = currentLogRowNumeric(o,t)
            row = [t o.id o.block o.mode o.axisIndex mod(o.tick-1,o.cfg.holdFrames)];
        end
        function CloseUp(o)
            if ~isempty(o.tex), Screen('Close',o.tex); o.tex=[]; end
            if ~isempty(o.buffer), Screen('Close',o.buffer); o.buffer=[]; end
            if ~isempty(o.drawProgram), glDeleteProgram(o.drawProgram); o.drawProgram=[]; end
            if ~isempty(o.encodeProgram), glDeleteProgram(o.encodeProgram); o.encodeProgram=[]; end
        end
    end
end
