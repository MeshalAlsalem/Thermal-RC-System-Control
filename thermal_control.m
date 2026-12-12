%% Temperature Control of a First-Order Thermal (RC) System
% Course: Automatic Control Systems Lab - King Khalid University
% Group Members:
% 1. Meshal Zaid Ali Asiri
% 2. Meshal Nasser Alsalem
% 3. Faisal Sultan Ali Asiri

clc;
clear;
close all;

%% PART 1: System Modeling and Open-Loop Analysis
% Physical parameters of the thermal RC plant
R_th = 2;          % Thermal resistance (deg C/W)
C_th = 50;         % Thermal capacitance (J/deg C)
T_ambient = 25;    % Ambient temperature (deg C)
P = 10;            % Heater input power (W)

% Thermal time constant (tau = R_th * C_th)
tau = R_th * C_th;

fprintf('=====================================================\n');
fprintf('PART 1: PLANT MODELING & OPEN-LOOP ANALYSIS\n');
fprintf('=====================================================\n');
fprintf('Time Constant (tau) = %.2f seconds\n', tau);

% First-order plant transfer function: G(s) = R_th / (tau*s + 1)
s = tf('s');
G = R_th / (tau * s + 1);

disp('Thermal System Transfer Function G(s):');
G

% Open-loop step response simulation (0 to 600 seconds)
t_ol = 0:1:600;
delta_T_ol = step(P * G, t_ol);   % Temperature rise due to 10 W heater
T_ol = T_ambient + delta_T_ol;    % Actual chamber temperature (deg C)
T_final = T_ambient + P * R_th;   % Theoretical steady-state temperature

% Plot Figure 1: Open-loop temperature response
figure('Name', 'Figure 1: Open-Loop Response', 'Color', 'w');
plot(t_ol, T_ol, 'b', 'LineWidth', 2);
hold on;
yline(T_final, '--r', 'Steady-State Temperature (45 \circC)', 'LineWidth', 1.5);
grid on;
xlabel('Time (seconds)');
ylabel('Temperature (\circC)');
title('Open-Loop Temperature Response (10 W Heater Input)');
legend('Temperature Response', 'Steady-State Temperature', 'Location', 'SouthEast');

% Extract and display open-loop time-domain metrics
info_ol = stepinfo(P * G);
fprintf('Rise Time (10%%-90%%) = %.2f seconds\n', info_ol.RiseTime);
fprintf('Settling Time (2%%)  = %.2f seconds\n', info_ol.SettlingTime);
fprintf('Overshoot           = %.2f %%\n', info_ol.Overshoot);
fprintf('Final Temperature   = %.2f deg C\n\n', T_final);

%% PART 2: Closed-Loop Controller Design (P vs. PI Controller)
% Desired temperature setpoint and required temperature rise
T_setpoint = 60;                        % Target temperature (deg C)
delta_T_ref = T_setpoint - T_ambient;   % Required rise = 35 deg C

% Controller gains
Kp = 12.0;   % Proportional gain
Ki = 1.0;    % Integral gain

% Define P and PI controllers
C_p = Kp;
C_pi = Kp + Ki / s;

% Unity-feedback closed-loop transfer functions
T_cl_p = feedback(C_p * G, 1);
T_cl_pi = feedback(C_pi * G, 1);

% Simulate closed-loop responses over 100 seconds
t_cl = 0:0.5:100;
T_p = T_ambient + step(delta_T_ref * T_cl_p, t_cl);
T_pi = T_ambient + step(delta_T_ref * T_cl_pi, t_cl);

% Compute closed-loop step response characteristics
info_p = stepinfo(T_cl_p);
info_pi = stepinfo(T_cl_pi);

fprintf('=====================================================\n');
fprintf('PART 2: CLOSED-LOOP CONTROLLER COMPARISON (Target: 60 deg C)\n');
fprintf('=====================================================\n');
fprintf('--- P Controller (Kp = %.1f) ---\n', Kp);
fprintf('Rise Time         = %.2f seconds\n', info_p.RiseTime);
fprintf('Settling Time     = %.2f seconds\n', info_p.SettlingTime);
fprintf('Overshoot         = %.2f %%\n', info_p.Overshoot);
fprintf('Final Temperature = %.2f deg C\n\n', T_ambient + delta_T_ref * dcgain(T_cl_p));

fprintf('--- PI Controller (Kp = %.1f, Ki = %.1f) ---\n', Kp, Ki);
fprintf('Rise Time         = %.2f seconds\n', info_pi.RiseTime);
fprintf('Settling Time     = %.2f seconds\n', info_pi.SettlingTime);
fprintf('Overshoot         = %.2f %%\n', info_pi.Overshoot);
fprintf('Final Temperature = %.2f deg C\n\n', T_ambient + delta_T_ref * dcgain(T_cl_pi));

