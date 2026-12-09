%% TORQUE WRENCH DESIGN TOOL  -  MAE 3270 Last HW
% HOW TO USE:  1) type materials from Granta into SECTION 1
%              2) type the dimensions you want to try into SECTION 2
%              3) press Run. Designs are checked, scored and ranked.
% Units: inches, pounds, ksi (= 1000 psi), Msi (= 1,000,000 psi)

clear; clc;

%% ======================== SECTION 1: MATERIALS =========================
% One row per material. Leave row 1 (the baseline) alone.
% Granta gives ranges, so the last column says which end to type in.
%
%  E        Young's modulus                          [Msi]           MIDDLE
%  strength YIELD strength (TENSILE if brittle)      [ksi]           LOW end
%  KIC      fracture toughness                       [ksi*sqrt(in)]  LOW end
%  fatigue  fatigue strength model, stress amplitude [ksi]           LOW end
%           (click Parameters: 1e5 cycles, stress ratio -1)
%  density  [lb/in^3]                                                MIDDLE
%  price    [USD/lb]                                                 MIDDLE
%  recyc    Recycle: 'yes' or 'no'
%  corros   Water (fresh): 'excellent', 'acceptable', 'limited' or 'unacceptable'
%  machin   Machining speed [sfm]: just type the number. The script rates it.
%           (the baseline uses the assignment's word, 'average', instead)
%
%  If Granta shows metric:  GPa*0.145 = Msi       MPa*0.145 = ksi
%     MPa*sqrt(m)*0.910 = ksi*sqrt(in)     kg/m^3 * 3.613e-5 = lb/in^3
%     USD/kg * 0.4536 = USD/lb
%
%        name                   E      strength KIC     fatigue  density  price recyc  corros        machin
mats = {
        %'xxxxxxxxxxxxxx',     xxxx,  xxx,     xxxx,   xxx,     xxxxx,   xxxx, 'xxx', 'xxxxxxxxxx',  xx 
        'M42 Steel (baseline)', 32.0,  370,     15,     150,     0.290,   6.0,  'yes', 'acceptable', 'average'
        'Ti-6Al-4V aged',       16.7,  148,     74.6,   97.1,    0.160,   11.6, 'yes', 'excellent',   39
        'Ti-10V-2Fe-3Al',       16.4,  145,     49.1,   103,     0.167,   16.4, 'yes', 'excellent',   35 
        'Ti-3Al-8V-6Cr-4Mo-4Zr',14.5,  160,     54.6,   107,     0.173,   13.55,'yes', 'excellent',   22 
        'PH 13-8 Mo H1000',     29.0,  190,     79.2,   107,     0.278,   3.73, 'yes', 'excellent',   26 
        'AISI 4340 425°C',      29.7,  178,     71.9,   89.4,    0.282,   0.76, 'yes', 'acceptable',  34
       };

%% ======================== SECTION 2: YOUR DESIGNS ======================oil quenched & tempered at 425°C
% One row per attempt. Material = row number in Section 1.
% h = width (the direction it bends), b = thickness, L = length   [in]
% Leave row 1 (the baseline) alone.
%
%            name          material   h      b      L
designs = {
            'Baseline',       1,    0.45,  0.50,   16
            'Attempt 1',      2,    0.40,  0.50,   16
          };

%% ======================== SECTION 3: AUTO-SEARCH =======================
% Tries many h and b values for each material and keeps the best scorer.
runSearch = true;             % set to false to switch off
hTry      = 0.375:0.025:0.75; % starts at 0.375 so the 3/8" drive fits on the bar
bTry      = 0.300:0.025:0.75;
Ltry      = 16;
headroom  = 1.10;             % search results must beat each requirement by 10%

%% ======================== SECTION 4: SCORING ===========================
% A design that fails ANY requirement scores 0. Otherwise it is out of 100.
% These weights are a judgment call, not from the assignment. Change freely,
% but keep the total at 100.
wDeflection = 40;   % 0 points at 1.0 in, full points at 2.0 in or more
wCost       = 20;   % full points at $0,   0 points at $10 or more
wWeight     = 15;   % full points at 0 lb, 0 points at 1.5 lb or more
wRecycle    = 10;
wCorrosion  = 10;
wMachine    =  5;

% Machining speed cutoffs [sfm]. Rough values, not from Granta.
sfmAverage   =  50;   % below this is 'poor'
sfmGood      = 100;
sfmExcellent = 200;

%% ================= FIXED BY THE ASSIGNMENT (do not change) =============
T       = 600;    % rated torque [in-lbf]
a       = 0.04;   % assumed crack depth [in]
dDrive  = 0.375;  % square drive side [in]
reqDefl = 1.0;    % minimum deflection [in]
reqXo   = 2.0;    % minimum safety factor, strength
reqXK   = 2.0;    % minimum safety factor, crack growth
reqXS   = 1.5;    % minimum safety factor, fatigue

%% ===================== CALCULATIONS (no need to edit) ==================
nMat = size(mats,1);
nMan = size(designs,1);

% --- turn the word ratings into numbers from 0 to 1 ---
rateRec = zeros(nMat,1); rateCor = zeros(nMat,1); rateMac = zeros(nMat,1);
macText = cell(nMat,1);
for i = 1:nMat
    switch lower(mats{i,8})
        case 'yes', rateRec(i) = 1;
        case 'no',  rateRec(i) = 0;
        otherwise,  error('Material row %d: recyc must be yes or no.', i);
    end
    switch lower(mats{i,9})
        case 'excellent',    rateCor(i) = 1;
        case 'acceptable',   rateCor(i) = 2/3;
        case {'limited','limited use'},      rateCor(i) = 1/3;
        case 'unacceptable', rateCor(i) = 0;
        otherwise, error('Material row %d: corros word not recognized.', i);
    end
    if isnumeric(mats{i,10})            % machining speed typed as a number
        sfm = mats{i,10};
        if     sfm >= sfmExcellent, rating = 'excellent';
        elseif sfm >= sfmGood,      rating = 'good';
        elseif sfm >= sfmAverage,   rating = 'average';
        else,                       rating = 'poor';
        end
        macText{i} = sprintf('%s (%g sfm)', rating, sfm);
    else                                % typed as a word
        rating = lower(mats{i,10});
        macText{i} = rating;
    end
    switch rating
        case 'excellent', rateMac(i) = 1;
        case 'good',      rateMac(i) = 2/3;
        case 'average',   rateMac(i) = 1/3;
        case 'poor',      rateMac(i) = 0;
        otherwise, error('Material row %d: machin must be a number or a rating word.', i);
    end
end

% --- list every design: yours first, then the auto-search ones ---
name = designs(:,1);
m = cell2mat(designs(:,2));
h = cell2mat(designs(:,3));
b = cell2mat(designs(:,4));
L = cell2mat(designs(:,5));
if any(m < 1) || any(m > nMat) || any(m ~= round(m))
    error('Section 2: a material number does not match a row in Section 1.');
end
if runSearch
    [H,B,K] = ndgrid(hTry, bTry, 2:nMat);      % skips the baseline material
    h = [h; H(:)];
    b = [b; B(:)];
    m = [m; K(:)];
    L = [L; Ltry*ones(numel(H),1)];w
end

% --- look up each design's material properties (converted to psi) ---
prop   = cell2mat(mats(:,2:7));
E      = prop(m,1)*1e6;
su     = prop(m,2)*1e3;
KIC    = prop(m,3)*1e3;
sf     = prop(m,4)*1e3;
rho    = prop(m,5);
price  = prop(m,6);

% --- beam formulas: handle = cantilever clamped at the drive ---
stress = 6*T ./ (b.*h.^2);                     % max bending stress [psi]
defl   = 4*T*L.^2 ./ (E.*b.*h.^3);             % load point deflection [in]
Xo     = su  ./ stress;                        % strength safety factor
XK     = KIC ./ (1.12*stress*sqrt(pi*a));      % crack growth safety factor
XS     = sf  ./ stress;                        % fatigue safety factor
weight = rho.*b.*h.*L;                         % [lb]
cost   = price.*weight;                        % [USD]

% --- extra check: twisting of the 3/8" square drive (estimate) ---
% This stress does not depend on h or b, only on the material choice.
% In pure twisting, max normal stress = max shear stress.
sDrive  = T/(0.208*dDrive^3);
driveOK = su./sDrive >= reqXo & sf./sDrive >= reqXS & ...
          KIC./(1.12*sDrive*sqrt(pi*a)) >= reqXK;

% --- pass/fail: each column is result divided by requirement (>= 1 passes) ---
ratio = [defl/reqDefl, Xo/reqXo, XK/reqXK, XS/reqXS];
[worst, iWorst] = min(ratio, [], 2);
pass  = worst >= 1;

% --- score ---
clip  = @(x) min(max(x,0),1);
score = wDeflection*clip(defl - 1) + wCost*clip(1 - cost/10) ...
      + wWeight*clip(1 - weight/1.5) + wRecycle*rateRec(m) ...
      + wCorrosion*rateCor(m) + wMachine*rateMac(m);
score(~pass) = 0;

%% ============================ PRINT RESULTS ============================
% --- does the script reproduce the assignment's baseline numbers? ---
got  = [defl(1) stress(1)/1e3 Xo(1) XK(1) XS(1) weight(1) cost(1)];
want = [0.421   35.56         10.4  1.06  4.22  1.04      6.26];
if all(abs(got - want) <= 0.01*want)
    fprintf('Baseline check: OK, matches the assignment.\n\n');
else
    fprintf('Baseline check: DOES NOT MATCH. Did row 1 get edited?\n\n');
end

% --- detailed report for each of your designs ---
word = {'FAIL','pass'};
for i = 1:nMan
    fprintf('--- %s: %s, h = %.3f, b = %.3f, L = %.1f in ---\n', ...
            name{i}, mats{m(i),1}, h(i), b(i), L(i));
    fprintf('  Max stress               %8.2f ksi\n', stress(i)/1e3);
    fprintf('  Deflection               %8.3f in    need >= %.1f   %s\n', defl(i), reqDefl, word{1+(ratio(i,1)>=1)});
    fprintf('  Safety factor, strength  %8.2f       need >= %.1f   %s\n', Xo(i), reqXo, word{1+(ratio(i,2)>=1)});
    fprintf('  Safety factor, crack     %8.2f       need >= %.1f   %s\n', XK(i), reqXK, word{1+(ratio(i,3)>=1)});
    fprintf('  Safety factor, fatigue   %8.2f       need >= %.1f   %s\n', XS(i), reqXS, word{1+(ratio(i,4)>=1)});
    fprintf('  Weight %.2f lb | Cost $%.2f | Recyclable: %s | Corrosion: %s | Machinability: %s\n', ...
            weight(i), cost(i), mats{m(i),8}, mats{m(i),9}, macText{m(i)});
    if pass(i)
        fprintf('  RESULT: PASSES ALL, score %.1f / 100\n', score(i));
    else
        fprintf('  RESULT: FAILS, score 0\n');
    end
    if h(i) < dDrive
        fprintf('  Note: handle is narrower than the 3/8" drive, so it needs a wider head in CAD.\n');
    end
    fprintf('\n');
end

% --- pick the best auto-search design for each material ---
show = (1:nMan)';
if runSearch
    for k = 2:nMat
        idx = (nMan+1:numel(m))';
        idx = idx(m(idx) == k & worst(idx) >= headroom);
        if isempty(idx)
            fprintf('Auto-search: no size works for %s.\n', mats{k,1});
        else
            [~, j] = max(score(idx));
            show = [show; idx(j)];                                %#ok<AGROW>
            name{idx(j),1} = 'Auto-search';
        end
    end
end

% --- ranking table: best score first, then closest to passing ---
[~, order] = sortrows([score(show), worst(show)], [-1 -2]);
show  = show(order);
limit = {'deflection','strength','crack','fatigue'};
fprintf('\n===== RANKING (best first) =====\n');
fprintf('%-12s %-22s %6s %6s %6s %7s %6s %6s %6s %6s %7s  %-6s %-5s %6s  %s\n', ...
    'Design','Material','h','b','defl','stress','Xo','XK','XS','lb','cost','Drive','Pass','Score','Tightest');
for i = show'
    if driveOK(i), dw = 'ok'; else, dw = 'CHECK'; end
    if pass(i),    pw = 'YES'; else, pw = 'no'; end
    fprintf('%-12s %-22s %6.3f %6.3f %6.2f %7.1f %6.2f %6.2f %6.2f %6.2f %7.2f  %-6s %-5s %6.1f  %s\n', ...
        name{i}, mats{m(i),1}, h(i), b(i), defl(i), stress(i)/1e3, Xo(i), XK(i), XS(i), ...
        weight(i), cost(i), dw, pw, score(i), limit{iWorst(i)});
end
fprintf('\nTightest = the requirement this design is closest to failing (or fails the most).\n');
fprintf('Drive CHECK = the 3/8" drive may miss a safety factor (about %.0f ksi from twisting).\n', sDrive/1e3);
fprintf('              Not counted in Pass or Score. Look at the drive closely in ANSYS.\n');