---
layout: project
title: Torque Wrench Design
description: Design of a 3/8 in drive, 600 in-lbf deflecting-beam torque wrench using hand calculations, materials selection, CAD and finite element analysis.
technologies: MATLAB, Granta EduPack, Autodesk Fusion, Ansys Mechanical
image: /assets/images/cad-3d.png
imagealt: CAD model of a titanium torque wrench with a 3/8 inch square drive
featured: true
---

MAE 3270, Fall 2026. Worked independently.

## Overview

The goal was to design a non-ratcheting, 3/8 in drive, horizontally indicating torque wrench rated for 600 in-lbf. The handle acts as a cantilever beam: pushing on it makes it bend relative to the indicator bar, and the amount of bending shows the torque. The more it bends at the rated torque, the more sensitive and readable the wrench is, but it must not fail.

**Requirements at T = 600 in-lbf:**

| Requirement | Target |
|---|---|
| Load point deflection | ≥ 1 in |
| Safety factor, yield | ≥ 2 |
| Safety factor, crack growth from a 0.04 in crack | ≥ 2 |
| Safety factor, fatigue (fully reversed, ±600 in-lbf, 10^5 cycles) | ≥ 1.5 |

Cost, weight, machinability, corrosion resistance and recyclability were also considered.

## Methods

### Hand calculations

The handle is modeled as a cantilever beam with a rectangular cross section: width h (in the direction of bending) and thickness b. It is clamped at the drive, and the load F = T/L = 600/16 = 37.5 lbf acts L = 16 in from the drive.

- Maximum bending stress, at the root of the handle: **σ = 6T / (b h²)**
- Load point deflection: **δ = F L³ / (3EI) = 4 T L² / (E b h³)**, with I = b h³/12
- Yield safety factor: **X_o = σ_y / σ** (ductile materials, so yield strength)
- Crack growth safety factor: **X_K = K_IC / (1.12 σ √(πa))**, for an edge crack of depth a = 0.04 in
- Fatigue safety factor: **X_S = σ_f / σ**, where σ_f is the fatigue strength amplitude at 10^5 cycles and R = -1. Because the loading is fully reversed, the stress amplitude equals σ.

**Assumptions:** linear elastic, isotropic material; small deflections; beam theory (plane sections remain plane); a perfectly rigid clamp at the drive; a uniform handle cross section. The drive and the stress concentration where it meets the handle are not modeled.

**Material data:** all properties come from Granta EduPack (Level 3). Granta gives ranges, so I used the **low end** for yield strength, fracture toughness and fatigue strength (the conservative choice for safety) and the **middle** for modulus, density and price.

### Design script

I wrote a MATLAB script, [torque_wrench_design.m](/assets/mae3270_FinalProject.m), that:

1. computes stress, deflection, all three safety factors, weight and cost for any material and size;
2. checks every requirement;
3. searches h from 0.375 to 0.75 in and b from 0.3 to 0.75 in (0.025 in steps) for each material, keeping only sizes that beat **every** requirement by at least 10%, to allow for uncertainty in the data and the model;
4. scores passing designs out of 100: deflection 40, cost 20, weight 15, recyclability 10, corrosion resistance 10, machinability 5. Deflection gets the most weight because maximizing it is the design goal. Any design that fails a requirement scores 0.

The script reproduces every number in the assignment's baseline example, which verified it.

![MATLAB ranking output](/assets/images/matlab-ranking.png){: width="90%"}

### FEM

I used Ansys Mechanical 2026 R1 (static structural, 3D linear elasticity). Unlike beam theory, it models the full 3D geometry, including the drive, and makes no assumption that plane sections remain plane.

- **Clamp:** zero displacement on the side faces of the upper 0.4 in of the drive, representing the socket
- **Load:** 37.5 lbf on the handle's end face, 16 in from the drive, in the bending direction; zero traction everywhere else
- **Mesh:** baseline 0.25 in global, refined to 0.06 in on the drive; improved design 0.1 in global, refined to 0.03 in on the drive.
- **Verification:** the reaction force at the clamp was 37.5 lbf, equal and opposite to the applied load, which confirms the loads and boundary conditions are consistent.

## 5.1 Baseline design

M42 steel, h = 0.45 in, b = 0.5 in, L = 16 in (E = 32 Msi, ν = 0.29, σ_y = 370 ksi, K_IC = 15 ksi√in, σ_f = 150 ksi).

