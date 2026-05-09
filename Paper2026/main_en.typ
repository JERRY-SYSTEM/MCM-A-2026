#import "./mcm-scaffold/0.2.0/lib.typ": *
#import "@preview/mitex:0.2.6": *
#import "@preview/meander:0.4.0"
#import meander: *

#show math.equation.where(block: true): set block(above: 0.8em, below: 0.8em)
#show figure.where(kind: image): set figure(gap: 0.5em)
#show bibliography: set par(spacing: 0.9em) 

#show: mcm.with(
  title: "Smartphone Battery Life Prediction and Optimization",
  problem-chosen: "A",
  team-control-number: "260xxxx",
  year: "2026",
  summary: [
  To characterize the continuous variation of battery State of Charge (SOC) in smartphones under real-world conditions and predict Time-to-Empty (TTE), this paper constructs a systematic mathematical model framework centered on four core tasks, followed by solution, validation, and application analysis.

  For Task 1, starting from energy conservation and the fundamental definition of SOC, we establish the *Simplest SOC Continuous Time Model* based on a power depletion differential equation. We then develop individual *power sub-models* for the screen, WiFi, LTE cellular network, GPS/audio devices, CPU, and background tasks, integrating them into the final *SOC Continuous Time Model*. Using the *Forward Euler method* to discretize the differential equation, we obtain continuous linear SOC decay curves and TTE predictions.

  For Task 2, the model is applied to typical scenarios—standby, light, moderate, and heavy use—across indoor (WiFi) and outdoor (Cellular) environments. Results show that SOC decreases approximately linearly, with outdoor TTE significantly shorter than indoor TTE. Prediction uncertainty is quantified using standardized variance: the CPU module shows low uncertainty (0.3), whereas the cellular network exhibits substantially higher uncertainty (1.428), indicating higher uncertainty in network-related power consumption prediction. Further power decomposition reveals that cellular data (outdoors) or WiFi (indoors) is the dominant factor, followed by the screen, while the CPU and speakers alternate as the third-largest consumers. GPS has a relatively minor impact.

  For Task 3, we relax the "constant voltage" and "constant effective capacity" assumptions by introducing an *OCV–SOC non-linear voltage model* and a *capacity decay model* varying with temperature and equivalent cycles. Results indicate that voltage variation has minimal impact on TTE, whereas temperature and cycle count significantly influence battery life via effective capacity, showing high model sensitivity. Additionally, Monte Carlo simulations characterize differences in user behavior, demonstrating that varying habits lead to significant TTE fluctuations and that the model is equally sensitive to usage patterns.

  For Task 4, based on power distribution and sensitivity results, we propose user strategies to extend battery life. Guided by the *Pareto front*, we develop a *multi-objective optimization model* to minimize average power while maximizing network and display experiences. By converting experience metrics into constraints and solving the resulting single-objective problem via the *interior point method*, the proposed approach extends smartphone battery life by approximately 16 minutes. Finally, the model is naturally extended to battery aging analysis and energy prediction for smart bands.

  Finally, we analyze the strengths and weaknesses of the overall model and provide an executive-style summary of the research.
  ],
  keywords: [SOC continuous-time model; Forward Euler method; OCV–SOC non-linear model; Battery capacity variation model; Interior point method],
  magic-leading: 0.58em,
  magic-spacing: 0.75em,
)

= Introduction

== Problem Background

#meander.reflow({
  placed(top + right, figure(
    image("figures/11.png", width: 45%),
    caption: [Schematic of battery SOC variation],
  ))
  container()
  content[
    #set par(justify: true)
    #h(2em) With the high penetration of smartphones, functional complexity and usage frequency continue to rise, heightening user concern regarding battery life. However, power consumption behavior is significantly uncertain: electricity decline rates vary drastically across scenarios, and power continues to drain even in idle states. This uncertainty stems from the dynamic changes in screen brightness, processor load, network connectivity, GPS, and background tasks, while being influenced by ambient temperature and battery aging, leading to distinct power characteristics for the same device under different conditions.
  ]
})

#h(2em) Traditional battery models based on discrete time or empirical fitting struggle to explain the mechanisms behind these changes or accurately predict TTE. Therefore, it is essential to construct a physics-based continuous-time model to characterize the dynamic evolution of SOC and achieve reliable TTE predictions in real-world scenarios, providing theoretical support for energy optimization and battery management.

== Restatement of the Problem

The battery endurance of modern smartphones is difficult to predict, as SOC is intricately affected by the screen, processor, network, background tasks, and environment. This problem requires constructing a continuous-time mathematical model based on physical mechanisms or mechanistic reasoning for lithium-ion batteries to describe SOC dynamics under real usage and predict TTE across various scenarios.

Based on this, our core tasks include:

#[#set list(marker: [◆])
  
  - *Task 1:* Establish a continuous-time battery SOC dynamic model. Starting from a simplified discharge description, gradually incorporate various consumption factors using data support to build a comprehensive discharge process model.
  
  - *Task 2:* Use the model to predict TTE under different initial battery levels and usage scenarios, comparing results with reasonable expectations to analyze key drivers and model performance.
  
  - *Task 3:* Test model sensitivity to changes in assumptions, parameters, and usage patterns, evaluating prediction rationality and accuracy while analyzing the model's scope and limitations.
  
  - *Task 4:* Refine user behaviors and strategies to extend battery life, translating findings into practical user recommendations. Analyze model transferability (capacity fade due to aging) and scalability (extension to other portable devices).

]

== Our Work

#figure(
  image("figures/12.pdf", page: 1, width: 100%),
  caption: [Our Work],
)

For Task 1, we construct a *Simplest SOC Continuous Time Model* based on energy conservation and develop individual power sub-models for the screen, WiFi, cellular networks, GPS/audio, CPU, and background tasks. These are integrated into a highly interpretable *Final SOC Continuous Time Model*, solved numerically via the *Forward Euler method*.

For Task 2, we apply the model to typical scenarios including standby, light, moderate, and heavy use, distinguishing between indoor WiFi and outdoor cellular environments to predict TTE. We analyze model performance through *uncertainty quantification* and identify key power-consuming drivers via *power decomposition*.

For Task 3, we relax the assumptions of constant voltage and capacity by introducing an *OCV–SOC non-linear voltage model* and a *capacity change model* related to temperature and cycle count. Furthermore, we employ *Monte Carlo simulations* to analyze usage patterns, systematically assessing the model's sensitivity to voltage, temperature, battery aging, and usage habits to verify its robustness.

