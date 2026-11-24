%% Figure 2.4: Two-Ray Model Received Power vs. Distance
% Andrea J. Goldsmith, Wireless Communications (2nd Ed.), Sec. 2.4, Eq. (2.14)
clear; close all; clc;

%% Parameters (Goldsmith, p. 34)
fc = 900e6;
c = 3e8;
lambda = c / fc;
ht = 50;                 % transmit antenna height (m)
hr = 2;                  % receive antenna height (m)
R = -1;                  % ground reflection coefficient
G0 = 1; G1 = 1;          % unity antenna gains
dr = 1;                  % reference distance for 0 dB normalization (m)

%% Distance grid: 1 m to 100 km
d = logspace(0, 5, 200000).';

%% Exact two-ray path lengths and received power, Eq. (2.14)-(2.15)
d0 = sqrt((ht - hr)^2 + d.^2);
d1 = sqrt((ht + hr)^2 + d.^2);
dphi = 2 * pi * (d1 - d0) / lambda;
E = (lambda / (4 * pi)) * (sqrt(G0) ./ d0 + R * sqrt(G1) .* exp(-1i * dphi) ./ d1);
Pr = abs(E).^2;

% Normalize to 0 dB at d = dr = 1 m
Pr_dB = 10 * log10(Pr / Pr(1));

%% Critical distance, Eq. (2.23), and 3-segment piecewise linear model
dc = 4 * ht * hr / lambda;

pw_dB = zeros(size(d));
mid = (d >= ht) & (d < dc);
far = d >= dc;
pw_dB(mid) = -20 * log10(d(mid) / ht);
pw_dB(far) = -20 * log10(dc / ht) - 40 * log10(d(far) / dc);

%% Self-checks
assert(abs(Pr_dB(1)) < 1e-12, 'Power at d = dr must be 0 dB.');
assert(abs(dc - 1200) < 1e-9, 'Critical distance dc must be 1200 m.');
[~, i10k] = min(abs(d - 1e4));
farSlope = Pr_dB(end) - Pr_dB(i10k);
assert(abs(farSlope + 40) < 0.1, 'Far-field falloff (10 km to 100 km) must be ~-40 dB/decade.');

%% Plot
x = log10(d);
figure('Color', 'w', 'Position', [100, 100, 780, 520]);
plot(x, Pr_dB, 'k-', 'LineWidth', 0.8); hold on;
plot(x, pw_dB, 'k--', 'LineWidth', 1.4);
xline(log10(ht), 'k:', 'LineWidth', 1.2);
xline(log10(dc), 'k-.', 'LineWidth', 1.2);
grid on;
xlim([0, 5]);
ylim([-120, 40]);
xlabel('log_{10}(d)');
ylabel('Received power P_r (dB)');
title('Two-ray model, received signal power, G_1 = 1 (Fig. 2.4)');
legend('Two-ray model Power Falloff', ...
       'Piecewise linear approximation', ...
       'Transmit antenna height (h_t)', ...
       'Critical distance (d_c)', ...
       'Location', 'southwest');
