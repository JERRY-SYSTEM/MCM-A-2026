#import "./mcm-scaffold/0.2.0/lib.typ": *
#import "@preview/mitex:0.2.6": *

#show: mcm.with(
  title: "A Simple Example for MCM/ICM Typst Template",
  problem-chosen: "A",
  team-control-number: "260xxxx",
  year: "2026",
  summary: [
    This study focused on the sex ratio adjustment mechanism of sea lamprey driven by resource availability, constructing a multi-level ecological dynamics model to systematically explore the impact of this mechanism on the population itself and the ecosystem in which it resides. The research content is divided into four tasks, corresponding to the four core issues in the title:

    For Task1, we explored the impact of sex ratio adjustment on a broader ecosystem by refining the environment into a resource pool, host fish, and predator, and constructing a *coupled ecological model* that includes the resource pool, host fish, sea lamprey population (juvenile and adult), and predator. We then used the *Euler method* to perform numerical simulation and compared the ecological response under variable and fixed sex ratio strategies. The results showed that the variable sex ratio strategy significantly reduced the amplitude of resource fluctuations, the risk of host fish extinction, and the probability of predator population collapse, thereby enhancing the stability and resilience of the entire ecosystem.

    For Task2, we analyzed the advantages and disadvantages of sex ratio adjustment for the sea lamprey population by combining the growth factors of sea lamprey discussed in task one, constructing a *female and male adult population dynamic adjustment model*, and analyzing the impact of sex ratio changes on the mean, minimum, birth rate, and volatility of population size. The results show that the sex ratio adjustment mechanism increases the male ratio when resources are scarce, helping to reduce energy consumption; it increases the female ratio when resources are abundant, enhancing reproductive efficiency. This mechanism enhances the population's adaptability to environmental fluctuations but may lead to excessive resource consumption or reduced reproductive efficiency in delayed or extreme environments.

    For Task3, we introduced the *coefficient of variation* (CV) as a quantification indicator of ecosystem stability, and compared the system's volatility under the two strategies through multiple Monte Carlo simulations and perturbation analysis. The results show that the CV median under the variable sex ratio strategy is lower and the distribution is more concentrated, indicating a more stable system; while the fixed sex ratio strategy has greater volatility and higher ecological collapse risk.

    For Task4, we introduced the *invasion index* ($g_(i n v)$) to measure the growth potential of other parasitic organisms and conducted parameter space exploration through *Monte Carlo sampling simulation*. The results show that the probability of successful invasion of parasites under the variable sex ratio strategy is slightly higher than that of the fixed strategy, indicating that this mechanism may provide a more favorable ecological window for other parasitic organisms, with potential ecological chain effects.
  ],
  keywords: [Ecological dynamic adjustment model; Displayed Euler method; Female and male adult population dynamic adjustment model; Coefficient of variation; Invasion index; Monte Carlo sampling simulation],
  magic-leading: 0.6em,
)

= Introduction

== Background

In nature, many animal populations tend to have a sex ratio of 1:1, which is usually considered a result of sexual selection and evolutionary stable strategy. However, some species exhibit adaptive regulatory ability to sex ratio, able to dynamically adjust the gender distribution of offspring according to environmental conditions, optimizing the survival and reproductive efficiency of the population. Sea lamprey (Sea Lamprey) is a typical example, where sex differentiation is influenced by growth rate in the juvenile stage, and growth rate is closely related to the availability of environmental resources. Studies show that in nutrient-rich waters, the male ratio of sea lamprey can reach as high as 78%; while in resource-scarce environments, the male ratio decreases to about 56%. This phenomenon suggests that sea lamprey may have the ability to regulate sex ratio according to environmental conditions, thus achieving the optimal population structure in different ecological environments.

Gender ratio changes not only affect individual reproductive strategies but may also have far-reaching impacts on entire ecosystems. For example, gender ratio shifts may alter population growth rates, predator-prey relationships, and parasite transmission paths, ultimately affecting ecosystem stability and diversity. Therefore, in-depth study of the relationship between resource availability and sex ratio will not only help understand the adaptation mechanism of sea lampreys, but also provide a theoretical basis for ecosystem management and species protection.

#figure(
  image("figures/11.png",width: 50%),
  caption: [The sea lamprey]
)

== Problem Restatement

we are exploring the ecological consequences of sea lamprey's ability to dynamically adjust its sex ratio based on resource availability. This phenomenon essentially represents a key adaptive strategy that converts environmental signals (resource abundance or scarcity) into population structure signals (sex ratio), which may trigger profound chain reaction at both the population and ecosystem levels. Our core task is to establish and analyze a dynamic mathematical model to quantitatively and deeply understand the intrinsic mechanism of this "resource-sex ratio-population dynamics" and how it interacts with other components of the ecosystem (such as hosts, competitors, predators, or parasites). Based on this understanding, we will explore the following core questions:

+ When sea lamprey populations can dynamically adjust their sex ratio based on resource availability, what ecological consequences will they have on broader ecosystems (such as the dynamics of sea lamprey food populations, parasite dynamic populations, etc.)?

+ For sea lamprey populations, what advantages and disadvantages does this ability bring?

+ How does the change in sex ratio affect ecosystem stability?