For Task 4, we propose user energy-saving strategies based on power distribution and sensitivity results. We construct an *optimization model* balancing power consumption, network experience, and visual experience, while demonstrating the model's *extensibility* in battery aging prediction and wearable device energy modeling.

= Assumptions and Justifications

This paper is based on the establishment of the models under the following assumptions.

#[#set list(marker: [◆])
  
  - *Assumption 1:* The effective battery capacity remains constant over short durations.
    
    *Justification:* Temperature changes and battery aging are slowly varying states whose timescales are much larger than the SOC discharge process.
  
  - *Assumption 2:* The battery output voltage is approximately constant (nominal voltage) during discharge.
    
    *Justification:* Lithium-ion battery voltage changes slowly within the main operating range; its impact on SOC is minor compared to the variations in load power.
  
  - *Assumption 3:* Power consumption of each module is independent and directly additive.
    
    *Justification:* Smartphone hardware modules are powered in parallel, making their electrical power independent. Mainstream energy models utilize this additivity assumption, and experiments have verified that its error is minimal.

]

= Notations

#threee-line-background-table(
  columns: (17%, 65%),
  align: (center, center),
  headers: ([Symbol], [Explain]),
  bodies: (
    [$S O C\(t\)$], [State of charge],
    [$Q\(t\)$], [Remaining charge in smartphone  battery],
    [$C$], [Total available capacity],
    [$C_(e f f)\(T,N\)$], [Effective capacity of the battery under current conditions],
    [$I\(t\)$], [Battery output current],
    [$V\(t\)$], [Battery output voltage],
    [$V_(n o m)$], [Nominal voltage],
    [$P_(t o t a l)$], [Total power consumption],
    [$E_a$], [Activation energy],
    [$S$], [Capacity fade factor],
    [$r\(t\)$], [Refresh rate],
  ),
  caption: "Symbol Description",
)

= SOC Continuous Time Model: Task 1

To construct a continuous-time power consumption model for smartphone batteries, we establish the basic framework based on the definition of the battery state of charge. Starting from the principle of energy conservation, we treat the battery as an energy storage tank "drained by various loads." We progressively incorporate power consumption factors such as the screen, WiFi, mobile data, GPS, processor, and background tasks to derive the final SOC Continuous Time Model.

#figure(
  image("figures/41.pdf", page: 1, width: 88%),
  caption: [Flowchart of the overall model],
)<img41>

== Construction of the Simplest Model

The battery's State of Charge ($#mitex(`SOC(t)`)$) is defined as the ratio of the current remaining charge to the total available battery capacity, typically expressed as a percentage:

#mitex(`SOC\left( t \right) =\frac{Q\left( t \right)}{C}`)

The actual effective capacity of a battery ($#mitex(`C_{eff}`)$) is not constant; it decreases as temperature ($T$) drops and permanently decays as the number of equivalent cycles ($N$) increases. Therefore, we replace the nominal capacity $C$ in the denominator with the condition-dependent effective capacity $#mitex(`C_{eff}(T,N)`)$, obtaining a more precise definition:

#mitex(`SOC\left( t \right) =\frac{Q\left( t \right)}{C_{eff}\left( T,N \right)}`)

Since temperature and equivalent cycles are slowly changing state variables within the current time scale—with rates significantly lower than the dynamic changes of SOC—we treat $#mitex(`C_{eff}(T,N)`)$ as a constant. Differentiating both sides of the equation with respect to time yields the expression for the rate of change of the SOC:

#mitex(`\frac{dSOC\left( t \right)}{dt}=\frac{1}{C_{eff}\left( T,N \right)}\cdot \frac{dQ\left( t \right)}{dt}`)

According to basic electrical principles, current $I\(t\)$ is the derivative of charge $Q\(t\)$ with respect to time, and output power $P\(t\)$ is the product of output current and output voltage $V\(t\)$. Thus:

#mitex(
  `\frac{dQ\left( t \right)}{dt}=-I\left( t \right) ,\ \ \ \ \ \ P\left( t \right) =I\left( t \right) \cdot V\left( t \right)`,
)

Substituting these into the SOC rate of change expression, we obtain:

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) \cdot V\left( t \right)}`)

During the discharge process of a lithium-ion battery, the terminal voltage corresponding to most of the capacity changes very gradually, staying approximately stable in a "plateau" region. For computational simplicity, we approximate the battery output voltage as a fixed constant, the nominal voltage $#mitex(`V_{nom}`)$. Replacing the output voltage with the nominal voltage, we obtain the *basic model framework* for battery depletion:

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}`)

== Screen Power Consumption Analysis

=== Analysis of On/Off States

Consider the energy consumption difference between the "on" and "off" states of the screen. Let $#mitex(`P_{screen}(t)`)$ denote the system power consumption related to the screen state. We decompose this into the baseline power consumption when the screen is off ($#mitex(`P_{off}`)$) and the additional power consumption once the screen is lit ($#mitex(`\varDelta P_{on}\left( t \right) `)$). Introducing a decision variable $#mitex(`x_{on}(t)`)$ to indicate whether the screen is on, the total expression for screen power is:

$
  P_(s c r e e n)\(t\)=P_(o f f)+x_(o n)\(t\) dot Delta P_(o n)\(t\)\,quad x_(o n)\(t\)=cases(0\, quad #text[Screen Off], 1\, quad #text[Screen On])
$

=== Analysis of Lighting Increment

Even when the screen is on but displaying black pixels, components like AMOLED display drivers, clocks, and scanning circuits must still operate. Thus, the screen consumes power even in the "on" state. Furthermore, when the screen displays brighter content, pixel luminescence causes additional consumption. Therefore, the lighting increment can be further decomposed into:

#mitex(`\varDelta P_{on}\left( t \right) =\left( P_{on}-P_{off} \right) +P_{emit}\left( t \right)`)

Where $#mitex(`P_{on}`)$ is the power level when the screen is lit and displaying black; $#mitex(`P_{on}-P_{off}`)$ is the fixed power increment from off to black; and $#mitex(`P_{emit}(t)`)$ is the variable power consumption caused by pixel luminescence.

=== Variable Power Consumption Analysis

The variable power consumption of the screen changes with brightness and content. To quantify these, we introduce a brightness factor $b\(t\)$ and a content factor $c\(t\)$.

#[#set list(marker: [◆])
  
  - *Brightness Factor: $b\(t\)$*
    
    Define $#mitex(`L(t)`)$ as the global brightness setting of the OS, ranging from $L_(m i n)$ to $L_(m a x)$. Normalizing this value yields the dimensionless brightness factor $b\(t\)$:
    
    $ b lr(\( t \)) = frac(L lr(\( t \)) - L_(m i n ), L_(m a x )- L_(m i n ))\, quad b\(t\) in lr(\[ 0 \,1 \]) $
    
    $b(t)=0$ indicates minimum brightness, while $b(t)=1$ indicates the maximum setting.
  
  - *Content Factor: $c\(t\)$*
    
    Assume the display frame at time $t$ consists of $N$ pixels, indexed $#mitex(`i\in \left\{ 1,2,...,N \right\} `)$. Each pixel has a grayscale code value $#mitex(`G_{i}^{code}\left( t \right) \in \left\{ 0,1,...,255 \right\} `)$.
    
    The normalized grayscale intensity of the $i$-th pixel is:
    
    $ L_(i )lr(\( t \)) = frac(G_(i )^(c o d e )lr(\( t \)), 2 5 5)\, quad L_(i )lr(\( t \)) in lr(\[ 0 \,1 \]) $
    
    The content factor characterizing the overall brightness level of the image is:
    
    $ c lr(\( t \)) = frac(1, N)sum_(i = 1 )^(N )L_i \( t \)\, quad c\(t\) in lr(\[ 0 \,1 \]) $
    
    $c\(t\)=0$ corresponds to an all-black screen, and $c\(t\)=1$ to an all-white screen. A larger $c\(t\)$ indicates a brighter overall image, requiring higher luminous power.
  - *Calculation of Variable Power*
    
    Research @5227097 shows that the variable power of an OLED screen is determined by two factors: the system brightness limit and the average grayscale brightness of the content. These correspond to $b\(t\)$ and $c\(t\)$ respectively. Since OLED power increases with brightness, variable power is strongly correlated with both. Treating them as independent variables, we construct a multiplicative power model:
    
    #mitex(`P_{emit}\left( t \right) \propto b\left( t \right) \cdot c\left( t \right)`)
    
    This is an engineering simplification based on experimental patterns rather than an exact pixel-level expression, maintaining major trends while reducing complexity. Introducing a scaling coefficient $k_s$, the variable power is:
    
    #mitex(`P_{emit}\left( t \right) =k_s\cdot b\left( t \right) \cdot c\left( t \right)`)

]

=== Total Power Consumption Analysis

Combining the off-state baseline, the lighting increment, and the variable power, we obtain the final *Screen Total Power Model*:

#mitex(
  `P_{screen}\left( t \right) =P_{off}+x_{on}\left( t \right) \cdot \left( \left( P_{on}-P_{off} \right) +k_s\cdot b\left( t \right) \cdot c\left( t \right) \right)`,
)

We obtained screen power data under various states @10930080 and fitted the parameters for the total power model.

#figure(
  table(
    columns: (20%, 10%, 10%, 10%),
    stroke: none,
    table.hline(),
    table.header([Parameter], [$P_(o f f)$], [$k_s$], [$P_(o n)$]),
    table.hline(stroke: 0.5pt),
    [Value (W)], [0.026], [0.941], [0.273],
    table.hline(),
  ),
  caption: [Screen power model parameters],
)

By incorporating these parameters, we obtain the relationship between total power consumption, the brightness factor, and the content factor as shown in @img42. Total power increases as both factors grow.

#figure(
  image("figures/42.svg", width: 65%),
  caption: [Relationship between screen power, brightness, and content],
)<img42>

== WiFi Power Consumption Analysis

The energy consumption of the WiFi module stems from two categories:

+ *Connection Maintenance/Listening/Protocol Overhead*

  This persists even without data transmission and is approximated as constant idle power $#mitex(`P_{wifi,idle}`)$.

+ *Data Transmission-Related Power*

  When data is uploaded, downloaded, encoded, or modulated, power increases significantly with the data rate. Let $#mitex(`r_{wifi}(t)`)$ be the instantaneous transmission rate and $#mitex(`\varepsilon _{wifi}`)$ be the energy required to transmit 1 bit. Using a first-order linear approximation @6888881, the dynamic transmission power $#mitex(`P_{wifi,dyn}(t)`)$ is:

  #mitex(`P_{wifi,dyn}=\varepsilon _{wifi}\cdot r_{wifi}\left( t \right)`)

Combining these with a decision variable $#mitex(`x_{wifi}`)$, we derive the *WiFi Power Model:*

$
  P_(w i f i)\(t\)=x_(w i f i)\(t\) dot \(P_(w i f i,i d l e)+ε_(w i f i) dot r_(w i f i)\(t\)\)\, quad x_(w i f i)\(t\)=cases(0\, quad #text[WiFi Off], 1\, quad #text[WiFi On])
$

Substituting data from @6888881, we obtain the parameter values:

#mitex(
  `\left\{ \begin{array}{l}
	P_{wifi,idle}=0.3503W\\
	\varepsilon _{wifi}=1.31\times 10^{-8}J/bit\\
\end{array} \right.`,
)

== Cellular Network Power Consumption Analysis

Cellular module energy consumption comes from:

+ *Fixed Power*: Constant power $#mitex(`P_{lte,idle}`)$ when the network is active.

+ *Data Transmission Power*: Define the uplink rate $#mitex(`r_{ul}(t)`)$ as the rate at which the terminal transmits data to the base station at time $#mitex(`t`)$, and $#mitex(`k_{ul}`)$ as the energy consumed per bit. The transmission power is:
  
  #mitex(`P_{ul}\left( t \right) =k_{ul}\cdot r_{ul}\left( t \right)`)

+ *Data Reception Power*: Define the downlink rate $#mitex(`r_{dl}(t)`)$ as the rate at which the terminal receives data from the base station at time $#mitex(`t`)$, and $#mitex(`k_{dl}`)$ as the energy consumed per bit. The reception power is:
  
  #mitex(`P_{dl}\left( t \right) =k_{dl}\cdot r_{dl}\left( t \right)`)