### 5.1.1 Results

**1. Hand calculation:**

- σ = 6(600) / [(0.5)(0.45)²] = 3600 / 0.10125 = **35.6 ksi**
- δ = 4(600)(16)² / [(32×10^6)(0.5)(0.45)³] = 614,400 / 1,458,000 = **0.421 in**
- X_o = 370 / 35.6 = 10.4 (pass); X_K = 15 / [1.12(35.6)√(π·0.04)] = **1.06 (fails)**; X_S = 150 / 35.6 = 4.22 (pass)

The baseline fails two requirements: its deflection (0.421 in) is under 1 in, and its crack growth safety factor (1.06) is under 2.

**2. FEM:**

![Baseline mesh and boundary conditions](/assets/images/baseline-setup.png)
![Baseline normal stress, Z axis](/assets/images/baseline-stress.png)
![Baseline deformation](/assets/images/baseline-deformation.png)

| | Hand calculation | FEM | Difference |
|---|---|---|---|
| Maximum normal stress (anywhere) | 35.6 ksi | 104.5 ksi, at the corner where the drive meets the handle | 2.9× |
| Load point deflection | 0.421 in | 0.467 in | +11% |

Mesh: 7,139 nodes; 3,049 elements.

### 5.1.2 Questions

**1. How do the FEM and hand calculated maximum normal stresses compare? If they differ significantly, why?**

The FEM maximum (104.5 ksi) is about 2.9 times the hand calculation, and it occurs at the corner where the drive meets the handle. Beam theory only describes bending of a uniform handle. It does not model the drive at all. In the real geometry, the whole 600 in-lbf torque passes through a small 3/8 in square, and the abrupt change in geometry at the sharp, unfilleted corner concentrates stress. At a perfectly sharp corner, linear elasticity predicts a stress singularity, so this peak keeps rising as the mesh is refined and is not a converged value. Away from the drive, the FEM agrees with beam theory. The hand calculation is a good estimate of the stress in the handle, but it underestimates the peak stress near the drive, which is where a real failure would most likely start.

**2. How do the FEM and hand calculated displacements compare? If they differ, why?**

The FEM deflection is 11% higher than the hand calculation (0.467 in versus 0.421 in). Beam theory assumes the handle is perfectly clamped at the drive, with no rotation. In the FEM, only the top 0.4 in of the drive is fixed, so the lower part of the drive and the handle around it twist and bend slightly. A small rotation near the drive becomes extra displacement when multiplied over the 16 in handle. Shear deformation, which beam theory ignores, adds a little more as well. The deflections agree much better than the peak stresses because deflection depends on the stiffness of the whole handle, not on one local corner.

## 5.2 Improved design

### How I chose the design

The two formulas show the trade-off:

- δ ∝ 1 / (E h³): a lower modulus or a narrower handle gives more deflection.
- σ ∝ 1 / (b h²): a narrower handle raises the stress, which lowers every safety factor.

Making M42 steel thinner does not work. At h = 0.35 in, it deflects 0.90 in, but its crack growth safety factor falls to 0.64, because M42's fracture toughness is so low. So the material had to change. The ideal material has a **low Young's modulus** (to bend) and **high yield strength, fracture toughness and fatigue strength** (to survive the higher stress). I compared five candidates from Granta, letting the script find the best size for each:

| Material | Passes (10% margin)? | h × b (in) | Deflection (in) | Tightest requirement | Score |
|---|---|---|---|---|---|
| **Ti-3Al-8V-6Cr-4Mo-4Zr (Beta C)** | yes | 0.375 × 0.425 | **1.89** | crack (2.28) | **74.3** |
| Ti-6Al-4V, aged | yes | 0.375 × 0.450 | 1.55 | fatigue (1.71) | 62.7 |
| Ti-10V-2Fe-3Al | yes | 0.375 × 0.475 | 1.50 | crack (2.29) | 54.5 |
| PH 13-8 Mo stainless, H1000 | no | | | | |
| AISI 4340, tempered at 425°C | no | | | | |

The steels are cheap, but they are about twice as stiff as titanium (E ≈ 29 Msi). To bend 1 in, a steel handle must be very thin, which pushes its stress too close to the crack growth and fatigue limits. The titanium alloys have about half the modulus and comparable strength and toughness, so they bend roughly twice as much at the same stress.