% Plot Figure 2: Closed-loop P vs. PI comparison
figure('Name', 'Figure 2: Closed-Loop P vs PI', 'Color', 'w');
plot(t_cl, T_p, 'b-', 'LineWidth', 2);
hold on;
plot(t_cl, T_pi, 'r-', 'LineWidth', 2);
yline(T_setpoint, '--k', 'Desired Setpoint (60 \circC)', 'LineWidth', 1.5);
grid on;
xlabel('Time (seconds)');
ylabel('Temperature (\circC)');
title('Closed-Loop Temperature Control: P vs. PI Controller');
legend('P Controller (Kp = 12)', 'PI Controller (Kp = 12, Ki = 1)', ...
       'Desired Setpoint (60 \circC)', 'Location', 'SouthEast');

%% PART 3: Stability & Steady-State Error Analysis
% Compute open-loop and closed-loop poles
poles_ol = pole(G);
poles_p = pole(T_cl_p);
poles_pi = pole(T_cl_pi);

% Compute steady-state errors in deg C and percentage
ess_p_deg = delta_T_ref * (1 - dcgain(T_cl_p));
ess_pi_deg = delta_T_ref * (1 - dcgain(T_cl_pi));
ess_p_pct = (1 - dcgain(T_cl_p)) * 100;
ess_pi_pct = (1 - dcgain(T_cl_pi)) * 100;

fprintf('=====================================================\n');
fprintf('PART 3: STABILITY & STEADY-STATE ERROR ANALYSIS\n');
fprintf('=====================================================\n');
fprintf('Open-Loop Pole      : %.4f\n', poles_ol);
fprintf('Closed-Loop P Pole  : %.4f\n', poles_p);
fprintf('Closed-Loop PI Poles:\n');
for k = 1:length(poles_pi)
    fprintf('  Pole %d = %.4f %+.4fi\n', k, real(poles_pi(k)), imag(poles_pi(k)));
end

% Programmatic stability verification
if isstable(G) && isstable(T_cl_p) && isstable(T_cl_pi)
    fprintf('Stability Conclusion: All systems are stable.\n\n');
else
    fprintf('Stability Conclusion: At least one system is unstable.\n\n');
end

fprintf('Steady-State Error (P) : %.2f deg C (%.2f%%)\n', ess_p_deg, ess_p_pct);
fprintf('Steady-State Error (PI): %.2f deg C (%.2f%%)\n', ess_pi_deg, ess_pi_pct);
fprintf('=====================================================\n');

% Plot Figure 3: Pole-zero map for stability verification
figure('Name', 'Figure 3: Pole-Zero Map', 'Color', 'w');
pzmap(G, 'b', T_cl_pi, 'r');
grid on;
title('Pole-Zero Map: Open-Loop Plant vs. Closed-Loop PI System');
legend('Open-Loop Plant G(s)', 'Closed-Loop PI System', 'Location', 'NorthWest');
```[cite: 6, 7, 8, 9, 10]

3. اضغط على الزر الأخضر **`Commit changes...`** في أعلى اليمين، ثم اضغط **`Commit changes`** مرة ثانية في النافذة الصغيرة للتأكيد[cite: 15].

---

### الخطوة 2: كتابة ملف الواجهة (`README.md`) بدون روابط صور حالياً
1. بعد ما يحفظ الكود ويرجعك للصفحة الرئيسية للمستودع، اضغط على **رمز القلم ✏️** الموجود داخل مربع `README`[cite: 14].
2. امسح الكلام الموجود بداخله، والصق هذا النص الشامل والجاهز باللغة الإنجليزية (جهزته لك بدون روابط صور مؤقتاً عشان يطلع نظيف ومرتب):

```markdown
# Temperature Control of a First-Order Thermal (RC) System

A MATLAB-based simulation and control system design project modeling a first-order thermal Resistance-Capacitance (RC) plant. This project analyzes the open-loop thermal behavior and compares **Proportional (P)** and **Proportional-Integral (PI)** controllers to achieve fast, stable, and accurate temperature regulation from ambient ($25^\circ\text{C}$) to a target setpoint ($60^\circ\text{C}$).

---