+ *Tail Power*: To maintain responsiveness, the phone "idles" in a high-power state for a period after data transmission ends, creating tail power $#mitex(`\varDelta P_{tail}\left( t \right) `)$:
  
  #mitex(`\varDelta P_{tail}\left( t \right) =P_{tail}\cdot x_{tail}\left( t \right)`)
  
  In the above equation, $#mitex(`P_{tail}`)$ represents the additional power when the tail state is fully activated. We use $#mitex(`x_{tail}(t)`)$ to reflect the activation level of the tail, which varies continuously within the range $#mitex(`[0,1]`)$. This paper adopts an exponential kernel to characterize the tail loss, which decreases over time with a diminishing rate of decay; thus, $#mitex(`x_{tail}(t)`)$ follows an exponential decay trend. To determine if there is data activity within the time interval $#mitex(`(t_{0},t)`)$, we introduce a decision variable $#mitex(`x_{act}(t)`)$ and the activation level $#mitex(`x_{0}`)$ at time $#mitex(`t_{0}`)$. By further introducing the relaxation time $#mitex(`\tau `)$ to describe the decay model @Huang2012ACE, we have:
  
  #mitex(`x_{tail}\left( t \right) =x_0\cdot e^{\left( -\frac{t-t_0}{\tau} \right)},\ \ \ x_{act}(t)=0`)

  $ x_(t a i l )\(t\)= 1 - lr(\( 1 - x_(0 ) \)) dot.c e^(lr(\( - frac(t - t_(0 ), tau) \)))\,thick thick thick x_(a c t )\(t \)= 1  $

  Using the decision variable $#mitex(`x_{act}(t)`)$ to integrate the two, we can get the differential equation about the activation degree of tail power consumption:

  #mitex(
    `\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right)`,
  )

+ *Total Power:* Integrating these, we obtain the *Cellular Network Total Power Model*:
  
  #mitex(
    `\left\{ \begin{array}{l}
	\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right)\\
	x_{tail}\left( t_0 \right) =x_0\\
	P_{lte}\left( t \right) =x_{lte}\left( t \right) \cdot \left( P_{lte,idle}+k_{dl}r_{dl}\left( t \right) +k_{ul}r_{ul}\left( t \right) +P_{tail}x_{tail}\left( t \right) \right)\\
\end{array} \right.`)

Parameters are sourced from @Balasubramanian2009EnergyCI @6970731, and the differential equation is discretized via *Forward Euler*:

$ x_(t a i l )lr(\( t_(k + 1 ) \)) = e^(- frac(Delta t, tau))x_(t a i l )lr(\( t_(k ) \)) + lr(\( 1 - e^(- frac(Delta t, tau)) \)) dot.c x_(a c t )lr(\( t_k \)) $

The cellular power profile, assuming data stops at $10s$, is shown in @img43.

#figure(
  image("figures/43.svg", width: 95%),
  caption: [Cellular network power profile],
)<img43>

== GPS and I/O Device Power Consumption Analysis

We use decision variables $#mitex(`x_{gps}(t)`)$ and $#mitex(`x_{sp}(t)`)$ for the GPS and speaker. Since their standby power is negligible, we only consider active power:

$ P_(g p s)\(t\)=x_(g p s)\(t\)P_(g p s)+x_(s p)\(t\)P_(s p) $

By querying data for specific device models @9322317, we obtained the fixed power consumption for both when activated:

#figure(
  table(
    columns: (12%, 12%, 30%),
    stroke: none,
    table.hline(),
    table.header([Device], [GPS], [Speaker(MAX98390)]),
    table.hline(stroke: 0.5pt),
    [Power], [$0.2W$], [$0.5W$],
    table.hline(),
  ),
  caption: [GPS and speaker power consumption],
)

== Processor Power Consumption Analysis

CMOS-based processors consume *Dynamic Power* (from transistor switching) and *Static Power* (from leakage current). Dynamic power consumption comes from the repeated charging and discharging of the load capacitance by the transistor during the logic state switching process, while static power consumption is mainly caused by the leakage current generated by the transistor in the non-ideal off state.

#[#set list(marker: [◆])
  
  - *Static Power:* Constant power $#mitex(`P_{cpu,idle}`)$.
  
  - *Dynamic Power:* In CMOS digital circuits, every logic flip requires charging the equivalent load capacitance $#mitex(`C`)$ to the supply voltage $#mitex(`V`)$, with the energy consumed per flip proportional to $#mitex(`CV^{2}`)$. Since not all nodes flip in every clock cycle, the switching activity factor $alpha$ is introduced to characterize the average proportion of the circuit participating in switching per clock cycle. Thus, the CPU's dynamic power can be expressed as:
    
    #mitex(`P_{dyn}=\alpha CV^2f`)
    
    Where $#mitex(`f`)$ denotes the processor's clock frequency. Given a specific processor architecture and workload, the parameters $alpha$ and equivalent capacitance $#mitex(`C`)$ can be approximated as constants, meaning dynamic power is primarily determined by $#mitex(`V^{2}`)$ and $#mitex(`f`)$. Based on empirical data @cpuk, we fitted the parameters for the dynamic power expression: $#mitex(`\alpha C\approx 0.3W\cdot GHz^{-1}\cdot V^{-2}`)$.
  
  - *Total Power:* Combining the static power consumption and dynamic power consumption of the processor, we get the *CPU total power consumption model*:

    $ P_(c p u )\(t\)= P_(c p u \,i d l e )+ alpha C V^(2 )f  $

]

The resulting power surface relative to voltage and frequency is shown in @img44.

#figure(
  image("figures/44.svg", width: 82%),
  caption: [CPU power surface],
)<img44>

== Background Task Power Consumption Analysis

Background power consists of idle power $#mitex(`P_{bg,idle}`)$ @Carroll2010AnAO and wakeup costs for $#mitex(`u_{bg}(t)`)$ processes with overhead coefficient $#mitex(`k_{bg}`)$ @6258304. After querying that the background fixed energy consumption is about $#mitex(`9\times 10^{-3}W`)$, and combining it with the fixed consumption of background tasks, we can get the expression of total power consumption of background tasks:

#mitex(`P_{bg}\left( t \right) =P_{bg,idle}+k_{bg}u_{bg}\left( t \right)`)

== SOC Continuous Time Total Model

Integrating all components, we obtain the complete *SOC Continuous Time Model*:

#mitex(`\left\{ \begin{array}{l}
	\frac{dSOC\left( t \right)}{dt}=-\frac{P_{total}\left( t \right)}{C_{eff}\left( T,N \right) V_{nom}}\\
	P_{total}\left( t \right) =P_{screen}\left( t \right) +P_{wifi}\left( t \right) +P_{gps}\left( t \right) +P_{cpu}\left( t \right) +P_{bg}\left( t \right) +P_{lte}\left( t \right)\\
	P_{screen}\left( t \right) =P_{off}+x_{on}\left( t \right) \left( \left( P_{on}-P_{off} \right) +k_sb\left( t \right) c\left( t \right) \right)\\
	P_{wifi}\left( t \right) =x_{wifi}\left( t \right) \left( P_{wifi,idle}+\varepsilon _{wifi}r_{wifi}\left( t \right) \right)\\
	P_{gps}\left( t \right) =x_{gps}\left( t \right) P_{gps}+x_{sp}\left( t \right) P_{sp}\\
	P_{cpu}\left( t \right) =P_{cpu,idle}+\alpha CV^2f\\
	P_{bg}\left( t \right) =P_{bg,idle}+k_{bg}u_{bg}\left( t \right)\\
	P_{lte}\left( t \right) =x_{lte}\left( t \right) \left( P_{lte,idle}+k_{dl}r_{dl}\left( t \right) +k_{ul}r_{ul}\left( t \right) +P_{tail}x_{tail}\left( t \right) \right)\\
	\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right) ,\ x_{tail}\left( t_0 \right) =x_0\\
\end{array} \right`)

We use the Forward Euler iterative equation to solve for the SOC curve:

#mitex(
  `SOC\left( t_{k+1} \right) =SOC\left( t_k \right) -\frac{P\left( t_k \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}\varDelta t`,
)

The resulting SOC curves and energy distributions for four usage scenarios are shown in @img45.

#figure(
  image("figures/45.svg", width: 100%),
  caption: [Continuous SOC curves],
)<img45>

= SOC Prediction Model Application: Task 2

After establishing the SOC continuous-time model, we apply it to real-world smartphone usage scenarios to predict Time-to-Empty (TTE) and identify the primary drivers of power consumption. Finally, we compare the predictions with empirical data to validate the model's accuracy and utility. The TTE is given by:

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) V_{nom}}\ \Rightarrow \ TTE=\int_0^{SOC\left( t=0 \right)}{\frac{C_{eff}\left( T,N \right) V_{nom}}{P\left( t \right)}}dSOC`)

== Scenario Analysis

Smartphone usage is categorized into the following typical scenarios:

+ *Standby:* The screen is off; only network, CPU, and background tasks consume power.

+ *Light Use:* Represented by web browsing; screen, CPU, and network are active.

+ *Moderate Use:* Characterized by multimedia streaming; higher activity across all modules.

+ *Heavy Use:* Represented by gaming; power consumption of all modules is maximized.

Since outdoor environments rely on cellular data while indoor environments provide stable WiFi, we further divide these scenarios into indoor and outdoor categories. Indoors uses WiFi with cellular and GPS off; outdoors uses cellular with WiFi off and GPS on.

To quantify power consumption, we extracted real-world samples from the *GreenHub Dataset* and established the following parameters:

#figure(
  table(
    columns: (16.5%, 9%, 12.5%, 13%, 13.5%, 10%, 10.5%, 15%),
    align: center + horizon,
    table.header(
      [],
      [Screen\ Power\ ($W$)],
      [WiFi\ ($M B\/s$)],
      [Data Upload\ ($M B\/s$)],
      [Data\ Download\ ($M B\/s$)],
      [CPU Power\ ($W$)],
      [Speaker],
      [Background\ Process],
    ),
    [Standby], [0], [0.2], [0.2], [0.1], [0.122], [Off], [3],
    [Light Use], [0.225], [2], [2], [0.5], [0.188], [On], [5],
    [Moderate Use], [0.42], [9], [8], [1], [0.232], [On], [5],
    [Heavy Use], [0.56], [12], [8], [4], [0.936], [On], [3],
  ),
  caption: [Power consumption capacity parameters],
)

== Time-to-Empty Predictions

Using the SOC model, we predicted the TTE for initial battery levels of $100\%$ and $50\%$.

#figure(
  image("figures/51.svg", width: 100%),
  caption: [TTE prediction at full charge],
)<img51>

#figure(
  image("figures/52.svg", width: 100%),
  caption: [TTE prediction at 50% charge],
)<img52>

The analysis shows that SOC decreases approximately linearly over time. TTE decreases progressively from standby to heavy use. For the same usage mode, outdoor TTE (cellular + GPS) is significantly shorter than indoor TTE (WiFi).

== Uncertainty Quantification and Model Performance

To further quantify the uncertainty of the model during the prediction process, we introduce the *Standardized Deviation* ($z$), defined as:

#mitex(`z=\frac{TTE_{model}-\overline{TTE_{real}}}{\sigma _{real}}`)

Where $#mitex(`TTE_{model}`)$ is the predicted time-to-empty, $#mitex(`\overline{TTE_{real}}`)$ is the mean of the observed real-world TTE data, and $#mitex(`\sigma_{real}`)$ is the standard deviation of the real data. For a set of real TTE data $#mitex(`\left\{ TTE_{real}^{\left( 1 \right)},TTE_{real}^{\left( 2 \right)},...,TTE_{real}^{\left( K \right)} \right\} `)$, the mean and standard deviation are calculated as:

#mitex(`\overline{TTE_{real}}=\frac{1}{K}\sum_{i=1}^K{TTE_{real}^{\left( i \right)}}`)

$ sigma_(r e a l )= sqrt(frac(1, K - 1)sum_(i = 1 )^(K )lr(\( T T E_(r e a l )^(lr(\( i \)))- overline(T T E_(r e a l)) \))^(2 )) $

The value $#mitex(`z`)$ represents a mathematical stratification based on the standard deviation scale. We use its absolute value to measure uncertainty: $#mitex(`\left| z \right|<1`)$ indicates *low uncertainty*; $#mitex(`1\le \left| z \right|<2`)$ indicates *moderate uncertainty*; and $#mitex(`\left| z \right|\ge 2`)$ indicates *high uncertainty*.

=== CPU Uncertainty Analysis