I chose **Beta C titanium**. It has the lowest modulus of the candidates (14.5 Msi) and the highest yield strength of the titanium alloys (160 ksi), so it gives the most deflection while passing every requirement. It is also recyclable and corrosion resistant. Its trade-offs are a higher price per pound and slow machining, but the handle is light, so the material costs under $7.

**Geometry choices:**

- **h = 0.375 in** is the smallest width the search allowed, because the handle should be at least as wide as the 3/8 in drive. A narrow h gives the most deflection, since δ ∝ 1/h³.
- **b = 0.425 in** is the thinnest handle that keeps every safety factor at least 10% above its requirement. The limit is crack growth: X_K = 2.28.
- **L = 16 in** was kept from the assignment. The real wrench would extend past the load point for a grip.
- **A 1.0 × 0.75 in head** around the drive, so the drive does not sit flush with the handle's edges, and **fillets** where the drive meets the head and where the head meets the handle, to reduce the stress concentration found in the baseline.

**Hand calculation results:**

- σ = 6(600) / [(0.425)(0.375)²] = **60.2 ksi**
- δ = 4(600)(16)² / [(14.5×10^6)(0.425)(0.375)³] = **1.89 in** ≥ 1 in, pass
- X_o = 160 / 60.2 = **2.66** ≥ 2, pass
- X_K = 54.6 / [1.12(60.2)√(π·0.04)] = **2.28** ≥ 2, pass
- X_S = 107 / 60.2 = **1.78** ≥ 1.5, pass

The design meets every requirement. It deflects about 4.5 times as much as the baseline, which makes it much more sensitive: [FILL: FEM deflection ÷ 600 × 100] in of deflection per 100 in-lbf.

### 5.2.1 Results

**1. CAD model**

![CAD drawing with dimensions](/assets/images/MAE3270_Wrench_Drawing.png){: width="70%"}
![CAD model, 3D view](/assets/images/mae3270_wrench1.png){: width="70%"}

| Feature | Dimension |
|---|---|
| Handle width, h (bending direction) | 0.375 in |
| Handle thickness, b | 0.425 in |
| Drive center to load point, L | 16 in |
| Head | 1.0 in long × 0.75 in wide × 0.425 in thick |
| Drive | 0.375 × 0.375 in square, 0.5 in tall |
| Fillets | 0.03 in (drive to head), 0.15 in (head to handle) |
| Overall length | 16.5 in |
| Overall height (bar + drive) | 0.925 in |
| Volume | 2.864 in³ |

**2. Material and its properties**

Ti-3Al-8V-6Cr-4Mo-4Zr (Beta C) is a beta titanium alloy used for springs, fasteners and aerospace parts, where high strength and a low modulus are wanted.

[Granta EduPack datasheet for Beta C titanium (partial)](/assets/images/granta_betaC.png){: width="60%"}

| Property | Value |
|---|---|
| Young's modulus, E | 14.5 Msi |
| Poisson's ratio, ν | 0.35 |
| Yield strength, σ_y | 160 ksi |
| Fracture toughness, K_IC | 54.6 ksi√in |
| Fatigue strength, 10^5 cycles, R = -1 | 107 ksi |
| Density | 0.173 lb/in³ |
| Price | $13.55/lb |

**3. Loads and boundary conditions**

![Loads and boundary conditions](/assets/images/design-bcs.png)

- **A (fixed):** zero displacement on the side faces of the upper 0.4 in of the drive, which is the part held by a socket
- **B (force):** 37.5 lbf on the end face, 16 in from the drive, perpendicular to the handle in the bending direction, giving T = 600 in-lbf
- Mesh: 0.1 in global, refined to 0.03 in on the drive (finer than the baseline because the handle is thinner), [FILL] nodes

**4. Contour plot of maximum normal stress**

![Normal stress contour](/assets/images/design-stress.png)

**5. FEM results**

| | Hand calculation | FEM | Difference |
|---|---|---|---|
| Load point deflection | 1.89 in | [FILL] in | [FILL]% |
| Maximum normal stress (anywhere) | 60.2 ksi (handle) | [FILL] ksi, at [FILL: location] | |
| Maximum von Mises stress | | [FILL] ksi | |
| Reaction force at the clamp | 37.5 lbf | [FILL] lbf | |

