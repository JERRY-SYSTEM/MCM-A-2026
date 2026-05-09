#import "./mcm-scaffold/0.2.0/lib.typ": *
#import "@preview/mitex:0.2.6": *

#show: mcm.with(
  title: "A Comprehensive Mathematical Framework for Emergency Search and Rescue of Deep-Sea Submersibles",
  problem-chosen: "B",
  team-control-number: "260xxxx",
  year: "2026",
  summary: [
    The increasing use of deep-sea manned submersibles in scientific exploration and underwater tourism highlights the need for reliable emergency search and rescue procedures. To address the challenge of locating a missing submersible in the Ionian Sea, this study develops a systematic mathematical framework integrating position prediction, resource allocation, search planning, and model generalization, providing a scientifically grounded safety protocol for the Maritime Cruises Mini-Submarines (MCMS) company.
    
    For position prediction, we construct a *3D Lagrangian Particle Tracking Model*. Vertically, a *Quasi-Steady Terminal Velocity Formula* derived from gravity, buoyancy with density stratification, and nonlinear drag enables simulation of ascent, descent, and neutral-buoyancy states. A *Seawater Density Model* and a *Volume Correction Model* further describe density and submersible volume variations with depth. Horizontally, deterministic currents and stochastic turbulence are combined using a *Fourth-Order Runge-Kutta method*. Large-scale *Monte Carlo simulations* generate time-evolving probability maps that support subsequent search planning.
    
    We then conduct an *Uncertainty Analysis* on current speed, current direction, and initial position. Current-direction errors are found to dominate prediction uncertainty. To reduce cumulative error, the submersible should periodically transmit position, velocity, and local current measurements for real-time model updates.
    
    To optimize search-and-rescue preparedness, we develop a *Multi-Objective Optimization Model* balancing cost, availability, and readiness time. The resulting solutions recommend cost-effective equipment configurations for the mothership and rescue vessels, achieving an efficient trade-off between capability and economic feasibility.
    
    For search planning, we design a *Bayesian Search Model* that selects optimal initial deployment points, generates efficient coverage paths, and updates probabilities dynamically through *Bayesian Updating* and a *Greedy Algorithm*. This enables adaptive replanning when the target is not detected and improves success rates within limited search time.
    
    Finally, we validate the robustness and transferability of the framework. By adjusting terrain and current parameters, the model is successfully applied to the Caribbean Sea. For scenarios involving multiple simultaneous submersible losses, we propose a priority-based cooperative resource allocation strategy.
    
    Overall, this study provides a complete emergency search-and-rescue solution spanning theoretical prediction to operational deployment. The framework is rigorous, practical, and economically viable, offering substantial value for MCMS in meeting safety requirements and strengthening emergency response capability.
  ],
  keywords: [3D Particle Tracking Model; Runge-Kutta Method; Monte Carlo Simulation; Multi-Objective Optimization Model; Bayesian Updating; Greedy Algorithm],
  magic-leading: 0.55em,
)

= Introduction

== Background

Maritime Cruises Mini-Submarines (MCMS) is a specialized company that manufactures manned deep-sea submersibles. These submersibles are deployed from a mother ship and operate independently without a tether. MCMS plans to launch a tourism project: taking tourists into the Ionian Sea to explore shipwrecks. However, the project must pass safety approvals from regulatory agencies. A core requirement is the formulation of emergency safety procedures to address potential communication failures or mechanical malfunctions (such as loss of power).

Unlike search and rescue (SAR) on land or at the sea surface, a lost submersible may be located on the seabed or at a neutral buoyancy point underwater (where gravity and buoyancy are balanced, resulting in neither rising nor sinking). Its position is influenced by complex factors such as ocean currents, seawater density variations, and seafloor topography, making traditional SAR methods difficult to apply directly. Therefore, it is essential to develop a series of models to predict the submersible's position over time, use these models to reduce search uncertainty, and recommend initial deployment points and search patterns to minimize the time required to locate the missing submersible.

#img-single(img: image("figures/11.jpg", width: 40%), caption: [Schematic diagram of the submersible])

== Problem Restatement

We are developing a series of universal submersible positioning and SAR models aimed at minimizing search time and maximizing SAR efficiency. Recognizing that the submersible's position is affected by factors such as currents, density differences, and seafloor topography, we will address the following problems regarding the impact of uncertainties like ocean currents, how to locate the submersible with maximum probability, and which optimal search patterns to adopt:

+ Predictive Positioning: Establish a model to predict the submersible's position over time and analyze uncertainties in the prediction (e.g., initial position errors, current disturbances). Propose information that the submersible can transmit periodically (e.g., position, velocity, and local current data) to reduce uncertainty, and specify the equipment required for these tasks.

+ Equipment Preparation: Recommend additional SAR equipment that the mother ship should carry, balancing equipment availability, maintenance costs, readiness time, and operational costs. Finally, consider auxiliary equipment that rescue vessels should be equipped with when necessary.

+ Deployment and Search: Combine the results of the positioning model to design initial deployment points and search path patterns for search equipment to minimize the time to find the lost submersible. Establish a probabilistic model to describe the change in the probability of finding the submersible as time and search progress.

+ Adjustment and Generalization: Extend the model to other maritime regions (e.g., the Caribbean Sea) and adjust parameters to suit different marine environments. Finally, adapt the model to handle scenarios where multiple submersibles are operating simultaneously in the same area.

== Our Work

