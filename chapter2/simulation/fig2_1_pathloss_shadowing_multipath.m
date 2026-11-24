%% Figure 2.1: Path Loss, Shadowing, and Multipath vs. Log Distance
% Andrea J. Goldsmith, Wireless Communications (2nd Ed.), Sec. 2.1 & 2.7
clear; close all; clc;
rng(11, 'twister');

%% Channel parameters
% shortcut: Fig. 2.1 in the book omits numerical axes; use indoor-scale Ch. 2 values (900 MHz, Ex. 2.3 gamma) and replace with site data when modeling a real link.
fc = 900e6;
c = 3e8;
lambda = c / fc;
dr = 1;                  % reference distance (m)
gamma = 3.71;            % path-loss exponent (Ex. 2.3)
K_dB = 20 * log10(lambda / (4 * pi * dr));
sigma_dB = 7;            % shadowing std dev (dB)
Xc = 5;                  % decorrelation distance (m), indoor scale (Sec. 2.1)
nPaths = 12;             % plane waves for spatial multipath fading

%% Distance grid (uniform in linear distance so wavelength and Xc scale physically)
dd = 0.03;               % ~lambda/11 to resolve multipath nulls
d = (dr:dd:40).';

%% Path loss alone, Eq. (2.25)
pathLoss_dB = K_dB - 10 * gamma * log10(d / dr);

%% Correlated log-normal shadowing via AR(1) filter, Eq. (2.44)-(2.45)
a = exp(-dd / Xc);
w = randn(size(d));
shadow_dB = filter(sigma_dB * sqrt(1 - a^2), [1, -a], w, a * sigma_dB * randn);
plShadow_dB = pathLoss_dB - shadow_dB;

%% Small-scale multipath fading (sum of unit-power plane waves)
theta = 2 * pi * rand(1, nPaths);
phi = 2 * pi * rand(1, nPaths);
h = sum(exp(1i * (2 * pi * (d / lambda) * cos(theta) + phi)), 2) / sqrt(nPaths);
multipath_dB = 20 * log10(abs(h));
combined_dB = plShadow_dB + multipath_dB;

%% Self-checks
slope = (pathLoss_dB(end) - pathLoss_dB(1)) / log10(d(end) / d(1));
assert(abs(slope + 10 * gamma) < 1e-9, 'Path-loss slope must equal -10*gamma dB/decade.');
assert(all(isfinite(combined_dB)), 'Received power contains non-finite values.');

%% Plot
x = log10(d / dr);
figure('Color', 'w', 'Position', [100, 100, 780, 480]);
hMulti = plot(x, combined_dB, 'Color', [0.55, 0.55, 0.55], 'LineWidth', 0.7); hold on;
hShad = plot(x, plShadow_dB, 'Color', [0.05, 0.35, 0.75], 'LineStyle', ':', 'LineWidth', 1.8);
hPL = plot(x, pathLoss_dB, 'k--', 'LineWidth', 1.5);
grid on;
xlim([0, x(end)]);
xlabel('log_{10}(d / d_r)');
ylabel('P_r / P_t (dB)');
title('Path Loss, Shadowing, and Multipath vs. Log Distance (Fig. 2.1)');
legend([hPL, hShad, hMulti], ...
       'Path Loss Alone (includes Average Shadowing)', ...
       'Shadowing and Path Loss', ...
       'Multipath, Shadowing, and Path Loss', ...
       'Location', 'northeast');