The FEM confirms the design meets the deflection requirement, with [FILL] in versus the required 1 in. As in the baseline, the FEM deflection is [FILL]% higher than beam theory, because the drive is not a perfectly rigid clamp.

Along the handle, the FEM stress agrees with the hand calculation, so the handle's safety factors hold. The peak stress is at the drive, where beam theory does not apply. [FILL, pick one:
- If max von Mises < 80 ksi: "Even there, the von Mises stress gives a yield safety factor of 160/___ = ___, which meets the requirement of 2."
- If max von Mises ≥ 80 ksi: "There, the von Mises stress gives a local yield safety factor of 160/___ = ___. This peak is very localized at a small corner and depends on the mesh, and the drive size is fixed by the 3/8 in standard. In a production design, I would enlarge the drive fillet and use a harder alloy or a separate hardened insert for the drive, then check it again with a refined mesh."]


**6. Weight, cost and sustainability**

- **Weight:** 2.864 in³ (from Fusion) × 0.173 lb/in³ = **0.50 lb**. The handle alone is 0.44 lb by hand; the head and drive add the rest.
- **Material cost:** 0.50 lb × $13.55/lb = **$6.71**
- **Recyclability:** recyclable (Granta)
- **Machinability:** poor, at a machining speed of 22 sfm. Titanium is slow to cut and wears tools, which would raise manufacturing cost.
- **Corrosion resistance:** excellent in fresh and salt water (Granta), so the wrench needs no coating

Compared with the baseline (1.04 lb, $6.26, acceptable corrosion resistance), the new design is about 52% lighter, costs about 7% more in material, and resists corrosion better.

## 5.2.2 Reflection

**1. What other environmental, economic, safety or aesthetic factors would you consider in a design you were going to manufacture and sell?**

The biggest economic factor I left out is manufacturing cost. The Beta C material only costs about $6.71 per wrench, but titanium machines very slowly (22 sfm in Granta), so machining time and tool wear would likely cost far more than the material itself. For safety, I would add an overload stop so a user can't bend the handle past yield, since a permanently bent handle would give wrong torque readings without the user noticing. Granta also rates Beta C's galling resistance as "limited use," so the drive could wear against steel sockets. Environmentally, producing Beta C releases roughly 48–53 lb of CO2 per lb of metal, and the alloy contains critical elements like vanadium, chromium and molybdenum, so I would want to use recycled titanium where possible. Finally, the grip, the handle length beyond the load point, and how easy the scale is to read would matter a lot to whether people actually want to buy it.

**2. What additional information, knowledge and skills would you need to fully design, cost and manufacture such a torque wrench?**

I would need to understand manufacturing processes for titanium, such as whether to forge the wrench or machine it from bar stock, and how to age harden it to reach the strength I assumed for my calculations. My analysis covered only the handle, so I would still need to design the indicator bar and scale and figure out how to calibrate them. I would need to learn the relevant standards for torque tools, and how to test real prototypes for accuracy and fatigue instead of relying only on Granta's estimated values. I would also need real quotes from suppliers and machine shops to turn my material cost into a true product cost.

**3. Beyond Google searching and AI queries, and if your job depended on it, how would you acquire the knowledge and skills, and where would you find the information?**

I would start by talking to people who have done it: experienced design engineers and machinists who know how titanium actually behaves when it is cut, for example the staff at Cornell's Emerson Manufacturing Teaching Lab. I would read industry standards and reference books such as Machinery's Handbook and the ASM Handbooks, which have more reliable process data than general searches. Material suppliers and machine shops can provide datasheets and quotes, which would replace my estimated costs with real ones. I would also buy a few commercial torque wrenches, take them apart and test them to see how professional designs solve these problems. Building and testing a prototype would also teach me things no analysis can, like whether my predicted deflection actually matches reality.

**4. Why is lifelong learning essential for engineers, and how do you plan to keep learning throughout your career?**

This project showed me how much of engineering lies outside the textbook. The beam equations took a few lines, but the design also required learning three tools I had not used much before: Granta for material selection, Fusion for CAD, and Ansys for FEM. Each one taught me something the hand calculations could not, such as the stress concentration at the drive that beam theory misses. Materials, software and standards keep changing, which means that an engineer who stops learning inevitably falls behind.