#img-single(img: image("figures/12.png", width: 100%), caption: [Our Work])

To ensure the safety of deep-sea exploration, we designed the following four steps:

+ *Trajectory Prediction Model*: Based on the currents, seawater density, and seabed topography of the Ionian Sea, a trajectory prediction model is established based on dynamic analysis.

+ *Multi-Objective Optimization Evaluation of Rescue Equipment*: Through multi-objective optimization methods, rescue search equipment is evaluated, and it is determined whether it should be installed on the mother ship and rescue vessels.

+ *Probability Model Construction*: Based on the positions predicted by the trajectory prediction model, the search area is discretized, and a probability model is constructed by combining search results and time.

+ *Model Extrapolation Test Adaptability*: The model is extrapolated to test its adaptability and transferability in different seas and multiple submarines missing scenarios.

= Assumptions and Notations

== Basic Assumptions and Justifications

- Assumption 1: The submersible is treated as a point mass. The Ionian Sea covers an area of approximately 570,000 square kilometers, with most areas exceeding a depth of 3,000 meters. In such a vast region, the volume of the submersible is negligible.

- Assumption 2: The submersible is in a state of equilibrium in the vertical direction at every moment, moving at a velocity determined solely by density, without considering acceleration caused by net force. Physical calculations indicate that for a heavy object with high drag like a submersible, the time to accelerate from rest to terminal velocity is typically only a few seconds to a dozen seconds. Therefore, we assume equilibrium at each moment. Since the equilibrium velocity only depends on the seawater density at the current location, this assumption is derived.

- Assumption 3: Vertical ocean currents are not considered. Seawater is stratified, and density varies with depth. This stratified structure significantly suppresses random turbulence in the vertical direction. Furthermore, in the vertical direction, gravity, buoyancy, and water resistance are very large and are far more decisive for the submersible's position than minute random turbulence, having a negligible impact on the model.

== Notations

#threee-line-table(
  columns: (10%, 70%, 15%),
  headers: (
    [Symbol],
    [Definition],
    [Value/Unit],
  ),
  bodies: (
    [$z$], [Vertical distance from the sea surface], [$m$],
    [$rho\(z\)$], [Seawater density at depth z], [$k g\/m^3$],
    [$rho_(s u r f a c e)$], [Seawater density at the sea surface], [$1025.0k g\/m^3$],
    [$rho_(b  o t t o m)$], [Maximum density at the deep ocean floor], [$1033.0k g\/m^3$],
    [$h$], [Characteristic depth determining the pycnocline gradient], [$m$],
    [$rho_(s u b)$], [Average density of the submersible], [$k g\/m^3$],
    [$m$], [Total mass of the submersible], [$k g$],
    [$V_(s u b)$], [Total displaced volume of the submersible], [$m^3$],
    [$K$], [Bulk Modulus], [$P a$],
    [$A$], [The wetted surface area of the submersible affects its resistance], [$m^2$],
    [$D$], [Diffusion coefficient], [/],
    [$p$], [hydrostatic pressure], [$P a$]
  ),
  caption: "Introduction of Notations",
)

= 3D Lagrangian Particle Tracking Model

First, we need to establish a real-time positioning tracking model for the submersible, which is a 3D Lagrangian particle tracking model. We regard the submersible as a point particle, and the positioning of the submersible is the process of finding the three-dimensional coordinates of the submersible. To further calculate the depth position of the submersible at a certain time and the probability distribution of the horizontal position of the submersible affected by ocean currents and random turbulence diffusion, we divide the motion of the submersible into horizontal and vertical two directions, respectively, and establish the vertical positioning model of the submersible in the vertical direction and the plane Lagrangian particle tracking model of the submersible in the horizontal direction.

== Vertical Positioning Model

In the process of solving the vertical coordinate of the submersible, we first need to obtain the force model of the submersible in the vertical direction, and then use the depth of the submersible to calculate the speed of the submersible, finally through the connection of the initial depth of the submersible and the speed of the submersible at different depths to predict the vertical position of the submersible.

=== Vertical Direction Speed Solution Model

The submersible is affected by gravity, buoyancy, and seawater resistance. We define $F_(d r a g , z)$ as the resistance of the submersible at depth $z$, $F_b$ as the buoyancy, $A$ as the cross-sectional area of the submersible in the direction of motion, and $C_d$ as the drag coefficient. We use force analysis and the relationship between different resistances@resist to obtain the second-order differential equation of the submersible:

$ F_(b )= rho_(s e a )V_(s u b )g $

#mitex(`F_{drag,z}=-\frac{1}{2}C_dA\rho _{sea}\left| v_z \right|v_z`)

#mitex(`m\frac{d^2z}{dt^2}=mg-\rho _{sea}V_{sub}g-\frac{1}{2}C_dA\rho _{sea}\left| v_z \right|v_z`)

#img-single(img: image("figures/31.png", width: 44%), caption: [Submersible Force Diagram])

Although the seawater density $rho_(s e a)\(z\)$ changes dynamically with depth, due to the spatial continuity of the stratification effect of the ocean environment and the fact that the characteristic relaxation time (relaxationTime) of fluid resistance is much smaller than the time step $delta t$ of the model, we adopt the quasi-steady approximation (Quasi-steadyapproximation) to assume that the submersible can immediately reach the terminal velocity $v$ at each moment under the current environment. This treatment simplifies the calculation while preserving the ability to capture the "neutral buoyancy height"@Fossen2011. Since the submersible is always in a balanced state, we can derive the speed of the submersible at this point through the balance of forces in the balanced state, as shown in the derivation process below:

#mitex(`m\frac{d^2z}{dt^2}=mg-\rho _{sea}V_{sub}g-\frac{1}{2}C_dA\rho _{sea}\left| v_z \right|v_z=0`)

#mitex(`v_z=sgn \left( \rho _{sea}V_{sub}-m \right) \sqrt{\frac{2\left| mg-\rho _{sea}V_{sub}g \right|}{C_dA\rho _{sea}}}`,)

Since the net force is zero, the join force is zero, and we can substitute the buoyant force and resistance formula into the equation to obtain the speed calculation model of the submersible at this point. The $s g n$ function takes values of 1, 0, and -1, corresponding to the $v_z$ direction being downward, a speed of 0, and an upward direction, respectively. This is determined by the comparison of the density of the submersible with that of the seawater at this point. From the formula, we can see that the vertical speed of the submersible at a certain point is determined by the density of seawater at that point.

=== Vertical Speed Solution Model 

We can use the vertical speed solution model to obtain the vertical speed of the submersible at a certain point, which is related to the density of seawater at that point. Therefore, we can establish a *sea water density solution model* to describe the density of seawater at different depths, and further calculate the vertical speed of the submersible.

#img-single(img: image("figures/32.svg", width:74%), caption: [Sea water density and depth relationship diagram])

After we have obtained a series of data about the relationship between sea water density and depth, we can fit the real data to get the relationship between sea water density and vertical depth shown in the figure above. By observing the figure, we can speculate that the relationship between sea water density and vertical depth is similar to the exponential decay trend. We introduce a constant $h$ (Characteristic depth determining the pycnocline gradient) to describe the rate of change of density with depth. By this, we establish a sea water density formula with three parameters $a$,$b$,$h$:

#mitex(`\rho \left( z \right) =a-be^{-\frac{z}{h}}`)

