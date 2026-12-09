---
layout: project
title: MAE2210 Final Project - Automobile A/C Refrigerant Conversion (R-134a to R-1234yf)
description: For my final project, I redesigned an automobile air-conditioning system to use R-1234yf instead of R-134a, keeping the same cooling capacity and operating temperatures, and evaluated how the compressor, expansion valve and system performance must change.
technologies: [Thermodynamics, Refrigerant Property Tables]
image: assets/images/mae2210_cycle_diagram.png
---

For my final project, I redesigned an automobile air-conditioning system to use R-1234yf instead of R-134a, keeping the same cooling capacity and operating temperatures, and evaluated how the compressor, expansion valve and system performance must change.


## R-134a Baseline and Conversion to R-1234yf


---

## 0. Given and sources

**Fixed design requirements (same for both refrigerants):**

| Parameter | Value |
|---|---|
| Evaporator cooling capacity, $$\dot Q_e$$ | 6.50 kW |
| Evaporator saturation temperature, $$T_e$$ | 5 °C |
| Condenser saturation temperature, $$T_c$$ | 50 °C |
| Compressor inlet superheat | 0 K (saturated vapor at state 1) |
| Condenser outlet subcooling | 0 K (saturated liquid at state 3) |
| Compressor isentropic efficiency, $$\eta_c$$ | 0.75 |
| Expansion valve | Isenthalpic, $$h_4 = h_3$$ |

**Assumptions:** steady state; negligible pressure losses in the heat exchangers and lines; negligible changes in kinetic and potential energy.

**Property sources (R-1234yf):**
- Saturation properties: supplied R-1234yf Temperature Table (ASHRAE data), with rows at 5 °C and 50 °C.
- Superheated vapor: supplied R-1234yf superheated-vapor tables (Chemours Opteon YF).
- **Reference-state check:** both tables use the same reference state. At $$P = 13$$ bar and $$T = 50\,°\text{C}$$ (essentially saturated, $$T_{sat} = 49.93\,°\text{C}$$), the superheated table gives $$h = 392.0$$ kJ/kg and $$s = 1.6090$$ kJ/(kg·K). The saturation table gives $$h_g(50\,°\text{C}) = 391.98$$ kJ/kg and $$s_g = 1.6092$$ kJ/(kg·K). These agree, so properties from the two tables can be used together.

All pressures are absolute.

---

## 1. Part A: R-1234yf operating pressures

From the R-1234yf saturated-temperature table:

$$P_1 = P_4 = P_{sat}(5\,°\text{C}) = 3.731 \text{ bar}$$

$$P_2 = P_3 = P_{sat}(50\,°\text{C}) = 13.023 \text{ bar}$$

Compressor pressure ratio:

$$r_p = \frac{P_2}{P_1} = \frac{13.023}{3.731} = 3.49$$

**Comparison with R-134a:** $$r_{p,134a} = 3.64$$. The R-1234yf pressure ratio is about **4.1% lower**. The evaporator pressure is slightly higher (+2.9%) and the condenser pressure slightly lower (−1.3%).

---

## 2. Part B: Thermodynamic states

### State 1: Saturated vapor at 5 °C (compressor inlet)

From the saturated-temperature table at $$T = 5\,°\text{C}$$:

$$h_1 = h_g = 366.52 \text{ kJ/kg}, \qquad s_1 = s_g = 1.5987 \text{ kJ/(kg·K)}, \qquad v_1 = v_g = 0.04824 \text{ m}^3\text{/kg}$$

### State 3: Saturated liquid at 50 °C (condenser outlet)

From the saturated-temperature table at $$T = 50\,°\text{C}$$:

$$h_3 = h_f = 269.85 \text{ kJ/kg}$$

### State 4: Expansion-valve outlet

Isenthalpic expansion:

$$h_4 = h_3 = 269.85 \text{ kJ/kg}$$

Quality at the evaporator pressure, with $$h_f = 206.51$$ kJ/kg and $$h_g = 366.52$$ kJ/kg at 5 °C:

$$x_4 = \frac{h_4 - h_f}{h_g - h_f} = \frac{269.85 - 206.51}{366.52 - 206.51} = \frac{63.34}{160.01} = 0.396$$

### State 2s: Isentropic compressor outlet

Conditions: $$s_{2s} = s_1 = 1.5987$$ kJ/(kg·K) and $$P_{2s} = P_2 = 13.023$$ bar.

**Region check.** At 50 °C (the condenser pressure), the saturation table gives:

$$s_f = 1.2312 \text{ kJ/(kg·K)}, \qquad s_g = 1.6092 \text{ kJ/(kg·K)}$$

Since

$$s_f < s_{2s} = 1.5987 < s_g = 1.6092,$$