+ In an ecosystem where sea lamprey populations can dynamically adjust their sex ratio based on resource availability, will this ability bring benefits to other members of the ecosystem (such as parasites)?

== Our Work

#figure(
  image("figures/12.pdf",page: 1,width: 100%),
  caption: [Our Work]
)

Our approach can be briefly summarized as follows:

#[#set list(marker: [◆])

- For Task1: We built a complete ecological dynamic adjustment model to analyze the impact of gender ratio adjustment on ecosystems. We first divided the ecosystem into three key components: juvenile resource pool ($R$), host fish ($H$), and predator ($C$), and combined juvenile ($L$), male adult ($M$), and female adult ($F$) of sea lamprey in its life cycle to build a coupled dynamic system with six ecological chambers, finally analyzing the impact on ecological environment.

- For Task2: We built an adult population dynamic adjustment model, analyzing the advantages and disadvantages of gender ratio adjustment for sea lamprey populations. Based on task one, we further built an adult population dynamic adjustment model, integrating gender determination function, juvenile maturation function, and reproduction function into the same framework, quantitatively analyzing the impact of gender ratio change on sea lamprey population.

- For Task3: We introduced the coefficient of variation (CV) to evaluate ecosystem stability and performed Monte Carlo perturbation analysis. To quantitatively describe the stability of ecosystems under different strategies, we introduced the coefficient of variation CV as a dimensionless stability indicator and performed multiple perturbation simulations on resources, hosts, and sea lamprey populations.

- For Task4: We introduced the invasion index $g_(i n v)$, analyzing the impact of gender ratio adjustment on other parasites. To evaluate the potential impact of gender ratio adjustment on other parasites in the ecosystem, we built an invasion index model to measure the growth potential of invasive parasites. Finally, through Monte Carlo simulation and probability assessment analysis, we concluded that gender ratio adjustment may provide a more favorable ecological window for other parasites.

]

= Assumptions and Symbols

== Basic Assumptions and Reasons

#[#set list(marker: [◆])

- Assumption 1: The ecosystem remains closed during the study time scale, without considering the migration of invasive species.

  Explanation: The life cycle of sea lamprey has distinct migratory stages, but in this model, we focus on the local ecological dynamics within a single lake or river system. Considering the system as closed avoids introducing additional migration parameters, making the model more focused on the core mechanism of "resource—gender ratio—population dynamics".

- Assumption 2: The gender ratio of sea lamprey is determined solely by the resource level during the juvenile stage and follows a Logistic smooth response function.

  Explanation: Empirical studies indicate that the gender differentiation of sea lamprey is mainly influenced by the growth rate of juveniles, which is determined by resources. The Logistic function naturally characterizes the monotonic, progressive, and smooth changes of "low resources favor males, high resources favor females".

- Assumption 3: The time step $Delta t$ is small enough to ensure that the explicit Euler method can stably approach the true dynamics.

  Explanation: The explicit Euler method is sensitive to step size, but it can provide stable and controllable numerical solutions when the step size is small, making it suitable for simulating multi-equation coupled systems.

- Assumption 4: The resource input rate $s_R$ is constant, and the external supply of environmental resources is stable.

  Explanation: Bottom organic debris, microorganisms, and other resources are typically stable in the short term. Considering them as constant inputs can simplify the resource pool dynamics while still reflecting the compensatory mechanism after juvenile consumption.

- Assumption 5: All mortality rates (juveniles, males, females, hosts, predators) remain constant during the study time scale.

  Explanation: Mortality rates are influenced by environment, disease, predation, etc., but they are usually considered constant in medium to short-term simulations to reduce the number of parameters and maintain model identifiability.

]

== Symbols

#threee-line-background-table(
  columns: (15%, 60%),
  align: (center, center),
  headers: ([Symbol], [Explain]),
  bodies: (
    [$R$], [Available resources (for larval feeding)],
    [$H$], [Host fish population],
    [$L$], [Sea lamprey larvae population],
    [$C$], [Predator population],
    [$M$], [Adult male sea lampreys population],
    [$F$], [Adult female sea lampreys population],
    [$B$], [Number of larval lamprey hatchlings],
    [$s_R$], [Resource supply rate],
    [$μ$], [Mortality rate],
    [$P r e d_(t o t)$], [Predator consumption rate],
    [$C V$], [Coefficient of Variation],
    [$g_(i n v)$], [Invasion Rate],
    [$#mitex(`\overline{g_{inv}\left( T \right) }`)$], [Average Invasion Rate],
  ),
  caption: "Symbol Description",
) 

= Ecological Dynamic Adjustment Model: Task1

To further explore the impact of sea lamprey populations adjusting their sex ratio based on environmental changes on broader ecosystems, we divide the affected ecosystem into three key components: juvenile food sources (including bottom organic debris, microorganisms, and edible particles in sediment), adult sea lamprey populations (large fish hosts), and predator populations (predators of sea lamprey). To make this impact more visual and specific, we construct a *dynamic adjustment model* for sea lamprey populations based on the principle of limited resources and consumer impact. Finally, through the discretization of differential equations and the use of explicit Euler approximation, we obtain the impact comparison graph of whether sea lamprey populations adjust their sex ratio, making the impact more intuitive and direct.

