classdef NoiseFilterApp < matlab.apps.AppBase
    % Noise Filter App for MATLAB Online (File-based processing only)

    % Properties
    properties (Access = public)
        UIFigure            matlab.ui.Figure
        UploadButton        matlab.ui.control.Button
        ProcessButton       matlab.ui.control.Button
        FilterDropdown      matlab.ui.control.DropDown
        StrengthSlider      matlab.ui.control.Slider
        VisualToggle        matlab.ui.control.CheckBox
        WaveformAxes        matlab.ui.control.UIAxes
        SpectrogramAxes     matlab.ui.control.UIAxes
        NoiseLabel          matlab.ui.control.Label
        SaveButton          matlab.ui.control.Button
        LogButton           matlab.ui.control.Button
    end

    properties (Access = private)
        fs                  double = 16000
        audioIn             double = []
        audioOut            double = []
        logData             string = ""
    end

    % Button Callbacks
    methods (Access = private)

        % Upload audio file
        function UploadButtonPushed(app, ~)
            [file,path] = uigetfile({'*.wav','WAV Files'}, 'Select Audio File');
            if isequal(file,0)
                return;
            end
            [y,fs] = audioread(fullfile(path,file));
            app.audioIn = mean(y,2); % mono
            app.fs = fs;
            uialert(app.UIFigure, ['Loaded: ' file], 'File Loaded');
        end

        % Process uploaded file
        function ProcessButtonPushed(app, ~)
            if isempty(app.audioIn)
                uialert(app.UIFigure, 'Upload a .wav file first!', 'Error');
                return;
            end

            x = app.audioIn;
            noiseType = app.detectNoise(x, app.fs);

            % Choose filter
            switch app.FilterDropdown.Value
                case 'Spectral Subtraction'
                    y = app.spectralSubtraction(x);
                case 'Wiener'
                    y = app.wienerFilter(x);
                case 'Adaptive'
                    y = app.adaptiveFilter(x);
            end

            % Apply filter strength
            app.audioOut = y * app.StrengthSlider.Value;

            % Update visualization
            if app.VisualToggle.Value
                plot(app.WaveformAxes, app.audioOut);
                title(app.WaveformAxes,'Waveform');
                spectrogram(app.audioOut,256,200,256,app.fs,'yaxis','Parent',app.SpectrogramAxes);
                title(app.SpectrogramAxes,'Spectrogram');
            end

            % Update noise label
            app.NoiseLabel.Text = ['Noise Detected: ' noiseType];

            % Append log
            app.logData = app.logData + newline + string(datetime) + " → " + noiseType;
        end

        % Save filtered audio
        function SaveButtonPushed(app, ~)
            if isempty(app.audioOut)
                uialert(app.UIFigure, 'No processed audio to save!', 'Error');
                return;
            end
            audioOut = real(app.audioOut);   % ensure real
            audioOut = audioOut ./ max(abs(audioOut)+eps); % normalize
            audiowrite('FilteredAudio.wav', audioOut, app.fs);
            uialert(app.UIFigure, 'Audio saved as FilteredAudio.wav', 'Saved');
        end

        % Save log
        function LogButtonPushed(app, ~)
            fid = fopen('NoiseLog.txt','w');
            fprintf(fid, '%s', app.logData);
            fclose(fid);
            uialert(app.UIFigure, 'Noise log saved as NoiseLog.txt', 'Saved');
        end
    end

    % Filtering + noise detection
    methods (Access = private)
        function y = spectralSubtraction(app, x)
            X = stft(x,'Window',hann(256),'OverlapLength',128,'FFTLength',256);
            mag = abs(X); phase = angle(X);
            noiseEst = mean(mag(:,1:min(5,size(mag,2))),2);
            magClean = max(mag - noiseEst, 0);
            Y = magClean .* exp(1j*phase);
            y = real(istft(Y,'Window',hann(256),'OverlapLength',128,'FFTLength',256));
        end

        function y = wienerFilter(~, x)
            % simple high-pass to mimic Wiener
            y = filter([1 -0.95],1,x);
        end

        function y = adaptiveFilter(~, x)
            % simple LMS-like effect (manual version, no toolbox)
            refNoise = randn(size(x)); 
            mu = 0.01;
            w = zeros(32,1);
            y = zeros(size(x));
            for n = 33:length(x)
                xn = refNoise(n:-1:n-31);
                y(n) = x(n) - w'*xn;
                w = w + mu * y(n) * xn;
            end
        end

        function noiseType = detectNoise(app, x, fs)
            specCentroid = app.mySpectralCentroid(x, fs);
            zcr = mean(abs(diff(sign(x))));
            if specCentroid < 1000
                noiseType = 'Fan Noise';
            elseif zcr > 0.1
                noiseType = 'Typing Noise';
            else
                noiseType = 'Street Noise';
            end
        end

        function c = mySpectralCentroid(~, x, fs)
            X = abs(fft(x));
            freqs = linspace(0, fs, length(X));
            c = sum(freqs(:).*X(:)) / (sum(X(:)) + eps);
        end
    end

    % UI Components
    methods (Access = private)
        function createComponents(app)
            app.UIFigure = uifigure('Position',[100 100 800 600],'Name','Noise Filter App');

            app.UploadButton = uibutton(app.UIFigure,'push','Text','Upload File','Position',[50 500 100 40],'ButtonPushedFcn',@(btn,event) UploadButtonPushed(app,event));
            app.ProcessButton= uibutton(app.UIFigure,'push','Text','Process','Position',[160 500 100 40],'ButtonPushedFcn',@(btn,event) ProcessButtonPushed(app,event));

            app.FilterDropdown = uidropdown(app.UIFigure,'Items',{'Spectral Subtraction','Wiener','Adaptive'},'Position',[280 500 150 40],'Value','Spectral Subtraction');
            app.StrengthSlider = uislider(app.UIFigure,'Position',[450 520 200 3],'Limits',[0.5 2],'Value',1);

            app.VisualToggle = uicheckbox(app.UIFigure,'Text','Enable Visualization','Position',[670 500 150 30],'Value',true);

            app.WaveformAxes = uiaxes(app.UIFigure,'Position',[50 300 300 150]);
            title(app.WaveformAxes,'Waveform');

            app.SpectrogramAxes = uiaxes(app.UIFigure,'Position',[400 300 350 150]);
            title(app.SpectrogramAxes,'Spectrogram');

            app.NoiseLabel = uilabel(app.UIFigure,'Position',[50 250 400 30],'Text','Noise Detected: None','FontSize',14,'FontWeight','bold');

            app.SaveButton = uibutton(app.UIFigure,'push','Text','Save Audio','Position',[50 200 100 40],'ButtonPushedFcn',@(btn,event) SaveButtonPushed(app,event));
            app.LogButton  = uibutton(app.UIFigure,'push','Text','Save Log','Position',[160 200 100 40],'ButtonPushedFcn',@(btn,event) LogButtonPushed(app,event));
        end
    end

    % App creation
    methods (Access = public)
        function app = NoiseFilterApp
            createComponents(app)
            registerApp(app, app.UIFigure)
        end
    end
end