**state 2s lies inside the saturation dome** (a liquid–vapor mixture), not in the superheated region. This is confirmed by the superheated table: the lowest entry in the 13 bar block (50 °C) already has $$s = 1.6090 > s_1$$, so no superheated state at this pressure has $$s = s_1$$.

Quality and enthalpy at 2s, using $$h_f = 269.85$$ kJ/kg and $$h_g = 391.98$$ kJ/kg at 50 °C:

$$x_{2s} = \frac{s_{2s} - s_f}{s_g - s_f} = \frac{1.5987 - 1.2312}{1.6092 - 1.2312} = \frac{0.3675}{0.3780} = 0.972$$

$$h_{2s} = h_f + x_{2s}(h_g - h_f) = 269.85 + 0.972\,(391.98 - 269.85) = 388.59 \text{ kJ/kg}$$

### State 2: Actual compressor outlet

From the isentropic efficiency definition:

$$\eta_c = \frac{h_{2s} - h_1}{h_2 - h_1} \quad \Rightarrow \quad h_2 = h_1 + \frac{h_{2s} - h_1}{\eta_c}$$

$$h_2 = 366.52 + \frac{388.59 - 366.52}{0.75} = 366.52 + 29.43 = 395.94 \text{ kJ/kg}$$

Since $$h_2 = 395.94 > h_g(50\,°\text{C}) = 391.98$$ kJ/kg, the **actual** discharge state is slightly superheated, even though the ideal isentropic state is wet. Compressor irreversibility raises the discharge enthalpy above the saturated-vapor value.

### R-1234yf state table

| State | Description | $$P$$ (bar abs) | $$T$$ (°C) / phase | $$h$$ (kJ/kg) | $$s$$ (kJ/(kg·K)) | $$v$$ (m³/kg) | Quality |
|---|---|---|---|---|---|---|---|
| 1 | Compressor inlet | 3.731 | 5, saturated vapor | 366.52 | 1.5987 | 0.04824 | 1 |
| 2s | Isentropic compressor outlet | 13.023 | 50, wet mixture | 388.59 | 1.5987 | — | 0.972 |
| 2 | Actual compressor outlet | 13.023 | Superheated vapor | 395.94 | — | — | — |
| 3 | Condenser outlet | 13.023 | 50, saturated liquid | 269.85 | 1.2312 | — | 0 |
| 4 | Expansion-valve outlet | 3.731 | 5, two-phase mixture | 269.85 | — | — | 0.396 |

---

## 3. Part C: R-1234yf system performance

**1. Refrigeration effect**

$$q_e = h_1 - h_4 = 366.52 - 269.85 = 96.67 \text{ kJ/kg}$$

**2. Refrigerant mass flow rate**

$$\dot m_{yf} = \frac{\dot Q_e}{q_e} = \frac{6.50 \text{ kW}}{96.67 \text{ kJ/kg}} = 0.06724 \text{ kg/s}$$

**3. Compressor power**

$$\dot W_c = \dot m (h_2 - h_1) = (0.06724)(395.94 - 366.52) = 1.98 \text{ kW}$$

**4. Cooling COP**

$$\text{COP}_R = \frac{\dot Q_e}{\dot W_c} = \frac{6.50}{1.978} = 3.29$$

**5. Condenser heat-rejection rate**

$$\dot Q_c = \dot Q_e + \dot W_c = 6.50 + 1.98 = 8.48 \text{ kW}$$

**6. Compressor inlet volumetric flow rate**

$$\dot V_1 = \dot m v_1 = (0.06724)(0.04824) = 0.003244 \text{ m}^3\text{/s}$$

$$\dot V_1 = 0.003244 \times 3600 = 11.68 \text{ m}^3\text{/h}$$

---

## 4. Part D: Comparison and evaluation

### Comparison table

Percent change $$= \dfrac{\text{R-1234yf} - \text{R-134a}}{\text{R-134a}} \times 100\%$$

| Quantity | R-134a | R-1234yf | Change |
|---|---|---|---|
| Evaporator pressure (bar abs) | 3.626 | 3.731 | +2.9% |
| Condenser pressure (bar abs) | 13.189 | 13.023 | −1.3% |
| Compressor pressure ratio | 3.64 | 3.49 | −4.1% |
| Refrigeration effect (kJ/kg) | 129.20 | 96.67 | −25.2% |
| Mass flow rate (kg/s) | 0.05031 | 0.06724 | +33.6% |
| Compressor discharge enthalpy (kJ/kg) | 286.22 | 395.94 | n/a* |
| Compressor power (kW) | 1.79 | 1.98 | +10.5% |
| Cooling COP | 3.63 | 3.29 | −9.5% |
| Condenser heat rejection (kW) | 8.29 | 8.48 | +2.3% |
| Compressor inlet volume flow (m³/h) | 10.19 | 11.68 | +14.6% |