#figure(
  image("figures/31.svg",width: 80%),
  caption: [Model Construction Process Diagram]
)<img31>

== Sea Lamprey Population Dynamic Adjustment

Since the sex ratio of sea lamprey populations changes with environmental changes will directly affect the number of the next generation of sea lamprey populations, further affecting the juvenile food resources of sea lamprey in the ecosystem, adult sea lamprey hosts, and predators of sea lamprey, we first construct a dynamic adjustment model for sea lamprey populations based on the principle of limited resources and consumer impact.

=== Gender Determination Function: Resource-Driven Sex Ratio

This function describes how the available resources ($R$) affect the male ratio ($P_m$) in the population. In this section, we need to describe the response relationship between environmental resources and sex ratio changes. This response typically exhibits the following features in biology:

+ *Monotonicity:* As resources increase, the male ratio generally decreases.

+ *Asymptotic behavior:* At the ends of very low and very high resources, the sex ratio does not infinitely increase or decrease but instead converges to a stable upper and lower bound. In this study, the upper bound is 0.78, and the lower bound is 0.56.

+ *Smooth transition:* Gender determination does not abruptly change at a threshold but rather exists with individual differences and environmental random perturbations, resulting in a continuous and differentiable smooth transition of the sex ratio at the population level as resources change.

Based on these characteristics, this study uses the Logistic (S-type) function to fit the male ratio:

#mitex(`P_m\left( R \right) =\lambda +\frac{\mu}{1+e^{k\left[ g\left( R \right) -g_0 \right]}}`)

#mitex(`g\left( R \right) =\frac{R}{K_g+R}`)

This equation shows that $R$ represents the amount of available food resources; $g\(R\)$ is the growth indicator driven by resources@wang2025resource @smith2023ecology, compressing and mapping the resource $R$ to the interval [0,1]; $k$ is the sensitivity parameter, measuring the rate at which the male ratio $P_m$ changes with the growth indicator $g\(R\)$; the parameter $g_0$ is the true inflection point of the gender ratio logistic function, corresponding to the critical threshold of juvenile growth. When $g\(R\)= g_0$, the male ratio is located at the midpoint of $P_min$ and $P_max$. We solve the two unknown parameters of this equation group using the maximum male ratio ($P_max=0.78$) and minimum ratio ($P_min=0.56$) of the sea lamprey population:

#mitex(`let\ R=0,then\ P_m\left( 0 \right) \approx \lambda +\mu`)

#mitex(`let\ R=+\infty ,then\ P_m\left( +\infty \right) \approx \lambda`)

#mitex(`\left\{ \begin{array}{l}
	\lambda +\mu =P_{\max}\\
	\lambda =P_{\min}\\