## Real-World Applications & Engineering Value
Thermal regulation is a foundational challenge in embedded and industrial engineering. The control principles demonstrated in this repository directly apply to:
* **Industrial Automation:** Reflow soldering ovens, chemical reactors, and plastic extrusion heaters requiring precise thermal profiles.
* **Smart Systems & HVAC:** Energy-efficient climate control and smart thermostats minimizing steady-state drift.
* **Medical & Lab Equipment:** Incubators and PCR thermal cyclers where zero steady-state error is critical.

### Key Engineering Skills Demonstrated
* **Mathematical Modeling:** Deriving differential equations from energy conservation laws and converting them into Laplace-domain transfer functions $G(s)$.
* **Controller Design & Tuning:** Balancing transient response speed against overshoot using P and PI control topologies.
* **Stability & Error Analysis:** Evaluating system poles in the s-plane (Pole-Zero mapping) and calculating steady-state error ($e_{ss}$) for Type 0 vs. Type 1 systems.

---

## System Model & Parameters
Based on energy conservation, the thermal plant is governed by:
$$C_{th} \cdot \frac{d\Delta T}{dt} + \frac{1}{R_{th}} \cdot \Delta T = P(t)$$

Taking the Laplace transform yields the first-order transfer function:
$$G(s) = \frac{\Delta T(s)}{P(s)} = \frac{R_{th}}{\tau s + 1} = \frac{2}{100s + 1}$$

| Parameter | Symbol | Value | Unit |
| :--- | :---: | :---: | :---: |
| **Thermal Resistance** | $R_{th}$ | 2 | $^\circ\text{C/W}$ |
| **Thermal Capacitance** | $C_{th}$ | 50 | $\text{J/}^\circ\text{C}$ |
| **Time Constant** | $\tau$ | 100 | $\text{s}$ |
| **Ambient Temperature** | $T_{ambient}$ | 25 | $^\circ\text{C}$ |
| **Heater Input Power** | $P$ | 10 | $\text{W}$ |
| **Target Setpoint** | $T_{setpoint}$ | 60 | $^\circ\text{C}$ |

---

## Controller Design & Closed-Loop Equations
To track the $60^\circ\text{C}$ setpoint ($\Delta T_{ref} = 35^\circ\text{C}$), unity negative feedback was applied using two control strategies:

1. **Proportional (P) Controller ($K_p = 12$):**
   $$T_{cl,P}(s) = \frac{24}{100s + 25} = \frac{0.96}{4s + 1}$$
   *Reduces the effective time constant to $4\text{ s}$ with zero overshoot, but leaves a permanent steady-state offset.*

2. **Proportional-Integral (PI) Controller ($K_p = 12, K_i = 1$):**
   $$C_{PI}(s) = 12 + \frac{1}{s} = \frac{12s + 1}{s} \implies T_{cl,PI}(s) = \frac{24s + 2}{100s^2 + 25s + 2}$$
   *The integral action forces the DC gain to $1$, eliminating steady-state error completely while maintaining asymptotic stability (closed-loop poles at $s = -0.1250 \pm 0.0661j$).*

---

## Simulation Results & Performance Comparison

| Metric | Open-Loop (10W) | P Controller ($K_p=12$) | PI Controller ($K_p=12, K_i=1$) |
| :--- | :---: | :---: | :---: |
| **Rise Time (10%–90%)** | $219.70\text{ s}$ | $8.79\text{ s}$ | **$5.81\text{ s}$** |
| **Settling Time (2%)** | $391.21\text{ s}$ | **$15.65\text{ s}$** | $36.45\text{ s}$ |
| **Overshoot (%)** | $0.00\%$ | $0.00\%$ | $13.94\%$ |
| **Final Temperature** | $45.00^\circ\text{C}$ | $58.60^\circ\text{C}$ | **$60.00^\circ\text{C}$** |
| **Steady-State Error ($e_{ss}$)** | $15.00^\circ\text{C}$ | $1.40^\circ\text{C}$ ($4.00\%$) | **$0.00^\circ\text{C}$ ($0.00\%$)** |

### Key Conclusions
* **Open-Loop:** Overdamped and sluggish, failing to reach the $60^\circ\text{C}$ setpoint ($15^\circ\text{C}$ shortfall).
* **P Control:** Fast response with zero overshoot, but introduces a $4.00\%$ steady-state error ($58.60^\circ\text{C}$).
* **PI Control:** Optimal choice for precision thermal regulation—achieves the exact $60.00^\circ\text{C}$ setpoint with zero steady-state error and verified stability.

---

## How to Run
1. Clone this repository:
   ```bash
   git clone [https://github.com/MeshalAlsalem/Thermal-RC-System-Control.git](https://github.com/MeshalAlsalem/Thermal-RC-System-Control.git)