Let $z = 0$, then $rho\(0\)=a-b=rho_(s u r f a c e)$; let $z$ approach positive infinity, then $rho\(+ #sym.infinity \)=a=rho_(b o t t o m)$.

By querying the density of seawater at the surface and bottom, we can solve the values of parameters $a$ and $b$.

By using the above undetermined coefficient method, we can finally obtain the *sea water density solution model*:

#mitex(`\rho \left( z \right) =\rho _{bottom}-\left( \rho _{bottom}-\rho _{surface} \right) e^{-\frac{z}{h}}`)

After we have obtained the specific model expression, our parameter $h$ has not been determined. Since $rho\(z\)$ and $z$ are a nonlinear relationship, we take the method of getting specific data and combining nonlinear least squares to solve for $h$. First, we need to find a set of observed data ($z_i$,$rho_i$), and use the least squares method to fit the parameter $h$. The final problem is then transformed into:

#mitex(`\underset{h}{\min}\sum_i{\left[ \rho _i-\rho _{bottom}+\left( \rho _{bottom}-\rho _{surface} \right) e^{-\frac{z}{h}} \right]}^2`,)

By using code to solve this minimization problem, we find that the value of $h$ is $600m$. At this point, our sea water density solution model is established.

After we have drawn the curve of the density solution formula we have established, we can see that it is very similar to the real data curve. This verifies the correctness of our model.

#img-single(img: image("figures/33.svg", width: 74%), caption: [Sea water actual density and fitted curve comparison diagram])

=== Volume Correction Model

Since the pressure of the submersible changes with depth, the volume will also be compressed. And the volume of the submersible $V_(s u b)$ further affects the vertical speed solution model, so we need to obtain a volume correction model for the submersible. We let $K$ be the bulk modulus (Bulk Modulus)@murnaghan1937finite, reflecting the material's ability to resist volume compression, $V_0$ be the initial volume under no external pressure, $V\(P\)$ be the volume under external static water pressure $p$, $p$ be the external static water pressure, according to the definition of bulk modulus in solid mechanics, we can obtain the linear volume compression relationship:

#mitex(`K=-V_{sub}\frac{dp}{dV_{sub}}`)

By solving this differential equation and combining the initial value of $V_0$, we can obtain:

#mitex(`V_{sub}=V_0\cdot e^{-\frac{p}{K}}`)

Since the typical bulk modulus of high-strength steel or titanium alloy is of the order of $10^10$, we can estimate the exponential term in this formula by Taylor expansion to simplify the calculation, i.e. $e ^(- p \/K )approx  1 - p \/K $, and $p = rho  _(s e a )g z $, we can finally obtain the *volume correction model* for the submersible:

#mitex(`V_{sub}=V_0\left( 1-\frac{\rho _{sea}gz}{K} \right)`)

=== Vertical Position Tracking Model

After we have obtained the vertical speed solution model and sea water density solution model, we can further calculate the vertical coordinate of the submersible by using the vertical speed at a certain point. 
#mitex(`z\left( t+\varDelta t \right) =z\left( t \right) +v_z\cdot \varDelta t+\zeta _z\sqrt{2D}\cdot \varDelta t`)

Finally, we can obtain the relationship between depth $z$ and time $t$. Here, $zeta_z tilde.op N\(0\,1\)$, $D$ is the diffusion coefficient. By adding random perturbations to the vertical position based on time, we can track the vertical position of the submersible.

#img-single(img: image("figures/34.png", width: 63%), caption: [Vertical Position Tracking Model Mind Map])

=== Terrain Data Processing

In the vertical direction, if the density of the submersible is large enough and the time is long enough, the submersible will touch the bottom. To consider this situation, we obtained the terrain data of the Aegean Sea@Mayer_the_2018 and generated the terrain map shown in the figure below:

#img-single(img: image("figures/35.svg", width:100%), caption: [Aegean Sea Bottom Terrain Map])

== Horizontal Position Tracking Model

In the horizontal direction, we define the positive direction of the x-axis as the eastward direction and the positive direction of the y-axis as the northward direction. By using the flow data and its impact on the submersible, combined with the Runge-Kutta method@Sokolov_on_2023, we further obtained the probability distribution diagram in the horizontal direction@North2009.

=== Horizontal Flow Speed Solution

We know that the main factors affecting the horizontal position of the submersible are the size and direction of the current. At different depths, the size of the current is different. We found that the flow speed size decreases exponentially with the increase of speed@Munk1966. 

#mitex(`v\left( z \right) =v_0e^{-\frac{z}{z_0}}`)

where $v_0$ is the surface flow speed, and due to the influence of the Atlantic-Aegean Current (AIS), the speed is approximately $0.3m\/s$. $z_0$ is the characteristic decay depth, and since the mixed layer depth of the eastern Mediterranean changes seasonally, we take $100m$ as the characteristic decay depth as the standard in international marine ocean dynamics modeling.

However, this formula shows a systematic bias when the depth exceeds about $1000m$, and cannot accurately capture the existence of deep background flow. To address this issue, we introduce a constant term $v_(d e e p )$ to represent the deep background flow, $H_(c r i t i c a l )$ as the critical depth, then the corrected model is:

#mitex(`v\left( z \right) =v_{deep}+\alpha \cdot e^{-\frac{z}{z_0}}\ \ \ \ \ \ \ \ \left( z>H_{critical} \right) \`)

We need to make the flow speed solution model a continuous function, i.e. $#mitex(`v\left( H_{critical}^{+} \right) =v\left( H_{critical} \right)`)$ . Therefore, we can obtain:

#mitex(`\alpha =v_0-v_{deep}\cdot e^{\frac{H_{critical}}{z_0}}`)

#mitex(`v\left( z \right) =v_{deeep}+\left( v_0-v_{deep}\cdot e^{\frac{H_{critical}}{z_0}} \right) e^{-\frac{z}{z_0}}`)

We set the critical depth of the model to 1000 meters below sea level. This boundary has dual scientific basis:

+ Mathematical basis: At $z=450m$, the energy of the surface wind-driven flow has attenuated by more than 95%, and the model has entered a steady-state convergence period.

+ Physical basis: According to the standard definition of oceanography, 1000 meters below sea level belongs to the deep circulation zone (DeepCirculation) that is not affected by surface weather. Therefore, when the submersible is located at $0<z<1000m$, its position prediction is mainly affected by the nonlinearly attenuated surface flow; when $z gt.eq.slant 1000m$, the model automatically switches to the constant deep background flow $v_(d e e p )$ driven by thermal and salinity circulation.

=== Horizontal Position Tracking Model

We define $u$ as the flow speed component in the x-direction, $v$ as the flow speed component in the y-direction; $zeta _x$ as the random perturbation in the x-direction, $zeta _y$ as the random perturbation in the y-direction, $zeta _x$ and $zeta _y$ are independent random numbers. Therefore, we can predict the horizontal position of the submersible by adding random perturbations based on random walk in the x and y directions, respectively, based on the size of $u$ and $v$. The expression is as follows:

#mitex(`x\left( t+\varDelta t \right) =x\left( t \right) +u\left( x,y,z,t \right) \varDelta t+\zeta _x\sqrt{2D}\cdot \varDelta t`)

#mitex(`y\left( t+\varDelta t \right) =y\left( t \right) +v\left( x,y,z,t \right) \varDelta t+\zeta _y\sqrt{2D}\cdot \varDelta t`)

=== 3D Particle Tracking Model

The horizontal position tracking model combined with the vertical position tracking model is called the 3D Lagrangian particle tracking model. Using this model, we can obtain the motion trajectory of the submersible with time. In this process, we mainly used the *fourth-order Runge-Kutta method* to solve the ordinary differential equation of the submersible's motion equation with high precision and solve the coordinates after a certain period of time; we also used *Monte Carlo simulation* to simulate the motion of multiple particles and added random perturbations based on random walk to each particle, finally obtaining a particle motion trajectory simulation diagram.

#img-single(img: image("figures/36.svg", width: 100%), caption: [Particle Tracking Model])

The blue scatter points in the figure are the particle motion trajectory with the highest probability, and the color gradually becomes lighter from inside to outside, representing the decreasing probability of particle distribution.

= Uncertainty Analysis

To evaluate the robustness of the *3D Lagrangian particle tracking model* under environmental uncertainty and initial condition perturbations, we conducted a systematic uncertainty analysis targeting flow field parameters (including flow strength and direction) and initial position errors. We built multiple perturbation scenarios and numerically simulated particle groups, analyzing the impact of different perturbations on trajectory distribution and target area coverage probability, thus quantifying the model's response to key input parameters.

== Flow Velocity Disturbance

We simulated the perturbation of flow speed by adopting $0.3m\/s$ and $1m\/s$ as the flow speed, representing ocean flow speed measurement errors or local changes. Through Python program simulation, we obtained the trajectory distribution comparison shown in the figure below:

#img-single(img: image("figures/41.svg", width: 94%), caption: [Speed Comparison Diagram])

By analyzing the trajectory diagram, we can conclude that the perturbation of flow speed mainly affects the displacement distance. When the flow speed increases, the overall displacement distance of the particles increases, and the particle distribution area shows a stretching trend; conversely, when the flow speed decreases, the particle distribution area contracts.


== Flow Disturbance

To simulate the perturbation of flow direction, we applied a $3^degree$ rotation bias to the background flow direction, resulting in the trajectory distribution comparison shown in the figure below:

#img-single(img: image("figures/42.svg", width: 96%), caption: [Direction Comparison Diagram])

By observing the figure, we can conclude that even a small angle bias in the flow direction can cause a significant shift in the overall trajectory cluster, and the particle distribution area shows linear displacement with changes in direction.

== Initial Position Perturbation

We applied a vertical offset of $50m$ around the benchmark initial point to reflect the deployment error of the submersible, resulting in the trajectory distribution and probability comparison shown in the figure below:

#img-single(img: image("figures/43.svg", width: 97%), caption: [Depth Comparison Diagram])

By comparing the figure, we can see that the shape of the particle cloud remains consistent, with only localized diffusion.

== Comprehensive Analysis

By analyzing the above three perturbation factors, we can analyze the importance of these three perturbation factors in the tracking model.

+ Flow direction is the most critical factor affecting model prediction accuracy, and it needs to be closely monitored and calibrated.

+ Flow speed size changes affect the displacement distance but do not change the overall trend.

+ Initial position error has a limited impact on the overall distribution, but the model has strong tolerance to it.

Therefore, to improve prediction accuracy, the submersible should regularly send position, speed, and local flow speed information to the mother ship, so that the model parameters can be updated in real time, reducing the cumulative error caused by environmental uncertainty, thereby increasing the accuracy of positioning.

= Comprehensive Equipment Allocation Optimization Model

Facing the arduous task of maritime rescue, quick and effective rescue actions are crucial for improving survival rates. The reasonable allocation of rescue equipment carried by the mother ship and rescue ship is of great significance. This requires a multi-objective optimization model that comprehensively considers cost, equipment availability, and preparation status to assist in decision-making.

== Preliminary Research

We conducted a detailed study of several key equipment, including echo sounder, side scan sonar, beacon locator, magnetometer, and optical imaging system. These equipment play an indispensable role in maritime rescue tasks.

#img-single(img: image("figures/51.png", width: 100%), caption: [Equipment Instruments])

=== Parameter Setting

To further quantize the optimization of comprehensive equipment allocation, we defined several parameters that can measure the applicability of equipment. We let $C$ be the purchase cost, reflecting the initial investment required to purchase various search equipment; $M$ is the annual maintenance cost, representing the annual expenses required to ensure that the equipment remains in the best working condition within the specified service life; $U$ is the utilization rate, reflecting the actual work volume of the equipment; $R$ is the preparation status, reflecting the preparation time required before each use; $A$ is the availability, reflecting the adaptability or performance variation range of the product under different conditions. $A$ is affected by the environmental coefficient ($E C$), including the water temperature coefficient ($W T C$), the water depth coefficient ($W D C$), the flow coefficient ($W C C$), the noise coefficient ($N C$), or the interference coefficient ($I C$). Therefore, we can obtain the formula for calculating availability:

#mitex(`A=WTC\times WDC\times WCC\times NC\times IC`)

=== Data Processing

We collected data online to obtain the parameters of these equipment, where $E S$ represents echo sounder, $S S S$ represents side scan sonar, $P L$ represents beacon locator, $M M$ represents magnetometer, $O I$ represents optical imaging system. Based on this data, we can provide the following data table:

#figure(
  table(
    columns: (0.1fr, 0.18fr, 0.18fr, 0.18fr, 0.18fr, 0.18fr),
    table.header([], [ES], [SSS], [PL], [MM], [OI]),
    [C], [15000], [85000], [15000], [50000], [50000],
    [A], [4291667], [1206667], [1580000], [633333], [1293333],
    [M], [5500], [1500], [500], [2500], [5000],
    [R], [8], [4], [1.1], [1.2], [0.5],
    [U], [480], [960], [108], [300], [369],
  ),
  caption: [The Data of the Equipment],
)

