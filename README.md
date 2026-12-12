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
1. Clone this repository using: `git clone [https://github.com/MeshalAlsalem/Thermal-RC-System-Control.git](https://github.com/MeshalAlsalem/Thermal-RC-System-Control.git)`
2. Open **MATLAB** (requires the Control System Toolbox).
3. Run `thermal_control.m` to compute time-domain step metrics, verify pole stability, and generate all three response plots.

---

## Contributors
* **Meshal Nasser Alsalem**
* **Meshal Zaid Ali Asiri**
* **Faisal Sultan Ali Asiri**