Considering only CPU power consumption, we obtain the TTE prediction and the violin plot of the $#mitex(`TTE_{real}`)$ distribution.

#figure(
  image("figures/55.svg", width: 100%),
  caption: [CPU prediction analysis],
)<img55>

Analysis shows $#mitex(`TTE_{model}`)$ is 182.21min, the mean is 182.12min, and the standard deviation is 0.298min. The final *Standardized Deviation* is 0.3, representing *low uncertainty*. This indicates that our model performs excellently in CPU power prediction.

=== Cellular Network Uncertainty Analysis

Considering only cellular network power consumption, we obtain the TTE prediction and the violin plot of the $#mitex(`TTE_{real}`)$ distribution.

#figure(
  image("figures/54.svg", width: 100%),
  caption: [Cellular network prediction analysis],
)<img54>

Analysis shows $#mitex(`TTE_{model}`)$ is 182.1min, the mean is 179.1min, and the standard deviation is 2.1min. The final *Standardized Deviation* is 1.428, representing *moderate uncertainty*. This suggests the model's performance in cellular network prediction is less ideal than that for the CPU.

== Analysis of Consumption Factors

Analyzing a smartphone starting at $100\%$ charge, we obtained the power distribution shown in @img53.

#figure(
  image("figures/53.svg", width: 100%),
  caption: [Power consumption distribution],
)<img53>

Through image analysis, we found that cellular networks are the *specific driver* of rapid battery drain when used outdoors, and WiFi networks are the *specific driver* of rapid battery drain when used indoors.

The following components are the *main power consumption factors* that lead to a significant reduction in battery life:

#[#set list(marker: [◆])
  
  - *Primary Factor: Network*
    In all outdoor scenarios, cellular data is the absolute dominant component, accounting for $45\%–60.9\%$ of power. WiFi dominates indoor scenarios, though its impact is comparable to the screen during light use. Cellular power consumption is notably higher than WiFi.
  
  - *Secondary Factor: Screen*
    When active, the screen is the second largest consumer. During indoor light use, it may even exceed WiFi as the primary factor.
  
  - *Tertiary Factors: CPU and Speaker*
    Their impact varies by scenario. In light to moderate use, the speaker often carries more weight; in heavy gaming, CPU usage and power consumption increase sharply.
  
  - *Minor Factor: GPS*
    In most scenarios, GPS accounts for only a few percent of total energy. Its relative impact is highest ($17\%$) during standby when the screen and speakers are off.

]

= Sensitivity Analysis: Task 3

We relax the initial assumptions regarding constant voltage and constant effective capacity to analyze the model's sensitivity to voltage and temperature.

== Sensitivity to Voltage

In reality, battery output voltage is not constant but a variable dependent on SOC. The Open Circuit Voltage (OCV) of lithium-ion batteries exhibits significant non-linear characteristics relative to the State of Charge (SOC): potential changes are steep in low and high SOC regions, while remaining relatively flat but with noticeable curvature in the mid-range. A model combining double exponential and quadratic terms effectively captures these features @en11092408 :

#mitex(`V\left( SOC \right) =A_1e^{B_1SOC}+A_2e^{B_2SOC}+A_3SOC^2`)

Using experimental data from *CALCE Battery Data* and non-linear least squares regression, we determined the parameters:

#figure(
  table(
    columns: (10%, 10%, 10%, 10%, 10%),
    table.header([$A_1$], [$B_1$], [$A_2$], [$B_2$], [$A_3$]),
    [1.56], [1.45], [1.76], [-0.54], [-3.44],
  ),
  caption: [OCV-SOC model parameters],
)

After obtaining the specific OCV–SOC relationship, we fitted it into a curve and compared it with the curve derived from real experimental data:

#figure(
  image("figures/61.svg", width: 100%),
  caption: [25°C OCV-SOC Relationship],
)<img61>


As shown, the expression fits the real data closely across most regions. The fluctuations in OCV data at low SOC levels primarily stem from the battery's inherent behavior in a deep discharge state, as well as structural measurement perturbations caused by the polarization process not fully dissipating during the rest period. Such phenomena are common in OCV–SOC characteristic testing and are typically regarded as typical testing features of the low SOC region rather than experimental anomalies.

Introducing voltage perturbations into the heavy-use scenario for sensitivity analysis yielded the comparison in @img62.

#figure(
  image("figures/62.svg", width: 100%),
  caption: [Voltage sensitivity analysis],
)<img62>

As shown in @img62, predicted TTE differs minimally between constant and variable voltage cases. This confirms that the model is insensitive to voltage parameters, justifying the earlier simplification.

== Sensitivity to Temperature

The effective capacity of mobile phone batteries is closely related to temperature, and changes in temperature will further affect the prediction results of the model. The van't Hoff-Arrhenius relationship gives the differential form of the rate change with temperature, which is widely used in electrochemistry to characterize the temperature response behavior of thermal activation parameters:

#mitex(
  `\frac{d\ln \delta}{dT}=\frac{E_a}{k_BT^2}\ \ \ \ \Rightarrow \ \ \ \ \frac{d\delta}{\delta}=\frac{E_a}{k_BT^2}dT`,
)

In the above equation, $delta$ is the diffusion coefficient, $E_a$ is the activation energy, and $k_B$ is the Boltzmann constant. Considering that the activation energy in actual batteries varies non-linearly with temperature, a quadratic term is used to correct it, namely:

#mitex(`E_a\left( T \right) =\overline{E_a}+m\left( T-T_0 \right) ^2`)

Where $overline(E_a)$ is the reference activation energy and $m$ is the temperature sensitivity coefficient. Integrating the above equation over the interval $\[T_0,T\]$, we get:

#mitex(
  `\ln \frac{\delta \left( T \right)}{\delta \left( T_0 \right)}=\int_{T_0}^T{\frac{\overline{E_a}+m\left( T-T_0 \right) ^2}{k_BT^2}}dT`,
)

Literature @batteries11120439 gives the normalized relationship between effective capacity and temperature influence factor in temperature sensitivity modeling:


#mitex(
  `\frac{\delta \left( T \right)}{\delta \left( T_0 \right)}=\frac{C_{eff}\left( T \right)}{C_{eff}\left( T_0 \right)}`,
)

Substituting this equation into the previous integral yields the final expression for the effective capacity of the battery:

#text(size: 0.92em)[#mitex(
  `C_{eff}\left( T \right) =C_{eff}\left( T_0 \right) \exp \left\{ -\frac{\overline{E_a}}{k_B}\left( \frac{1}{T}-\frac{1}{T_0} \right) +\frac{m}{k_B}\left( T-T_0-2T_0\ln \frac{T}{T_0}-T_{0}^{2}\left( \frac{1}{T}-\frac{1}{T_0} \right) \right) \right\}`,
)]

Using 22°C as the reference, we analyzed standby TTE at different temperatures (@img63).

#figure(
  image("figures/63.svg", width: 100%),
  caption: [Temperature sensitivity analysis],
)<img63>

TTE increases with higher temperatures and decreases with lower temperatures, with the magnitude of change intensifying as the temperature deviation grows. This demonstrates high sensitivity to temperature.

== Sensitivity to Equivalent Cycle Count

As the number of equivalent cycles increases, the battery capacity progressively decreases @Pinson_2013. To quantify the relationship between capacity and the number of cycles, we introduce a capacity fade factor $S=beta sqrt(N)$, representing the ratio of capacity loss to the initial capacity:

#mitex(`C_{eff}\left( N \right) =C\left( 1-\beta \sqrt{N} \right)`)

Sensitivity analysis in the standby scenario (@img64) shows that TTE decreases as the cycle count increases, though the rate of decrease slows over time. The model is highly sensitive to cycle counts.

#figure(
  image("figures/64.svg", width: 100%),
  caption: [Cycle count sensitivity analysis],
)<img64>

The image shows that as the number of equivalent cycles continues to increase, the battery depletion time continues to decrease, and the magnitude of the reduction continues to decrease as the number of uses increases. Overall, the prediction results are highly sensitive to the number of equivalent cycles.

== Sensitivity to Usage Patterns

To investigate how fluctuations in user behavior and variations in power consumption distribution affect prediction results, we employ Monte Carlo simulations to evaluate diverse usage patterns. Using the standard deviation as a benchmark, we generated a prediction range covering $95\%$ of the simulated variations:

#figure(
  image("figures/65.svg", width: 100%),
  caption: [Usage pattern sensitivity analysis],
)<img65>

The black line represents the mean predicted value, with the shaded regions expanding as confidence intervals widen. The maximum discrepancy in results reaches $100 m i n$, indicating substantial variation. Consequently, the model is highly sensitive to usage patterns.

= Strategies and Extended Optimization: Task 4

== User Behavior Recommendations

Based on power consumption analysis, we offer the following strategies to extend battery life:

+ *Switch Network Modes:* Use WiFi instead of cellular data whenever possible, as cellular power consumption is significantly higher.
+ *Lower Screen Brightness:* Adjust brightness or use dark mode to reduce the impact of the second largest power consumer.
+ *Manage GPS and Background Tasks:* Disable GPS and limit background processes when not in use to save additional energy.

== Multi-Objective Power Strategy Optimization Model

In the process of users using mobile phones, the specific power consumption of each component and how the system allocates energy to them are key considerations when formulating energy-saving strategies. When saving power, reducing the screen refresh rate can reduce energy consumption, but it may affect the user's visual experience; similarly, reducing cellular network frequency switching can effectively reduce the power consumption of the communication module, but it may lead to a decrease in data transmission rate @8930492. Therefore, we need to establish a *multi-objective strategy optimization model* to determine the optimal allocation of system power saving under the constraints of screen and network power consumption.

In the process of strategy optimization, we mainly consider optimizing the following three objectives:

+ *Minimize average power consumption*
  
  We take $#mitex(`t_{end}`)$ as the end time for calculating average power consumption, and require the average power consumption to be as small as possible:
  
  #mitex(`P_{avg}\left( t_{end} \right) =\frac{1}{t_{end}}\int_0^{t_{end}}{P_{total}\left( t \right) dt}`)

+ *Maximize network experience*
  
  The network module is usually one of the main power-consuming components in a smartphone, so it is particularly important to maintain basic network experience while optimizing network power consumption. Therefore, we introduce a weakening factor $#mitex(`\omega _{net}\left( t \right) `)$ to represent the degree of inhibition of network power consumption, and define $#mitex(`Q_{net}(t)`)$ as the network experience factor:
  
  #mitex(`Q_{net}\left( t \right) =1-\omega _{net}\left( t \right) ,\ \ \omega _{net}\left( t \right) \in \left[ \omega _{\min\text{,}}\omega _{\max} \right]`)

+ *Maximize display experience*
  
  The screen refresh rate has a direct impact on display fluency and affects the user's screen display experience. Therefore, the refresh rate $#mitex(`r\left( t \right) \in \left[ r_{\min},r_{\max} \right] `)$ is introduced and normalized to construct the display experience index:
  
  #mitex(`Q_{disp}\left( t \right) =\frac{r\left( t \right) -r_{\min}}{r_{\max}-r_{\min}}`)

Combining the three optimization objectives, the *multi-objective optimization model* is as follows:

#mitex(
  `\begin{aligned}
\min_{\omega_{net}(t),\, r(t)} \quad
& \mathbf{F}(t)
= \bigl(
P_{avg}(t_{end}),
- Q_{net}(t),
- Q_{disp}(t)
\bigr) \\
s.t. \quad
& \left\{
\begin{aligned}
& \omega_{\min} \le \omega_{net}(t) \le \omega_{\max} \\
& r_{\min} \le r(t) \le r_{\max} \\
& \frac{d\,SOC(t)}{dt}
= -\frac{P_{total}(t)}
{C_{eff}(T,\mathrm{N})\, V_{nom}} 
\end{aligned}
\right.
\end{aligned}`,
)

To characterize the trade-off relationship between feasible solutions, we use code to continuously screen them and obtain the *optimal compromise set* between the three optimization objectives, i.e., the Pareto front:

#figure(
  image("figures/71.svg", width: 91%),
  caption: [Pareto Front],
)<img71>

From the Pareto front, we can see that there is a significant trade-off relationship between the three optimization objectives: when the energy saving effect is improved, the network experience and display experience decrease; while in the region where the experience index is maintained at a high level, the average power consumption increases accordingly. The Pareto front clearly shows the optimal set of trade-offs, providing a reference for strategy selection.

To obtain a unique and executable optimal solution, we convert the other two objectives into constraints, thus transforming the problem into a *single-objective optimization model*:

