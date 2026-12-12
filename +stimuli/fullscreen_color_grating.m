classdef fullscreen_color_grating < stimuli.stimulus
    % Each atlas row is one phase of a vertical grating. Point sampling
    % repeats it down the entire screen without mixing encoded RGB values.
    properties
        bank
        rect
        ppd
        hz
        tf = 4
        sf = [.015 .25 1]
        order = []
        block = 0
        index = 0
        frame = -1
        cycle
        win
        textures = []
    end
    methods
        function o = fullscreen_color_grating(win,S,c)
            o@stimuli.stimulus('seed',20261212);
            observer = 'sweep';
            if isfield(S,'colorGratingObserver'), observer = S.colorGratingObserver; end
            o.bank = marmoview.colorGratingBank(c,observer);
            o.win = win;
            o.rect = S.screenRect;
            o.ppd = S.pixPerDeg;
            o.hz = S.frameRate;
            o.cycle = round(o.hz/o.tf);
            assert(o.cycle>=8 && abs(o.cycle*o.tf-o.hz)<1e-6, ...
                'Select a refresh rate divisible by 4 Hz.');
            assert(o.ppd>2*max(o.sf),'Spatial frequency exceeds Nyquist.');
            if isempty(win), return; end % numerical replay
            assert(isequal(Screen('Rect',win),o.rect) && ...
                abs(Screen('GetFlipInterval',win)*o.hz-1)<.005, ...
                'Screen geometry or refresh differs from the configured rig.');
            try
                for i=1:o.conditionCount()
                    o.textures(i) = Screen('MakeTexture',win,o.atlas(c,i));
                end
            catch err
                o.CloseUp();
                rethrow(err);
            end
        end
        function n = conditionCount(o)
            n = numel(o.sf)*size(o.bank.Delta,1);
        end
        function [axisId,cpd] = condition(o,i)
            [axisId,j] = ind2sub([size(o.bank.Delta,1) numel(o.sf)],i);
            cpd = o.sf(j);
        end
        function im = atlas(o,c,i)
            [a,cpd] = o.condition(i);
            w = o.rect(3)-o.rect(1);
            x = ((1:w)-(w+1)/2)/o.ppd;
            wave = cos(2*pi*(cpd*x-(0:o.cycle-1)'/o.cycle));
            rgb = o.bank.Background+wave(:)*o.bank.Delta(a,:);
            im = reshape(marmoview.colorGratingCodes(c,rgb),o.cycle,w,3);
        end
        function beforeTrial(o)
            if isempty(o.order)
                o.order = randperm(o.rng,o.conditionCount());
                o.block = o.block+1;
            end
            o.index = o.order(1);
            o.order(1) = [];
            o.frame = -1;
        end
        function afterFrame(o)
            o.frame = o.frame+1;
        end
        function beforeFrame(o)
            k = mod(o.frame,o.cycle);
            Screen('DrawTexture',o.win,o.textures(o.index), ...
                [0 k o.rect(3)-o.rect(1) k+1],o.rect,0,0);
        end
        function row = currentLogRowNumeric(o,time)
            [a,cpd] = o.condition(o.index);
            row = [time o.block o.index a cpd o.tf -360*mod(o.frame,o.cycle)/o.cycle];
        end
        function CloseUp(o)
            if ~isempty(o.textures)
                Screen('Close',o.textures);
                o.textures = [];
            end
        end
    end
end