\*Absolute enthalpies are not compared between refrigerants because each table has its own reference state. Only enthalpy *differences* are meaningful. Percent changes are computed from the rounded baseline values; small differences from rounding are expected.

### Answers to Part D questions

**1. Mass flow rate.** The required mass flow rate increases by about **33.6%**, from 0.05031 to 0.06724 kg/s. R-1234yf has a refrigeration effect about 25% smaller per kilogram, so more refrigerant must circulate to absorb the same 6.50 kW.

**2. Volumetric flow rate.** The compressor inlet volumetric flow rate increases by about **14.6%**, from 10.19 to 11.68 m³/h. This is much less than the mass-flow increase because saturated R-1234yf vapor at 5 °C is denser ($$v_1 = 0.04824$$ vs. $$0.05625$$ m³/kg).

**3. Compressor displacement.** With the same rotational speed and volumetric efficiency, $$\dot V_1 = \eta_v V_d N$$, so

$$\frac{V_{d,yf}}{V_{d,134a}} = \frac{\dot V_{1,yf}}{\dot V_{1,134a}} = \frac{11.68}{10.19} = 1.15$$

The compressor needs about **15% more displacement** to maintain the same cooling capacity.

**4. Compressor power.** Compressor power increases by about **10.5%**, from 1.79 to 1.98 kW. The specific compressor work ($$h_2 - h_1$$ = 29.4 kJ/kg) is lower than for R-134a (35.6 kJ/kg), but the larger mass flow more than offsets this.

**5. Cooling COP.** The COP decreases by about **9.5%**, from 3.63 to 3.29. The same cooling requires more compressor power.

**6. Condenser heat rejection.** Heat rejection increases by about **2.3%**, from 8.29 to 8.48 kW. Since $$\dot Q_c = \dot Q_e + \dot W_c$$ and $$\dot Q_e$$ is fixed, the condenser must reject the additional compressor work.

**7. Operating pressures.** The evaporator pressure increases slightly (+0.105 bar, +2.9%) and the condenser pressure decreases slightly (−0.166 bar, −1.3%). The pressure ratio drops from 3.64 to 3.49 (−4.1%). The pressure levels are very similar for the two refrigerants, so pressure ratings of existing components are not the main concern.

**8. Why the compressor and expansion valve must change.**

Even though the cooling capacity, evaporator temperature, and condenser temperature are unchanged, the two refrigerants have different thermodynamic properties. R-1234yf absorbs about 25% less heat per kilogram in the evaporator, so the system must circulate about 34% more refrigerant mass.

- **Compressor:** The compressor must move about 15% more volume of vapor at the inlet. At the same speed and volumetric efficiency, that requires about 15% more displacement, or a higher operating speed. The compressor also has to deliver about 10% more power. A compressor sized for R-134a would undersupply flow and fall short of the 6.50 kW cooling requirement.
- **Expansion valve:** The valve must pass about 34% more mass flow across a slightly smaller pressure difference (9.29 bar vs. 9.56 bar). Its orifice size or thermostatic setting must be changed to meter the new flow while keeping the correct evaporator conditions.
- **Other effects:** The isentropic compression of R-1234yf ends inside the vapor dome, while that of R-134a ends in the superheated region. The real compressor discharge is only slightly superheated, which reduces the margin against liquid entering or forming in the compressor. The condenser must also reject about 2% more heat.

Changing the refrigerant therefore changes the required flow rates and power even when the cooling service is identical. Components designed for one refrigerant cannot simply be reused without being resized or re-tuned.

---

## 5. Equations used

$$q_e = h_1 - h_4 = h_1 - h_3, \qquad \dot m = \frac{\dot Q_e}{q_e}, \qquad s_{2s} = s_1, \; P_{2s} = P_2$$

$$\eta_c = \frac{h_{2s} - h_1}{h_2 - h_1}, \qquad \dot W_c = \dot m(h_2 - h_1), \qquad \text{COP}_R = \frac{\dot Q_e}{\dot W_c}$$

$$\dot Q_c = \dot Q_e + \dot W_c, \qquad \dot V_1 = \dot m v_1, \qquad r_p = \frac{P_2}{P_1}, \qquad h_4 = h_3$$

$$x = \frac{h - h_f}{h_g - h_f} = \frac{s - s_f}{s_g - s_f}$$


<!-- Math rendering. Delete this block if your layout already loads MathJax. -->
<script>
  window.MathJax = { tex: { inlineMath: [['\\(', '\\)']], displayMath: [['\\[', '\\]']] } };
</script>
<script async src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-chtml.js"></script>