== Optimization Model Construction

=== Objective Function Construction

Our objective function is to minimize the total cost, maximize the equipment availability, and minimize the available time. To achieve this, we set the decision parameter $x_i$ (containing 0 and 1) to represent whether to purchase the equipment, and we obtained the following series of objective functions.



==== Cost Minimization Function

By connecting the purchase cost, annual maintenance cost, and utilization rate, we can obtain the following expression:

#mitex(`f\left( x \right) =\sum_{i=1}^n{\left( C_i\cdot x_i+\frac{M_i}{U_i}\cdot x_i \right)}`)

==== Availability Maximization Function

By connecting the availability calculation formula mentioned above, we can obtain the following expression:

#mitex(`A\left( x \right) =-\sum_{i=1}^n{\left( A_i\cdot x_i \right)}`)

==== Preparation Time Minimization Function

By connecting the time required for each device to transition from decision use to operational readiness, we can obtain the following expression:

#mitex(`T\left( x \right) =\max \left\{ R_i\cdot x_i \right\}`)


=== Optimization Target

To seek the best balance between cost minimization, availability maximization, and preparation time minimization, we used *genetic algorithm* to screen and generate a series of optimization solutions. The optimization solutions we screened are shown in the following table:

#figure(
  table(
    columns: (0.15fr, 0.08fr, 0.08fr, 0.08fr, 0.08fr, 0.08fr, 0.15fr, 0.15fr, 0.15fr),
    table.header([], [ES], [SSS], [PL], [MM], [OI], [Readiness], [Availability], [Cost]),
    [Scheme 1], [1], [1], [1], [1], [1], [8], [9005000], [215000],
    [Scheme 2], [0], [0], [1], [0], [1], [1.1], [2873333], [65000],
    [Scheme 3], [0], [1], [1], [0], [1], [4], [4080000], [150000],
  ),
  caption: [Three Optimization Schemes],
)

