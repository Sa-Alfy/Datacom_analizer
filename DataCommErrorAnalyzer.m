function DataCommErrorAnalyzer()
    % DATACOMMERRORANALYZER - Optimized GNU Octave GUI for Error Control Simulation

    % --- Main Figure (Letting Octave's window manager safely place and size it) ---
    fig = figure('Name', 'Data Communication Error Analyzer (Octave)', ...
                 'NumberTitle', 'off', 'MenuBar', 'none', ...
                 'Color', [0.94 0.94 0.94]);
    % --- App State ---
    app.OriginalBits = [];
    app.TransmittedBits = [];
    app.ReceivedBits = [];
    app.CorrectedBits = [];
    app.IsSimulating = false; % Tracks if the 100-trial loop is active
    app.Stats = struct('VRC', [0 0 0], 'CRC', [0 0 0], 'Hamming', [0 0 0]); % [trials, detected, corrected]
    guidata(fig, app);

    % =========================================================================
    % 1. LEFT PANEL (Controls)
    % =========================================================================
    pnlLeft = uipanel('Parent', fig, 'Title', 'Algorithm Selection & Control', ...
                      'Units', 'normalized', 'Position', [0.01 0.02 0.28 0.96], ...
                      'FontWeight', 'bold', 'BackgroundColor', [0.96 0.96 0.96]);

    uicontrol('Parent', pnlLeft, 'Style', 'text', 'String', 'Technique', ...
              'Units', 'normalized', 'Position', [0.05 0.89 0.9 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiTech = uicontrol('Parent', pnlLeft, 'Style', 'popupmenu', ...
              'String', {'Parity Check (VRC)', 'Cyclic Redundancy Check (CRC)', 'Hamming Code (SECDED)'}, ...
              'Value', 3, 'Units', 'normalized', 'Position', [0.05 0.84 0.9 0.05], 'Callback', @techChanged_cb);

    uicontrol('Parent', pnlLeft, 'Style', 'text', 'String', 'CRC Generator Polynomial', ...
              'Units', 'normalized', 'Position', [0.05 0.76 0.9 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiGen = uicontrol('Parent', pnlLeft, 'Style', 'popupmenu', 'String', {'CRC-8', 'CRC-CCITT'}, ...
              'Units', 'normalized', 'Position', [0.05 0.71 0.9 0.05], 'Enable', 'off');

    uicontrol('Parent', pnlLeft, 'Style', 'text', 'String', 'Data Input (binary string)', ...
              'Units', 'normalized', 'Position', [0.05 0.63 0.9 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiInput = uicontrol('Parent', pnlLeft, 'Style', 'edit', 'String', '10110010', ...
              'Units', 'normalized', 'Position', [0.05 0.58 0.9 0.05], 'HorizontalAlignment', 'left', 'BackgroundColor', [1 1 1]);

    uiProbLbl = uicontrol('Parent', pnlLeft, 'Style', 'text', 'String', 'Channel Error Probability p = 0.10', ...
              'Units', 'normalized', 'Position', [0.05 0.50 0.9 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiProb = uicontrol('Parent', pnlLeft, 'Style', 'slider', 'Min', 0, 'Max', 1, 'Value', 0.10, ...
              'Units', 'normalized', 'Position', [0.05 0.46 0.9 0.04], 'Callback', @probChanged_cb);

    uicontrol('Parent', pnlLeft, 'Style', 'pushbutton', 'String', 'TRANSMIT SINGLE FRAME', ...
              'Units', 'normalized', 'Position', [0.05 0.34 0.9 0.08], 'FontWeight', 'bold', ...
              'BackgroundColor', [0.2 0.6 0.3], 'ForegroundColor', [1 1 1], 'Callback', {@runPipeline_cb, []});

    uicontrol('Parent', pnlLeft, 'Style', 'pushbutton', 'String', 'Inject Manual Bit Flip', ...
              'Units', 'normalized', 'Position', [0.05 0.24 0.9 0.06], 'Callback', @injectError_cb);

    uicontrol('Parent', pnlLeft, 'Style', 'pushbutton', 'String', 'Run 100-Trial Simulation', ...
              'Units', 'normalized', 'Position', [0.05 0.14 0.9 0.08], 'FontWeight', 'bold', ...
              'BackgroundColor', [0.15 0.35 0.55], 'ForegroundColor', [1 1 1], 'Callback', @simulate_cb);

    uicontrol('Parent', pnlLeft, 'Style', 'pushbutton', 'String', 'RESET ALL STATS', ...
              'Units', 'normalized', 'Position', [0.05 0.04 0.9 0.06], 'Callback', @reset_cb);

    % =========================================================================
    % 2. MIDDLE PANEL (Output Display Visualization)
    % =========================================================================
    pnlMid = uipanel('Parent', fig, 'Title', 'Output Display Panel', ...
                     'Units', 'normalized', 'Position', [0.30 0.02 0.39 0.96], ...
                     'FontWeight', 'bold', 'BackgroundColor', [0.96 0.96 0.96]);

    uicontrol('Parent', pnlMid, 'Style', 'text', 'String', 'Original Data:', ...
              'Units', 'normalized', 'Position', [0.05 0.88 0.9 0.04], 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    pnlOrig = uipanel('Parent', pnlMid, 'Units', 'normalized', 'Position', [0.05 0.76 0.9 0.12]);

    uicontrol('Parent', pnlMid, 'Style', 'text', 'String', 'Transmitted Codeword:', ...
              'Units', 'normalized', 'Position', [0.05 0.68 0.9 0.04], 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    pnlTx = uipanel('Parent', pnlMid, 'Units', 'normalized', 'Position', [0.05 0.56 0.9 0.12]);

    uicontrol('Parent', pnlMid, 'Style', 'text', 'String', 'Received (Corrupted) Data:', ...
              'Units', 'normalized', 'Position', [0.05 0.48 0.9 0.04], 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    pnlRx = uipanel('Parent', pnlMid, 'Units', 'normalized', 'Position', [0.05 0.36 0.9 0.12]);

    uicontrol('Parent', pnlMid, 'Style', 'text', 'String', 'Corrected Data (Hamming only):', ...
              'Units', 'normalized', 'Position', [0.05 0.28 0.9 0.04], 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    pnlCorr = uipanel('Parent', pnlMid, 'Units', 'normalized', 'Position', [0.05 0.16 0.9 0.12]);

    % =========================================================================
    % 3. RIGHT PANEL (Status Lamps & Analytics Visualization)
    % =========================================================================
    pnlRight = uipanel('Parent', fig, 'Title', 'Result Metrics & Performance', ...
                       'Units', 'normalized', 'Position', [0.70 0.02 0.29 0.96], ...
                       'FontWeight', 'bold', 'BackgroundColor', [0.96 0.96 0.96]);

    % Lamps
    uicontrol('Parent', pnlRight, 'Style', 'text', 'String', 'Error Detected:', ...
              'Units', 'normalized', 'Position', [0.1 0.88 0.5 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiLampErr = uicontrol('Parent', pnlRight, 'Style', 'text', 'String', '', ...
              'Units', 'normalized', 'Position', [0.75 0.875 0.08 0.05], 'BackgroundColor', [0.6 0.6 0.6]);

    uiErrPos = uicontrol('Parent', pnlRight, 'Style', 'text', 'String', 'Error Position: -', ...
              'Units', 'normalized', 'Position', [0.1 0.79 0.8 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);

    uicontrol('Parent', pnlRight, 'Style', 'text', 'String', 'Correction Success:', ...
              'Units', 'normalized', 'Position', [0.1 0.70 0.6 0.04], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.96 0.96 0.96]);
    uiLampCorr = uicontrol('Parent', pnlRight, 'Style', 'text', 'String', '', ...
              'Units', 'normalized', 'Position', [0.75 0.695 0.08 0.05], 'BackgroundColor', [0.6 0.6 0.6]);

    % Data Visualization Chart
    axStats = axes('Parent', pnlRight, 'Position', [0.15 0.1 0.75 0.45]);

    refreshAnalytics(); % Initialize empty plot

    % =========================================================================
    % CALLBACK FUNCTIONS
    % =========================================================================

    function techChanged_cb(~, ~)
        val = get(uiTech, 'Value');
        if val == 2 % CRC
            set(uiGen, 'Enable', 'on');
        else
            set(uiGen, 'Enable', 'off');
        end
    end

    function probChanged_cb(src, ~)
        val = get(src, 'Value');
        set(uiProbLbl, 'String', sprintf('Channel Error Probability p = %.2f', val));
    end

    function injectError_cb(~, ~)
        app = guidata(fig);
        if isempty(app.TransmittedBits)
            errordlg('Press Transmit at least once before injecting an error.', 'No Data');
            return;
        end
        prompt = sprintf('Enter bit position to flip (1-%d):', numel(app.TransmittedBits));
        ans_cell = inputdlg(prompt, 'Inject Error', 1, {'1'});
        if ~isempty(ans_cell)
            pos = round(str2double(ans_cell{1}));
            if ~isnan(pos) && pos >= 1 && pos <= numel(app.TransmittedBits)
                runPipeline_cb([], [], pos);
            end
        end
    end

    function simulate_cb(src, ~)
        app = guidata(fig);

        % Check if a simulation is already running
        if app.IsSimulating
            % User clicked STOP
            app.IsSimulating = false;
            guidata(fig, app);
            set(src, 'String', 'Run 100-Trial Simulation', 'BackgroundColor', [0.15 0.35 0.55]);
            return;
        end

        % --- START THE SIMULATION ---
        app.IsSimulating = true;
        guidata(fig, app);

        % Change button to a red STOP button
        set(src, 'String', 'STOP SIMULATION', 'BackgroundColor', [0.8 0.2 0.2]);

        for k = 1:100
            % Fetch the latest app state to check for interrupts
            app = guidata(fig);
            if ~app.IsSimulating
                break; % Exit loop immediately if user clicked STOP
            end

            runPipeline_cb([], [], []);

            % drawnow allows Octave to process the STOP button click mid-loop
            drawnow;
        end

        % Reset button back to normal when finished (or manually stopped)
        app = guidata(fig);
        app.IsSimulating = false;
        guidata(fig, app);
        set(src, 'String', 'Run 100-Trial Simulation', 'BackgroundColor', [0.15 0.35 0.55]);
    end

    function reset_cb(~, ~)
        app = guidata(fig);
        app.Stats = struct('VRC', [0 0 0], 'CRC', [0 0 0], 'Hamming', [0 0 0]);
        guidata(fig, app);
        renderBits(pnlOrig, []); renderBits(pnlTx, []);
        renderBits(pnlRx, []); renderBits(pnlCorr, []);
        set(uiLampErr, 'BackgroundColor', [0.6 0.6 0.6]);
        set(uiLampCorr, 'BackgroundColor', [0.6 0.6 0.6]);
        set(uiErrPos, 'String', 'Error Position: -');
        refreshAnalytics();
    end

    function runPipeline_cb(~, ~, manualPos)
        app = guidata(fig);

        % 1. BULLETPROOF INPUT PARSING FOR OCTAVE
        str = get(uiInput, 'String');
        if iscell(str), str = str{1}; end % Handle cell array edge case
        str(isspace(str)) = []; % Remove all spaces

        % Check if empty or contains non-binary characters
        if isempty(str) || ~all(str == '0' | str == '1')
            errordlg('Please enter a valid binary string using only 0s and 1s.', 'Invalid Input');

            % If simulation is running, stop it to prevent endless error popups
            if app.IsSimulating
                app.IsSimulating = false;
                guidata(fig, app);
            end
            return;
        end
        bits = str - '0'; % Convert char array to double array
        app.OriginalBits = bits;

        % 2. Encode
        techIdx = get(uiTech, 'Value');
        if techIdx == 1
            tech = 'VRC'; tx = vrcEncode(bits);
        elseif techIdx == 2
            tech = 'CRC'; gNames = get(uiGen, 'String'); g = crcGenerator(gNames{get(uiGen, 'Value')});
            tx = crcEncode(bits, g);
        else
            tech = 'Hamming'; tx = hammingEncodeSECDED(bits);
        end
        app.TransmittedBits = tx;

        % 3. Channel (Inject Errors)
        rx = tx; errPos = [];
        if nargin == 3 && ~isempty(manualPos)
            rx(manualPos) = ~rx(manualPos);
            errPos = manualPos;
        else
            p = get(uiProb, 'Value');
            flips = rand(1, numel(tx)) < p;
            rx(flips) = ~rx(flips);
            errPos = find(flips);
        end
        app.ReceivedBits = rx;

        % 4. Decode / Check
        detected = false; correctedWord = rx;
        syndromePos = []; correctionStatus = '';

        if techIdx == 1
            detected = vrcCheck(rx);
        elseif techIdx == 2
            gNames = get(uiGen, 'String'); g = crcGenerator(gNames{get(uiGen, 'Value')});
            detected = crcCheck(rx, g);
        else
            [correctedWord, syn, correctionStatus] = hammingDecodeSECDED(rx);
            detected = ~strcmp(correctionStatus, 'No Error');
            if syn ~= 0; syndromePos = syn + 1; end
        end
        app.CorrectedBits = correctedWord;

        % 5. Update Stats
        app.Stats.(tech)(1) = app.Stats.(tech)(1) + 1; % trials
        if detected; app.Stats.(tech)(2) = app.Stats.(tech)(2) + 1; end % detected
        guidata(fig, app);

        % 6. Render UI Bit Blocks
        renderBits(pnlOrig, bits);
        renderBits(pnlTx, tx);

        rxColors = repmat({[0.93 0.95 0.98]}, 1, numel(rx));
        for idx = find(rx ~= tx)
            rxColors{idx} = [0.95 0.5 0.5]; % Red Corrupted
        end
        renderBits(pnlRx, rx, rxColors);

        if techIdx == 3 % Hamming
            corrColors = repmat({[0.93 0.95 0.98]}, 1, numel(correctedWord));
            for idx = find(correctedWord ~= rx)
                corrColors{idx} = [1.0 0.7 0.3]; % Orange Corrected
            end
            renderBits(pnlCorr, correctedWord, corrColors);
        else
            renderTextMsg(pnlCorr, '[N/A - Detection Only (Cannot correct)]');
        end

        % Update Lamps & Status
        if detected
            set(uiLampErr, 'BackgroundColor', [0.85 0.2 0.2]); % Red
        else
            set(uiLampErr, 'BackgroundColor', [0.2 0.75 0.2]); % Green
        end

        if ~isempty(syndromePos)
            set(uiErrPos, 'String', sprintf('Error Position: bit %d', syndromePos));
        elseif ~isempty(errPos)
            set(uiErrPos, 'String', sprintf('Error Position: bit(s) %s', mat2str(errPos)));
        else
            set(uiErrPos, 'String', 'Error Position: none');
        end

        if techIdx == 3
            if strcmp(correctionStatus, 'Single-bit error corrected')
                set(uiLampCorr, 'BackgroundColor', [0.2 0.75 0.2]); % Green
            elseif strcmp(correctionStatus, 'No Error')
                set(uiLampCorr, 'BackgroundColor', [0.6 0.6 0.6]); % Gray
            else
                set(uiLampCorr, 'BackgroundColor', [1.0 0.65 0.0]); % Amber
            end
        else
            set(uiLampCorr, 'BackgroundColor', [0.6 0.6 0.6]); % Gray
        end

        refreshAnalytics();
        drawnow;
    end

    % =========================================================================
    % HELPER FUNCTIONS (Visualization)
    % =========================================================================

    function renderBits(panel, bits, colors)
        delete(allchild(panel));
        if isempty(bits); return; end

        n = numel(bits);
        if nargin < 3 || isempty(colors)
            colors = repmat({[0.93 0.95 0.98]}, 1, n);
        end

        % Tightly packed boxes for visualizing the bits
        w = 1 / n;
        for i = 1:n
            uicontrol('Parent', panel, 'Style', 'text', 'String', num2str(bits(i)), ...
                      'Units', 'normalized', 'Position', [(i-1)*w, 0.05, w-0.01, 0.9], ...
                      'FontWeight', 'bold', 'FontSize', 12, ...
                      'BackgroundColor', colors{i}, 'ForegroundColor', [0 0 0]);
        end
    end

    function renderTextMsg(panel, msg)
        delete(allchild(panel));
        uicontrol('Parent', panel, 'Style', 'text', 'String', msg, ...
                  'Units', 'normalized', 'Position', [0 0.3 1 0.4], ...
                  'FontAngle', 'italic', 'ForegroundColor', [0.4 0.4 0.4]);
    end

    function refreshAnalytics()
        app = guidata(fig);
        names = {'VRC', 'CRC', 'Hamming'};
        rates = zeros(1, 3);

        for i = 1:3
            trials = app.Stats.(names{i})(1);
            detected = app.Stats.(names{i})(2);
            if trials > 0
                rates(i) = 100 * detected / trials;
            end
        end

        % Draw Bar Chart
        bar(axStats, 1:3, rates, 'FaceColor', [0.29 0.49 0.71]);
        set(axStats, 'XTick', 1:3, 'XTickLabel', names, 'YLim', [0 115]);
        title(axStats, 'Detection Performance Data');
        ylabel(axStats, 'Detection Rate (%)');
        grid(axStats, 'on');

        % Overlay percentage labels directly on the chart
        for i = 1:3
            if app.Stats.(names{i})(1) > 0
                text(axStats, i, rates(i) + 5, sprintf('%.1f%%', rates(i)), ...
                     'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 10);
            end
        end
    end
end

% =========================================================================
% NOTE: The math logic functions (vrcEncode, crcEncode, hammingEncodeSECDED,
% etc.) should remain at the very bottom of this file or in their own
% separate .m files in the same directory, exactly as you had them before!
% =========================================================================