#mitex(
  `\begin{aligned}
\min_{\omega_{net}(t),\, r(t)} \quad
& \mathbf{G}(t)
= P_{avg}(t_{end}) \\
s.t. \quad
& \left\{
\begin{aligned}
& Q_{net}(t) \ge 0.7\\
& Q_{disp}(t) \ge 0.7\\
& \omega_{\min} \le \omega_{net}(t) \le \omega_{\max}\\
& r_{\min} \le r(t) \le r_{\max} \\
& \frac{d\,SOC(t)}{dt}
= -\frac{P_{total}(t)}
{C_{eff}(T,\mathrm{N})\, V_{nom}} 
\end{aligned}
\right.
\end{aligned}`,
)

We use the interior-point method to solve the constrained optimization problem. By introducing barrier functions, we embed the inequality constraints into the objective function, thereby transforming the original problem into an unconstrained problem that can be solved numerically. Subsequently, we obtain the SOC continuous time prediction results before and after optimization, as well as the power consumption factor ratio diagrams before and after optimization:

#figure(
  image("figures/72.svg", width: 100%),
  caption: [TTE prediction results before and after optimization],
)<img72>

#figure(
  image("figures/73.svg", width: 100%),
  caption: [Power consumption factor ratio diagrams before and after optimization],
)<img73>

From the images, we can see that the optimized TTE has increased significantly. In the power consumption allocation optimization, the proportion of power consumption by the network and screen has decreased. By reducing these two main power consumption factors, the total power consumption has been reduced, achieving the goal of system energy saving optimization.

== Model Extension

+ *Battery Aging*
  
  Lithium-ion batteries undergo capacity degradation during long-term use, which corresponds to the equivalent cycle numbers mentioned in our sensitivity analysis. As the equivalent cycle numbers increase and the battery ages, the TTE continuously decreases.

+ *Other Portable Devices*
  
  We extend the model to smart bands. The power consumption modules of smart bands mainly include: display, sensing, communication, and processing modules, with processing methods similar to those of mobile phones. The corresponding modules in the smartphone model are adapted as follows:
  
  #[#set list(marker: [◆])
    
    - *Display Module:* The power consumption model is highly consistent with that of the smartphone. Let the screen brightness factor be $b\(t\)$ and the content factor be $c\(t\)$. Then the screen power consumption is:
      
      #text(size: 0.9em)[#mitex(
        `P_{OLED}\left( t \right) =P_{off,band}+x_{on}\left( t \right) \left( P_{on,band}-P_{off,band}+k_{s,band}b_{band}\left( t \right) c_{band}\left( t \right) \right)`,
      )]
    
    - *Sensing Module:* The heart rate sensor of the smart band uses photoplethysmography (PPG) technology and operates in an intermittent sampling mode. Let $tau$ be the sampling period, its power consumption can be modeled as a periodic function:
      
      #mitex(
        `P_{sensor}\left( t \right) =\left\{ \begin{array}{l}
	P_{active},t\in \tau _{sample}\\
	P_{idle}\\
\end{array} \right.`,
      )
    
    - *Communication Module:* The smart band relies on BLE for data transmission, and its power consumption model is consistent with the WiFi module of the smartphone:
      
      #mitex(
        `P_{BLE}\left( t \right) =x_{BLE}\left( t \right) \left( P_{BLE,idle}+\varepsilon_{BLE}r_{BLE}\left( t \right) \right)`,
      )
    
    - *Processing Module:* The smart band uses a low-power MCU, and its power consumption model is analogous to the smartphone CPU, but with a more stable load:

      $ P_(m c u )\(t\)= P_(m c u \,i d l e )+ alpha C V^(2 )f $

    Combining these power consumption submodules with the basic battery power consumption model, we can obtain the *extended smart band model*:
    
    #mitex(
      `\left\{ \begin{array}{l}
	\frac{dSOC\left( t \right)}{dt}=-\frac{P_{total}\left( t \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}\\
	P_{total}\left( t \right) =P_{OLED}\left( t \right) +P_{sensor}\left( t \right) +P_{BLE}\left( t \right) +P_{mcu}\left( t \right)\\
\end{array} \right.`,
    )
  
  ]

= Model Advantages and Disadvantages Analysis

#[#set list(marker: [◆])
  
  - *Advantages:*
    
    *Modular structure with strong scalability:* This paper models submodules such as screen, WiFi, LTE, CPU, GPS, speaker, and background tasks in the form of independent power terms, giving the total power consumption a clear decomposition structure. This modular design not only facilitates the extension or correction of a single submodule but also enhances the model's scalability.
    
    *Sensitivity analysis enhances model credibility:* Through sensitivity analysis of output voltage, temperature, and capacity degradation, this paper verifies the rationality of the voltage simplification assumption and demonstrates the significant impact of temperature and aging on effective capacity, thereby enhancing the model's rigor and credibility.
  
  - *Disadvantages:*
    
    *Limited individual adaptability due to averaged parameters:* Some parameters in the model are derived from literature statistics. While this enhances the model's universality, it reduces the accuracy of fitting for specific users and devices.
    
    *Incomplete modeling of battery electrochemical nonlinearity:* Although the nonlinear relationship between OCV and SOC is considered in the sensitivity analysis, complex factors such as polarization and battery internal resistance changes are ignored. This may lead to certain errors in extreme usage scenarios.

]

= Executive-Style Summary

This study analyzes the power consumption patterns of smartphones in different scenarios using a continuous-time battery model and identifies key factors affecting battery life. The results show that:

- Cellular network is the primary source of power consumption outdoors, accounting for 45%–60% of the total energy consumption. Power consumption increases more rapidly in weak signal areas.

- Screen brightness and content brightness are the second-largest sources of power consumption. Dark mode and reduced brightness can significantly extend battery life.

- CPU and speaker power consumption increase significantly during heavy usage. Gaming and audio playback will noticeably shorten battery life.

- Temperature and battery aging reduce effective capacity, and low-temperature environments and long-term use will shorten battery life.

#h(0em) Based on the model results, we recommend that users:

+ Prioritize using WiFi and reduce heavy usage in weak signal areas

+ Lower screen brightness and use dark mode

+ Avoid prolonged gaming or audio playback

+ Turn off unnecessary background refresh and location permissions

These behaviors can significantly extend battery life without affecting the user experience.

#bibliography("references.bib")