== Final Allocation Scheme

The three schemes we screened correspond to our suggestions for equipment:

+ Scheme 1 is suitable for the main ship, which is the optimal performance scheme but the highest in cost. The main ship, relying on its large volume and sufficient preparation time, is equipped with the latest rescue equipment. Not only is its role limited to rescue, but it also serves as a command and coordination center.

+ Scheme 2 is suitable for the leading rescue ship. Although it is equipped with fewer devices, it has a low state of preparedness and a short response time, making it suitable for initial rescue after an accident.

+ Scheme 3 is suitable for the middle rescue ship. It comprehensively considers response time and equipment. Although it is slower to deploy than the leading rescue ship, it can significantly enhance rescue capabilities.

= Bayesian Search Model

== Model Assumptions

To construct and simplify the Bayesian search model, we make the following reasonable assumptions:

+ *The region can be discretized into N non-overlapping grid units.* The search region is discretized into N non-overlapping grid units, with each grid having uniform internal environment and uniform target distribution within the grid.

+ *Prior probability is known.* Through the positioning model (drift, current, terrain, failure mode, etc.) we can obtain the prior probability $P_i^(\(0\))$ of the submarine in each grid, which represents the probability that the submarine is in the $i$-th grid before the search. The prior probability is updated with the search process, and the sum of the prior probability is 1:

  #mitex(`\sum_{i=1}^N{P_{i}^{\left( 0 \right)}=1}`)

+ *Search time can be accumulated.* The search equipment has a limited available time in each round, and the total search time is the sum of all round times.

+ *Target relative static or slow moving.* In the search stage, the relative position change of the search equipment and the submarine can be ignored, or its relative position movement is already included in the prior probability.

== Bayesian Search Model Construction

=== Core Variable Definition

+ $P_i^(\(k\))$ represents the probability that the submarine is in the $i$-th grid after the $k$-th search.

+ $x_i^(\(k\))$ is the search decision variable, representing whether to search the region in the $k$-th iteration, with the following values:

  #mitex(`x_{i}^{\left( k \right)}=\left\{ \begin{array}{l}
	1,\ grid\ i\ in\ the\ k-th\ search\ iteration.\\
	0,\ grid\ i\ is\ not\ searched\ in\ the\ kth\ iteration.\\