\end{array} \right. \ \Rightarrow \ \left\{ \begin{array}{l}
	\lambda =P_{\min}\\
	\mu =P_{\max}-P_{\min}\\
\end{array} \right.`)

Finally, we obtained the *gender determination function* of sea lamprey@rspb20160126:

#mitex(`P_m\left( R \right) =\lambda +\frac{\mu}{1+e^{k\left( g\left( R \right) -g_0 \right)}}\ ,\ g\left( R \right) =\frac{R}{K_g+R}`)

=== Juvenile Conversion Function: Resource-Dependent Maturity Rate

We let$sigma\(R\)$as the juvenile conversion rate, representing the rate at which juvenile lampreys convert to adults per unit time at resource level$R$. $sigma_max$represents the maximum conversion rate, indicating the physiological upper limit when resources are extremely abundant. $K_sigma$represents the conversion half-saturation constant, defined when$R=K_sigma$:

#mitex(`\sigma \left( R \right) =\frac{1}{2}\sigma _{\max}`)

Since juvenile lampreys will show a significant increase in conversion rate when resources are slightly more abundant, and the conversion rate will approach saturation as resources become more abundant, we can use the Monod function to fit the model and finally obtain the juvenile conversion function of sea lamprey:

#mitex(`\sigma(R)=\sigma_{\max}\frac{R}{K_{\sigma}+R}`)

=== Reproduction Function: Birth Rate under Sex and Host Limitations

This function describes how the number of males ($M$), females ($F$), and hosts ($H$) determine the population birth rate ($B$) together. Its construction is based on the "series of multiple restrictions" idea. The reproduction function is mainly affected by the following factors:

+ *Female Limitation:* Females are the "production unit" of reproduction, contributing as a linear term $F$.

+ *Male Limitation:* We define $h_m$ as the half-saturation constant, representing the number of males required to achieve a 50% fertilization probability. Since insufficient males limit reproduction, and excess males result in saturation, we use the Monod function to describe the male limitation model:

  #mitex(`limit=\frac{M}{M+h_m}`)

+ *Host Limitation:* When hosts are insufficient, adults are unable to reproduce; when hosts are abundant, reproduction reaches its maximum. This also satisfies the saturation model. We define $K_b$ as the half-saturation constant (the host number when fertilization reaches 50%), and the final host dependency factor is:

  #mitex(`f_H\left( H \right) =\frac{H}{K_b+H}`)

We introduce the maximum reproduction coefficient $b_0$, representing the maximum reproductive yield per female under ideal conditions. Combining the above three factors, we finally obtain the reproduction function of sea lamprey@Shyu2018:

#mitex(`B(M,F,H)=b_0\underbrace{\frac{H}{K_b+H}}_{\text{Energy limitation}}\cdot
\underbrace{F}_{\text{Female contribution}}\cdot
\underbrace{\frac{M}{M+h_m}}_{\text{Mate limition}}
`)

=== Larval Stage Dynamics

The larval stage is the longest and most sensitive stage of sea lamprey's life cycle, and its population changes depend on three key processes:

+ *Larval input:* The number of larval inputs is the same as the reproduction function $B\(M\,F\,H\)$ proposed above.

+ *Natural larval death:* Let $mu_L$ be the constant larval mortality rate, then the natural larval death factor is $mu_L L$

+ *Larval development to adult:*

  Combining the juvenile conversion function, we obtain the conversion factor from larval to adult: $-sigma R L$

Combining the above three factors, we finally obtain the larval stage dynamics equation:

#mitex(`L_{t+\Delta t}=L_t+\Delta t\Big(B(M_t,F_t,H_t)-\mu_L L_t-\sigma(R_{t+\Delta t})L_t\Big)`)

=== Dynamics of Male and Female Adults

The adult dynamics equation is mainly affected by the following three factors:

+ *Larval input:*

  The ratio of male and female larvae is $P_m \(R_(t+Delta t)\)$ and $1-P_m \(R_(t+Delta t)\)$ respectively.

+ *Natural mortality:*

  Let the natural mortality rates of males and females be $mu_M$ and $mu_F$ respectively.

+ *Predation:*

  Let the total population of sea lamprey be $A=M+F$; $beta$ is the predation efficiency; $K_(P C)$ is the half-saturation constant. Considering the saturation effect of predation, we use the Holling II type functional response, and combine the gender ratio of sea lamprey population to finally obtain the predation rate of male and female adults:

#mitex(`Pred_{tot}=\frac{\beta CA}{K_{PC}+A}`)
#mitex(`Pred_M=Pred_{tot}\frac{M}{A},\ Pred_F=Pred_{tot}\frac{F}{A}`)

Combining the above three factors, we finally obtain the dynamic equations for male and female adults:

#mitex(`M_{t+\Delta t}=M_t+\Delta t\Big(p_m(R_{t+\Delta t})\sigma(R_{t+\Delta t})L_t-\mu_M M_t-\text{Pred}_M\Big)`)

#mitex(`F_{t+\Delta t}=F_t+\Delta t\Big((1-p_m(R_{t+\Delta t}))\sigma(R_{t+\Delta t})L_t-\mu_F F_t-\text{Pred}_F\Big)`)

== Food Resource Regulation of Sea Lamprey Larvae

=== Model Framework

The food resources$R$ of sea lamprey larvae include organic debris, microorganisms, and edible particles in sediments, etc. These resources are regulated by a series of factors, including external quantitative input, natural resource loss, and negative growth effects caused by sea lamprey larvae feeding. Based on this understanding, we established the continuous dynamic equation for resource$R$:

#mitex(`\frac{dR}{dt}=s_R-d_RR-c_L\frac{R}{K_R+R}L`)

This dynamic equation describes the changes in the food resource pool$R\(t\)$ available to sea lamprey larvae over time, with only three sources of change:

+ *Resource supplementation:* $s_R$

  $s_R$ is the rate of external input or natural resource production, such as organic debris input from sediments, microorganism generation, upstream input, etc. $s_R$ is a constant, meaning we assume a stable resource influx per unit time.

+ *Natural resource loss:* $-d_R R$

  $d_R$ is the natural resource decay rate, describing the speed of natural resource loss. Natural resource loss is caused by resource decomposition, settling, being consumed by other organisms, erosion, etc. The total loss is proportional to the resource amount, the more natural resources there are, the more that can be decomposed or lost.

+ *Larval consumption:* $#mitex(`-c_L\frac{R}{K_R+R}L`)$

  $L$ is the total number of larval sea lamprey, and the more larval sea lamprey there are, the greater the total resource consumption. $c_L$ is the maximum food consumption rate per larval sea lamprey, and when the resources are very abundant ($R arrow.r oo$), the maximum consumption rate per larval sea lamprey is $c_L$, so the maximum total consumption is $c_L L$. And $#mitex(`{R}/{\left( K_R+R \right)}`)$ is the resource consumption saturation factor, when the resources are more, the consumption of each larval sea lamprey approaches the upper limit, tending to saturation. @rspb20170262

=== Analysis of Food Resource Model

In the process of model solving, we use the explicit Euler method to iterate, set the initial conditions, and calculate the numerical solutions of subsequent points step by step, converting the natural resource growth rate differential equation in the basic framework of the model into a discrete problem, we finally obtained the following *larval sea lamprey food resource dynamic regulation model*@zhang_wang_twosex_model:

#mitex(`R_{t+\Delta t}=R_t+\Delta t\Big(s_R-d_R R_t-\underbrace{c_L \frac{R_t}{K_R+R_t}L_t}_{\text{Larval feeding}}\Big)`)

Finally, we consider the impact of sea lamprey population adjusting gender ratio on larval total number, establish the relationship between the two, and obtain the comparison chart of the impact of sea lamprey population adjusting gender ratio on sea lamprey food resources:

#figure(
  image("figures/32.svg",width: 80%),
  caption: [Food resource dynamic regulation chart]
)<img32>

Through the analysis of the figure, we can infer that when the gender ratio of the sea lamprey population adjusts or fixes to 1:1, the food resources of the larval sea lamprey will change periodically with time. However, when the gender ratio of the sea lamprey population is fixed at 1:1, the amplitude of the resource quantity fluctuation is greater, indicating that the resource quantity in this situation is more unstable and easily affected by other factors such as the environment.

== Adult Sea Lamprey Host Dynamic Regulation

=== Model Basic Framework

Adult lampreys are parasitic organisms that live on some large fish and suck body fluids to survive. As a result, changes in the gender ratio of the sea lamprey population will also cause changes in the number of their hosts. Therefore, we combined the natural growth and death of these large fish with the damage caused by sea lamprey parasitism to establish the continuous dynamic equation for host H:

#mitex(`\frac{dH}{dt}=r_HH\left( 1-\frac{H}{K_H} \right) -\alpha \left( M+F \right) \frac{H}{K_{PH}+H}`)

This equation describes the changes in the number of host fish over time, which mainly depends on the following three factors:

+ *Host fish natural growth:*

  We let $r_H$ be the intrinsic growth rate of the host fish, representing the net growth ability per unit time when resources are abundant, density is very low, and there is no sea lamprey parasitic pressure. $H$ is the total number of host fish. Therefore, the natural growth of the host fish is $r_H H$.

+ *Environmental capacity limit:*

  We let $K_H$ be the environmental capacity of the host fish, representing the upper limit of the environment that the host fish can maintain long-term when there is no parasitic pressure from sea lamprey. By introducing a density-limiting factor (when the number is close to the environmental capacity, the growth is restricted), we obtained the true growth rate of the host fish $z$:

  #mitex(`z=r_H\left( 1-\frac{H}{K_H} \right)`)

+ *Adult sea lamprey damage:*

  We let $alpha$ be the maximum damage rate of sea lamprey to host fish, that is, when the host fish is close to saturation, the damage caused by one sea lamprey per unit time. $K_(P H)$ is the half-saturation constant of adult sea lamprey, combined with the Monod function, the parasitic intensity of sea lamprey is $#mitex(`{H}/{\left( K_{PH}+H \right)}`)$.$M$ and $F$ are the total number of adult male and female sea lamprey, respectively. By combining the maximum damage rate, the number of adult sea lamprey, and the parasitic intensity, we finally obtained the true damage rate of adult sea lamprey to host fish $i$:

#mitex(`i=\alpha \left( M+F \right) \frac{H}{K_{PH}+H}`)

=== Analysis of Host Fish Model

In the process of model solving, we use the explicit Euler method to iterate, set the initial conditions, and calculate the numerical solutions of subsequent points step by step, converting the natural resource growth rate differential equation in the basic framework of the model into a discrete problem, we finally obtained the following *adult sea lamprey host dynamic regulation model*:

#mitex(`H_{t+\Delta t}=H_t+\Delta t\Big(r_H H_t(1-\frac{H_t}{K_H})-\underbrace{\alpha(M_t+F_t)\frac{H_t}{K_{PH}+H_t}}_{\text{Parasitic damage}}\Big)
`)

Through the iteration method of the explicit Euler method, we use the function value and derivative information of the initial point set to calculate the numerical solutions of subsequent points step by step, and finally obtain the impact comparison chart of the gender ratio of the sea lamprey population on the host fish quantity:

#figure(
  image("figures/33.svg",width: 80%),
  caption: [Host fish quantity dynamic regulation graph]
)<img33>

Through the analysis of the figure, we can infer that when the gender ratio of the sea lamprey population adjusts or fixes to 1:1, the adult sea lamprey host fish quantity will change periodically with time. However, when the gender ratio of the sea lamprey population fixes to 1:1, the amplitude of the resource quantity fluctuation is greater, indicating that the resource quantity in this situation is more unstable and easily affected by other factors such as the environment.

== Predator Dynamic Regulation Model

The population change of the predator is determined by two core ecological processes, namely the energy acquisition and growth brought by the consumption of prey, and the natural death of the predator. Combining these two determining factors, we established a dynamic equation about the predator population $C\(t\)$, used to describe the regulatory mechanism of the food chain at the top on the sea lamprey population.

=== Consumption and Growth

#[#set list(marker: [◆])

- *Consumption rate*

  We let $T$ be the total hunting time of the predator. $a$ is the attack rate or discovery rate of the predator, which represents the number of times a predator encounters and attacks a prey within a unit time. $h$ is the handling time, which is the average time required for a predator to capture, subdue, eat, and return to hunting. $N$ is the population density of the prey. Let $E$ be the total number of prey captured by the predator within the total time $T$. Then the total handling time spent capturing these prey is $#mitex(`E\cdot h`)$; the remaining time used for hunting prey is $#mitex(`T-E\cdot h`)$; within the hunting time, the number of prey encountered by the predator is proportional to the hunting time, attack rate, and prey density, i.e., $#mitex(`a\cdot N\cdot \left( T-E\cdot h \right) `)$.$E$ is equal to the number of prey encountered by the predator since all the prey are finally captured. 

  #mitex(`E=a\cdot N\cdot \left( T-E\cdot h \right)`)

  #mitex(`E=\frac{aNT}{1+aNh}`)

  Dividing the total number of prey captured by the total time $T$ gives us the famous HollingII-type disk equation:

  #mitex(`f\left( N \right) =\frac{E}{T}=\frac{aN}{1+aNh}`)

  Based on this equation, we introduced the maximum consumption rate $beta=1\/h$(the theoretical maximum consumption rate of a single predator) and the half-saturation coefficient $K=1\/(a h)$(the prey density at which the consumption rate reaches $beta\/2$). With these two parameters, we can rewrite the classic model, finally substituting the sea lamprey population density $A$ and the total number of predators $C$ to obtain the final total consumption rate of predators $P r e d_(t o t)$:

  #mitex(`Pred_{tot}=\frac{\beta CA}{K_{PC}+A}`)

- *Consumption growth term*

  The predator does not convert all of its consumption into reproduction and survival. The effective energy conversion ratio is given by the ecological efficiency of nutrient conversion $e_C$:

  $ 0<e_C<1 $

  This parameter represents the proportion of consumption that can be converted into population growth of the predator (usually between 5% and 30%, depending on species metabolic efficiency). Therefore, the growth term $X$ due to consumption is:

  $ X=e_C dot P r e d_(t o t) $

  This term reflects the mechanism of energy transmission along the food chain from one trophic level to the next, making it a key term in the conversion of predator consumption energy into growth.

]

=== Natural death reduction

The number of predators decreases at a fixed rate $Y$ due to their own life history characteristics:

$ Y=mu_C dot C $

where $mu_C$ is the natural death rate of predators, representing decreases due to aging, disease, hunger, and environmental stress. The natural death rate determines the decline speed of the predator population when there is no food input, making it an important term in maintaining ecosystem stability.

=== Predator dynamic equation and analysis

Combining the growth of predators due to consumption and the reduction of natural death, we obtained the dynamic equation for the number of predators:

#mitex(`C_{t+\Delta t}=C_t+\Delta t\Big(e_C\text{Pred}_{\text{tot}}-\mu_C C_t\Big)`)

Through the explicit Euler method, we can obtain the graph of the impact of the ratio of sea lamprey population gender on the number of predators:

#figure(
  image("figures/34.svg",width: 80%),
  caption: [Predator quantity dynamic regulation graph]
)<img34>

Through the analysis of the figure, we can infer that when the gender ratio of the sea lamprey population adjusts or fixes to 1:1, the adult sea lamprey host fish quantity will change periodically with time. However, when the gender ratio of the sea lamprey population fixes to 1:1, the amplitude of the resource quantity fluctuation is greater, indicating that the resource quantity in this situation is more unstable and easily affected by other factors such as the environment.

= Gender dynamic regulation advantage and disadvantage: Task2

Based on the analysis of the first large model, we combined the reproductive function of the sea lamprey population, the maturity conversion function, and the gender determination function to build the *dynamic regulation model of female and male sea lamprey*:

#mitex(`F_{t+\Delta t}=F_t+\Delta t\Big((1-p_m(R_{t+\Delta t}))\sigma(R_{t+\Delta t})L_t-\mu_F F_t-\text{Pred}_F\Big)`)

#mitex(`M_{t+\Delta t}=M_t+\Delta t\Big(p_m(R_{t+\Delta t})\sigma(R_{t+\Delta t})L_t-\mu_M M_t-\text{Pred}_M\Big)`)

By using the explicit Euler method to solve these two curves, after multiple simulations, we obtained the curves of the mean value, minimum value, standard deviation, and birth rate of the sea lamprey population when the gender ratio of the sea lamprey population changes and fixes:

#figure(
  image("figures/41.svg",width: 100%),
  caption: [Gender ratio dynamic regulation graph]
)<img41>

Through the analysis of the figure, we can infer that when the gender ratio of the sea lamprey population changes and fixes, the mean value and minimum value of the sea lamprey population are larger, and the variance is smaller, and the birth rate is larger. Therefore, we can draw the conclusion that the gender dynamic regulation of sea lamprey for its own population brings advantages and disadvantages.

== Advantage analysis

+ In times of food scarcity, increasing the ratio of males (up to about 78%) can reduce the overall resource pressure caused by the high energy consumption required for female reproduction, helping the population maintain survival in adverse conditions.

+ In times of food abundance, increasing the ratio of females (male ratio can be reduced to about 56%) can significantly increase the number of offspring, maximizing the population growth potential and achieving rapid expansion.

+ Flexible gender ratios allow the population to quickly respond to environmental fluctuations, enhancing its adaptability to different survival conditions and improving its survival rate.

== Disadvantage analysis

+ When resources shift from abundance to scarcity, if the gender ratio adjustment lags behind, maintaining a higher ratio of females may lead to excessive resource consumption, exacerbating the population's survival pressure.

+ When the ratio of males is too high, there are relatively few females available for reproduction, which may reduce mating opportunities and lower reproductive efficiency, ultimately hindering population growth.

+ Facing sudden environmental changes, the physiological regulation mechanism of gender ratio adjustment has a time lag, and the population may suffer severe damage due to its inability to adjust in time.

= Ecosystem stability model: Task 3

To describe the impact of the adjustment of the sea lamprey population gender ratio on the stability of the entire ecosystem, we introduced the coefficient of variation CV (a dimensionless relative dispersion index) to express the stability of the ecosystem:

#mitex(`CV=\frac{\sigma}{\left| \mu \right|}`)

Where $mu$ is the mean of the sum of each ecological factor over $T$ time, expressed as:

#mitex(`\mu _T=\frac{1}{T}\int_0^T{x\left( t \right) dt}`)

$sigma$ is the standard deviation of the ecological factor function, expressed as:

#mitex(`\sigma _{T}^{2}=\frac{1}{T}\int_0^T{\left( x\left( t \right) -\mu _T \right) ^2}dt`)

#mitex(`\sigma _T=\sqrt{\sigma _{T}^{2}}`)

== Approximation of mean and standard deviation

#[#set list(marker: [◆])

- *Mean Approximation*

  Discretize each ecological factor function, and we can obtain the discrete expression of the mean value:

  #mitex(`\mu _T=\frac{1}{T}\sum_{i=1}^N{x\left( t_i \right)}\varDelta t`)

  If it is evenly spaced, it can be simplified to the average:

  #mitex(`\mu _T=\frac{1}{N}\sum_{i=1}^N{x_i}`)

- *Standard Deviation Approximation*

  Discretize each ecological factor function, and we can obtain the discrete expression of the standard deviation:

  #mitex(`\sigma _{T}^{2}=\frac{1}{T}\sum_{i=1}^N{\left( x_i-\mu _T \right) ^2}\varDelta t`)

  If it is evenly spaced:

  #mitex(`\sigma _{T}^{2}=\frac{1}{N}\sum_{i=1}^N{\left( x_i-\mu _T \right) ^2}`)

]

== CV calculation

To obtain the impact of the adjustment of the sea lamprey population gender ratio on the stability of the entire ecosystem, we added subtle perturbations to the parameters of the three ecological factors and performed multiple Monte Carlo simulations@helton1993comparison, finally obtaining the scatter plot of CV@mckay1979comparison.

#[#set list(marker: [◆])

- *Single Dimensional CV*

  For the time series $x_(r\,j)\(t\)$ of the $j$-th compartment in the $r$-th simulation:

  #mitex(`\mu _{r,j}=\frac{1}{N}\sum_{n=1}^N{x_{r,j,n}}`)

  #mitex(`\sigma _{r,j}=\sqrt{\frac{1}{N}\sum_{n=1}^N{\left( x_{r,j,n}-\mu _{r,j} \right) ^2}}`)

  #mitex(`CV_{r,j}=\frac{\sigma _{r,j}}{\left| \mu _{r,j} \right|}`)

- *Cross-Compartment Mean CV*

  For each simulation $r$, define the ecosystem time variability index@levin1974disturbance:

  #mitex(`CV_{r}^{eco}=\frac{1}{J}\sum_{j=1}^J{CV_{r,j}}`)

- *Cross-Compartment Mean CV*

  For each simulation $r$, define the ecosystem time variability index@levin1974disturbance:

  #mitex(`\overline{CV^{eco}}=\frac{1}{r}\sum_{r=1}^r{CV_{r}^{eco}}`)

]

== Analysis of stability image results

Through multiple simulations of the final value of CV and the plotting of the scatter points into a probability density curve@lande1993risks, we obtained the scatter plot and violin plot of CV:

#figure(
  image("figures/51.svg", width: 100%),
  caption: [CV scatter plot and violin plot]
)<img51>

Through analysis of the above, we can find:

#[#set list(marker: [◆])

- When the gender ratio changes with the environment, the median of the graph is lower. This means that in the typical case, the fluctuations are the smallest, and the ecosystem is more stable.

- When the gender ratio changes with the environment, the graph is more concentrated around the middle, and the variance is smaller. This indicates that the ecosystem is more stable in this case.

- When the gender ratio is fixed, the graph has longer tails above and below, indicating a higher probability of larger fluctuations, making the ecosystem more unstable.

]

*Comprehensive analysis:* The change of the sea lamprey population gender ratio with the environment makes the entire ecosystem more stable.

= Impact on parasites analysis: Task 4

== Invasion index

To measure the impact of the sea lamprey population gender ratio on other parasites in the ecosystem, we introduced the invasion index $g_(i n v)$, which represents the growth rate of parasites per individual. If the invasion index is greater than 0, the parasite population will increase; if the invasion index is less than 0, the parasite population will decrease.

Let $g_(i n v)(t)$ be the instantaneous invasion rate at time $t$, then the expression is as follows:

#mitex(`\frac{dC_t}{dt}=e_cPred_{tot}-\mu _cC_t=e_c\frac{C_t\beta A_t}{K_{PC}+A_t}-\mu _cC_t`)

#mitex(`g_{inv}\left( t \right) =\frac{1}{C_t}\frac{dC_t}{dt}=\frac{e_c\beta A_t}{K_{PC}+A_t}-\mu _C`)

Since we need to measure the impact of the sea lamprey population gender ratio change on the parasite population in the ecosystem, we introduced the time-averaged invasion index:

#mitex(`\overline{g_{inv}\left( T \right) }=\frac{1}{T}\int_0^T{\left( \frac{e_c\beta A_t}{K_{PC}+A_t}-\mu _c \right)}dt`)

Discretize it, we can get:

#mitex(`\overline{g_{inv}\left( T \right) }=\frac{1}{N}\sum_{k=1}^N{\left( \frac{e_c\beta A_{t_k}}{K_{PC}+A_{t_k}}-\mu _c \right)}\
`)

#mitex(`t_k=k\varDelta t\ ,\ T=N\varDelta t\ ,\ k\in \left\{ 1,2,...,N \right\}`)

== Monte Carlo sampling simulation

This problem involves a multi-variable coupled dynamic system of resources, hosts, sea lampreys, and parasites. The model contains multiple ecological parameters, such as the intensity of predation, conversion efficiency, mortality rate, and host growth and sea lamprey reproduction-related parameters. Due to significant differences in parameters across different waters, years, and ecological conditions, if only a group of "representative parameters" are used for simulation, the conclusions may depend on specific values and lack universality. Therefore, we adopt Monte Carlo sampling@stein1987large: generate a large number of parameter combinations within the reasonable range of each parameter, and repeatedly calculate the key indicators ($#mitex(`\overline{g_{inv}\left( T \right) }`)$). This not only allows us to compare the differences in variable and fixed gender ratio strategies in a single simulation, but also evaluates the frequency and stability of these differences in a wide parameter space, thus providing more reliable statistical evidence for the superiority of one strategy over another. Furthermore, to enhance the coverage of high-dimensional parameter space in a limited sample, we use Latin hypercube sampling (LHS) as the sampling scheme for Monte Carlo@iooss2008review, ensuring that each parameter range is scanned more evenly, thereby improving estimation efficiency and reducing the bias caused by "random clustering".

Through multiple simulations, we obtained the following simulation results:

#figure(
  image("figures/61.svg",width: 100%),
  caption: [Distribution of invasion index]
)

Through image analysis, we can find that when the gender ratio of sea lamprey changes with the environment, the probability of the average invasion index being greater than 0 is about 0.34; while when the gender ratio of sea lamprey is fixed, the probability of the average invasion index being greater than 0 is about 0.29. This shows that when the gender ratio of sea lamprey population can be adjusted, the parasite is more likely to invade, which is more beneficial to the parasite@sobol2001global. In addition, when the number of sea lamprey is not fixed, the distribution of the invasion index is further to the right. This means that the change strategy not only increases the possibility of invasion success, but may also produce a larger positive growth rate of parasites in some parameter combinations, i.e. the scenario where the invader "invades more aggressively" is more likely to occur.


= Model advantages and disadvantages

== Advantages

+ *Numerical implementation is clear and scalable:* By discretizing the coupled ecosystem differential equation group through the display Euler method and decomposing it into two modules: environment and biology, the system update is divided into two stages: first updating the environment ($R$,$H$), then updating the biology ($L$,$M$,$F$,$C$). This method fixes the causal order, making the logic clearer, and modular processing facilitates incremental extension and strategy comparison.

+ *Mechanism-driven, complete structure:* It covers the coupling of resources, hosts, sea lamprey (juveniles, adults), and predators. By incorporating resources $R$, host $H$, larvae $L$, male and female adults $M$, $F$, predators, and external enemies $C$ into the same dynamic framework, it can express the resource limitation from bottom to top and the predation regulation from top to bottom, structurally approaching a complete food chain coupling system.

+ *Key ecological processes adopt "saturation-type functional response", avoiding unrealistic infinite growth or infinite consumption:* Juvenile feeding, predator consumption of adult sea lamprey, and host damage from parasitism all adopt the Holling-II saturation model, which can reflect the ecological fact that resources and prey approach their limits, improving the stability and reasonableness of the model.

+ *Monte Carlo sampling enhances the robustness of conclusions:* Monte Carlo LHS global sampling makes the model conclusions independent of a single parameter set, this article provides more robust statistical evidence for the superiority of one strategy over another through indicator distribution visualization and threshold event probability quantification, making the conclusion universal. @saltelli2002making

== Disadvantages

+ *Parameters are complex and calibration is difficult: Uncertainty may dominate conclusions:*

  The model contains multiple growth rates, death rates, half-saturation constants, attack rates, conversion efficiencies, etc., and the conclusions may depend on the values of the parameters.

+ *Explicit Euler method is sensitive to step size, leading to numerical oscillations:*

  Explicit Euler is unstable for strong feedback systems; if the time step $Delta t$ is too large, it is more likely to cause ecosystem collapse.

+ *Lifecycle details are simplified:*

  This article uses years as the smallest unit and does not explicitly introduce reproductive season pulses, interannual climate fluctuations, etc., which may understate the periodicity and critical threshold behavior of real ecosystems.

#bibliography("references.bib")