\end{array} \right.`)

+ Assuming the target is in grid $i$, the probability of detection in the $k$-th round is $q_i^(\(k\))$. According to the Koopman search model@koopman1957, $W$ is the effective scan width of the sonar, $v$ is the navigation speed of the search equipment, and $S$ is the area of a unit grid. We take the exponential saturation model for the detection probability:

  #mitex(`q_{i}^{\left( k \right)}=1-\exp \left( -\frac{W\cdot v\cdot t_{i}}{S} \right)`)

+ $P_(f o u n d)^(\(k\))$ represents the single-round discovery probability. If the target is in grid $i$, then the discovery probability in the $k$-th round is:

  #mitex(`P_{found}^{\left( k \right)}=\sum_{i=1}^N{P_{i}^{\left( k \right)}q_{i}^{\left( k \right)}x_{i}^{\left( k \right)}}`)

=== Probability Update

In the previous three-dimensional particle tracking model, we obtained the probability distribution of the submarine's location. After discretizing the search region into $N$ small grids, we selected the grid with the highest probability as the search starting point. After searching this grid, if the submarine is not found, the probability of the surrounding grids increases. Based on Bayes' formula, we obtained the update formula for probability@stone2016:

#mitex(`P_{i}^{\left( k+1 \right)}=\frac{P_{i}^{\left( k \right)}\left( 1-q_{i}^{\left( k \right)}x_{i}^{\left( k \right)} \right)}{\sum_{i=1}^N{P_{i}^{\left( k \right)}\left( 1-q_{i}^{\left( k \right)}x_{i}^{\left( k \right)} \right)}}`)

=== Model Implementation

We selected the grid with the highest probability as the search starting point, and then used Bayes' probability to solve and update the probability of the remaining grids. After obtaining the probability of the other grids, we combined the greedy algorithm to make the search towards the grid with a higher probability, thus maximizing the discovery probability at each step and maximizing the cumulative discovery probability, minimizing the time of locating the lost submarine.

=== Time Accumulation Probability Function Solution

We set the time $t_i$ for searching one grid to a constant value $30s$, fixed the number of rounds $m$ to a certain value, and thus the total time was determined:

#mitex(`T=t_i\cdot m`)

We define $P_(\(m\))$ as the probability of finding the target at least once in the first $m$ rounds of search, which is the probability we seek to accumulate over time. Combining the formula for the probability of not finding the target in the first $m$ rounds, we can obtain:

#mitex(`P\left( m \right) =1-\prod_{k=1}^m{\left( 1-P_{found}^{\left( k \right)} \right)}`)

By combining the initial probability of each grid, the Bayes' update formula for probability, and the formula for the single-round discovery probability, we can derive the relationship between $m$ and $P\(m\)$. Finally, we establish the relationship between $P\(m\)$ and $T$ using $m$ as a medium, thus obtaining the time accumulation function for the probability of finding the submarine:

#img-single(img: image("figures/61.svg", width: 86%), caption: "Search probability changes with time")

== Model Extension

After establishing the three-dimensional Lagrangian particle tracking model and the Bayesian search model, we hope to extend and expand them. We respectively extend the tracking model to the Caribbean Sea; extend the search model to multiple submarines moving in a large area.

== Caribbean Sea Positioning Model

=== Data Processing

+ *Terrain data*：We obtained the terrain data of the Caribbean Sea from the web and generated the following three-dimensional terrain map:

  #img-single(img: image("figures/71.svg", width: 100%), caption: "Caribbean Sea terrain map")

+ *Current data*：Based on real data, the currents in the Caribbean Sea are more chaotic and faster. Therefore, we increased the random perturbation and current speed in the horizontal direction of the model and substituted the terrain map of the Caribbean Sea to finally obtain the *three-dimensional particle tracking model* based on the data of the Caribbean Sea:

  #img-single(img: image("figures/72.png", width: 43%), caption: "Caribbean Sea current map")

= Model Implementation

Since the flow direction of the Caribbean Sea is more chaotic and the speed is greater, we increased the random perturbation and flow speed in the horizontal direction of the model and substituted the terrain map of the Caribbean Sea to finally obtain the *three-dimensional particle tracking model* based on the data of the Caribbean Sea:

#img-single(img: image("figures/73.svg", width: 100%), caption: "Caribbean Sea particle tracking model")

From the figure, it can be seen that due to the increase in flow speed, the horizontal displacement of particles also increases, which makes the entire particle trajectory probability graph longer, and the ratio of the impact of random perturbation caused by flow direction on the motion trajectory decreases.

== Extension of Multiple Submarines and Multiple Rescue Boats

In the search extension model, this paper explores a more complex and realistic scenario: two submarines are simultaneously lost, and two rescue boats are collaborating on search tasks.

=== Core Variable Definition

We still discretize the search region into $N$ grids and define the following variables:

+ $A_1$,$A_2$: two submarines.

+ $s=1\,2$: two rescue boats.

+ $k\,i$: search round and grid number.

+ $P_(i\,s\,A_j)^(\(k\))$: at the beginning of the $k$th round of search, the detection probability of submarine $A_j$ in grid $i$.

+ $q_(i\,s\,A_j)^(\(k\))$: in the condition that submarine $A_j$ is in grid $i$, the detection probability of rescue boat $s$ in the $k$th round of search.

+ $x_(i\,s)^(\(k\))$: search decision variable of rescue boat $s$ allocated to grid $i$.

=== Bayesian Update Formula

Based on the search model, the Bayesian probability update formula can be extended. If the submarine $A_j$ has not been discovered after the $k$th round of search, then its position probability update formula is:

#mitex(`P_{i,A_j}^{\left( k+1 \right)}=\frac{P_{i,A_j}^{\left( k \right)}\prod_{s=1}^2{\left( 1-q_{i,s,A_j}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)}}{\sum_{i=1}^N{P_{i,A_j}^{\left( k \right)}\prod_{s=1}^2{\left( 1-q_{i,s,A_j}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)}}}`)

=== Single Round Discovery Probability Modeling

As an example, let's consider the single-round discovery probability of submarine $A_1$. In the $k$-th round of search, if submarine $A_1$ is in grid $i$, the detection events of the two rescue boats in this grid are independent.

Therefore, the probability that both rescue boats fail to discover submarine $A_1$ is:

#mitex(`\prod_{s=1}^2{\left( 1-q_{i,s,A_1}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)}`)

Correspondingly, the probability that at least one rescue boat discovers submarine $A_1$ in grid $i$ is:

#mitex(`1-\prod_{s=1}^2{\left( 1-q_{i,s,A_1}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)}`)

Since the submarine can only be in one grid at any moment, the events of different grid positions are mutually exclusive. Based on the total probability formula, the total probability of discovering submarine $A_1$ in the $k$th round is:

#mitex(`f_{A_1}^{\left( k \right)}=\sum_{i=1}^N{P_{i,A_1}^{\left( k \right)}\cdot \left[ 1-\prod_{s=1}^2{\left( 1-q_{i,s,A_1}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)} \right]}`)

Similarly, the discovery probability formula of submarine $A_2$ in the $k$th round of search is:

#mitex(`f_{A_2}^{\left( k \right)}=\sum_{i=1}^N{P_{i,A_2}^{\left( k \right)}\cdot \left[ 1-\prod_{s=1}^2{\left( 1-q_{i,s,A_2}^{\left( k \right)}\cdot x_{i,s}^{\left( k \right)} \right)} \right]}`)

=== Single Round Discovery Probability Modeling

Assuming that the search rounds are independent, the probability that submarine $A_j$ is never discovered in the first $m$ rounds of search is:

#mitex(`\prod_{k=1}^m{\left( 1-f_{A_j}^{\left( k \right)} \right)}`)

Therefore, its cumulative discovery probability is:

#mitex(`P_{A_j}^{\left( m \right)}=1-\prod_{k=1}^m{\left( 1-f_{A_j}^{\left( k \right)} \right)}`)

=== Joint Cumulative Discovery Probability of Two Submarines

Based on the above preparations, through calculation, the cumulative probability of discovering at least one submarine can be obtained:

#mitex(`P_{any}^{\left( m \right)}=1-\prod_{k=1}^m{\left( 1-f_{A_1}^{\left( k \right)} \right) \left( 1-f_{A_2}^{\left( k \right)} \right)}`)

The cumulative probability of discovering both submarines is:

#mitex(`P_{both}^{\left( m \right)}=P_{A_1}^{\left( m \right)}\cdot P_{A_2}^{\left( m \right)}`)

=== Numerical Simulation and Result Analysis

Based on the Bayesian positioning model and cumulative discovery probability model established in the previous section, this section analyzes the evolution of the joint discovery probability with time under different rescue configurations through numerical simulation. The modeling process is as follows:

+ Initialize the prior probability distribution of the submarine's position in the search region.

+ In each round of search, update the posterior probability of the submarine's position based on the established search strategy.

+ Based on the updated probability distribution, calculate the single-round and cumulative discovery probability.

+ Repeat the above process to obtain the curve of cumulative discovery probability with the number of search rounds.

+ Set the time of each round of search to obtain the curve of cumulative discovery probability with time.

Finally, we obtained the probability function curves of one rescue boat searching for two submarines and two rescue boats searching for two submarines:

#img-single(img: image("figures/74.svg", width: 80%), caption: "One rescue boat searching for two submarines")

#img-single(img: image("figures/75.svg", width: 80%), caption: "Two rescue boats searching for two submarines")

By analyzing the images, it can be seen that $P_(a n y)$ initially grows faster, indicating that collaborative search is easier to locate at least one submarine in the early stages; $P_(b o t h)$ grows relatively slowly, reflecting the significantly longer search time required to complete multi-target rescue tasks; as the number of search rounds increases, both curves show a monotonically increasing trend, validating the consistency and reasonableness of the model in a probabilistic sense.

This result indicates that in the scenario of multiple submarines being lost, only targeting "at least one discovery" may overestimate the overall rescue completion level, while the joint probability of "all discovery" better reflects the task completion level.

= Memo to the Greek Government

*Subject*: Mathematical Modeling and Search Strategy for Lost Tourist Submersibles in the Ionian Sea

From: Team #260xxxx

*Executive Summary*

This memo summarizes the key results of our mathematical modeling study developed in response to the safety and regulatory requirements for tourist submersible operations in the Ionian Sea. The primary objective of our work is to predict the likely location of a submersible following a loss of communication or propulsion, and to design effective search strategies that maximize the probability of successful recovery. Our approach is fully grounded in physical principles and probabilistic reasoning and is consistent with established search-and-rescue theory. The results indicate that the proposed models are reliable, interpretable, and adaptable to real operational conditions, providing a sound technical basis for regulatory approval.

*Location Prediction Model*

We model the disabled submersible as a particle moving in a three-dimensional ocean environment. In the vertical direction, the motion is governed by the balance among gravity, buoyancy, and hydrodynamic drag. Due to the strong damping effects of water resistance, the submersible is assumed to reach its terminal velocity rapidly, allowing the use of a quasi-steady approximation. This formulation enables the model to capture the possibility of neutral buoyancy, where the submersible may stabilize at a certain depth rather than sinking continuously.

Seawater density is treated as a function of depth and is obtained through empirical fitting to observational data. In addition, a volume correction model is incorporated to account for the compression of the submersible under high pressure at depth. Together, these components determine the vertical velocity of the submersible as a function of depth.

In the horizontal plane, the submersible is advected by ocean currents, with stochastic perturbations added to represent unresolved turbulence and uncertainty in current measurements. By combining the vertical and horizontal models, we construct a three-dimensional Lagrangian particle tracking model. An ensemble of simulated trajectories yields a probabilistic description of the submersible’s possible locations over time.

*Search and Probability Updating Model*

To guide search operations, the potential search region is discretized into a finite number of grid cells. Each cell is assigned a prior probability representing the likelihood that the submersible is located within it. As search assets survey specific regions without detection, Bayesian updating is applied to revise the probability distribution, ensuring that probability mass is conserved and redistributed to unexplored areas.

The probability of detection depends on both the local probability of the submersible’s presence and the detection capability of the search equipment. For scenarios involving multiple submersibles and multiple search vessels, the model extends naturally under a conditional independence assumption. We distinguish between the probability of finding at least one submersible and the probability of finding all submersibles, emphasizing that these two measures can differ substantially and should be interpreted carefully in safety evaluations.

*Numerical Simulation Results*

Numerical simulations were conducted under representative conditions for the Ionian Sea. The results show that coordinated searches significantly improve detection efficiency compared to single-vessel operations. The cumulative probability of success increases monotonically with search time, confirming the internal consistency of the model. When multiple submersibles are involved, the probability of locating all targets grows more slowly, highlighting the increased complexity of such scenarios.

*Conclusions*

The models developed in this study provide a coherent and quantitative framework for predicting submersible motion and designing effective search strategies. All assumptions are physically justified and clearly stated, and the resulting conclusions are supported by numerical simulations. We believe that this work demonstrates the feasibility of safe tourist submersible operations in the Ionian Sea, provided that appropriate monitoring and search procedures are in place.

#bibliography("references.bib")
