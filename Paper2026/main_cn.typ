#import "./mcm-scaffold/0.2.0/lib.typ": *
#import "@preview/mitex:0.2.6": *
#import "@preview/meander:0.4.0"
#import "@preview/cuti:0.4.0": *
#import meander: *

#show text: set text(
  font: (
    (name: "Times New Roman", covers: "latin-in-cjk"), // 西文字体
    "SimSun", // 中文字体
  ),
  lang: "zh",
)
#show: show-cn-fakebold
#show math.equation.where(block: true): set block(above: 0.8em, below: 0.8em)
#show figure.where(kind: image): set figure(gap: 0.5em)
#show bibliography: set par(spacing: 0.9em) 

#show: mcm.with(
  title: "Smartphone Battery Life Prediction and Optimization",
  problem-chosen: "A",
  team-control-number: "260xxxx",
  year: "2026",
  summary: [
  为刻画智能手机在真实使用条件下的电池荷电状态随时间的连续变化，并预测不同场景下的电量耗尽时间，本文围绕四项核心任务构建系统性的数学模型体系，并进行了求解、验证与应用分析。

  For Task 1,我们从能量守恒与电池荷电状态基本定义出发，建立了以为电池耗电微分方程为核心的SOC连续时间*最简模型*。随后对屏幕、WiFi、LTE 蜂窝网络、GPS与音频设备、CPU以及后台任务等模块分别构建*功耗子模型*，并将其与最简模型整合为最终的*SOC连续时间模型*。通过*前向欧拉法*对微分方程离散求解，获得了SOC 随时间的线性连续下降曲线与电量的耗尽时间。

  For Task 2,我们将模型应用于待机、轻度、中度与重度使用等典型场景，并区分室内 WiFi 与户外蜂窝网络两类环境。求解结果显示：SOC 随时间近似线性下降；户外蜂窝网络场景的 TTE 显著短于室内 WiFi 场景。为量化预测的不确定性，我们引入Standardized Deviation对CPU与蜂窝网络模块进行分析，发现前者模型表现优异，后者表现欠佳。与进一步的功耗分解表明：蜂窝网络（户外）或 WiFi（室内）是主导耗电因素，其次为屏幕；CPU 与扬声器在不同场景下交替成为第三大耗电源，而 GPS 的影响相对较小。

  For Task 3, 我们放宽“恒定电压”和“恒定有效容量”的假设，引入 *OCV–SOC 非线性电压模型*，并构建随温度与等效循环次数变化的*容量衰减模型*。结果显示:电压变化对 TTE 的影响极小，而温度与循环次数通过改变有效容量显著影响续航，模型对应容量变化高度敏感。此外，我们利用蒙特卡洛模拟刻画用户使用模式差异，结果表明不同使用习惯会导致显著的 TTE 波动，模型对使用模式同样敏感。

  For Task 4,基于功耗占比与敏感性结果，我们提出了一系列延长续航的用户策略；通过帕累托前沿指导策略选择，本文开发了多目标优化模型以最小化平均功耗，同时最大化网络和显示体验。通过将体验指标转换为约束条件并通过内点法解决由此产生的单目标问题，所提出的方法将智能手机的电池寿命延长了大约16分钟。接着，本文将该优化模型自然扩展至电池老化分析及智能手环的能耗预测。

  Finally，我们对总模型的优缺点进行了分析，并针对以上研究给出了一份执行摘要。
  ],
  keywords: [SOC连续时间模型; 前向欧拉法; OCV–SOC非线性模型; 电池容量变化模型; 内点法],
  magic-leading: 0.65em,
)

= Introduction

== Problem Background

#meander.reflow({
  placed(top + right, figure(
    image("figures/11.png", width: 45%),
    caption: [电池SOC变化示意图],
  ))
  container()
  content[
    #set par(justify: true)
    #h(2em) 智能手机高度普及的当下，其功能复杂性与使用频率不断提升，用户对电池续航能力的关注也随之增强。然而，智能手机的耗电行为具有显著的不确定性：不同使用场景下电量下降速度差异巨大，甚至在空闲状态下仍会持续耗电。这种不确定性源于屏幕亮度、处理器负载、网络连接、GPS、后台任务等多模块的动态变化，同时受环境温度与电池老化影响，使得同一设备在不同条件下表现出截然不同的耗电特征。
  ]
})

#h(2em) 传统基于离散时间或经验拟合的电池模型难以解释这些变化背后的机理，也无法准确预测电量耗尽时间。因此，有必要构建一个基于物理机制的连续时间模型，以刻画电池荷电状态（SOC）的动态变化，并在多种真实使用场景下实现对Time-to-Empty（TTE）的可靠预测，为能耗优化与电池管理提供理论支持。

== Restatement of the Problem


现代智能手机的电池续航表现难以预测，其SOC受屏幕、处理器、网络、后台任务及环境等多因素复杂影响。本题要求针对锂离子电池，构建一个基于物理或机理推理的连续时间数学模型，以描述真实使用条件下SOC的动态变化，并用于预测不同场景下的电量耗尽时间。

基于以上认知，我们的核心任务包括:

#[#set list(marker: [◆])

- *Task 1: *建立一个连续时间的电池SOC动态模型。从电池放电的最简描述开始，逐步纳入各类耗电影响因素，利用数据支持，最终构建出一个可统一表征各类耗电机制的完整放电过程模型。

- *Task 2: *利用模型预测不同初始电量水平和使用场景下的耗尽时间，将结果与合理预期相比较，分析关键驱动因素及模型表现。

- *Task 3: *检验模型在假设、参数及使用模式变化下的敏感性，评估其预测合理性与准确性，并分析模型在不同条件下的适用范围与局限性。

- *Task 4: *提炼延长续航的用户行为与策略，将研究发现转化为面向用户的实用建议。分析模型的可迁移性(电池老化降低有效容量)与扩展能力(推广至其他便携设备)。

]

== Our Work

#figure(
  image("figures/12.pdf", page: 1, width: 100%),
  caption: [Our Work],
)

对于任务一，我们构建了一个基于能量守恒的 SOC 连续时间最简模型，并为屏幕、WiFi、蜂窝网络、GPS/音频、CPU 与后台任务分别建立功耗子模型，最终整合为可解释性强的 SOC 连续时间总模型，并通过前向欧拉法实现数值求解。

对于任务二，我们将模型应用于待机、轻度、中度与重度使用等典型场景，并区分室内 WiFi 与户外蜂窝网络环境，得到不同条件下的耗尽时间预测。通过量化不确定性对模型结果优良进行分析，并利用功耗分解识别主要耗电驱动因素。

对于任务三，我们放宽电压与容量恒定假设，引入 OCV–SOC 非线性电压模型与温度/循环次数相关的容量变化模型，并使用蒙特卡罗模拟对使用模式进行分析，系统评估模型对电压、温度、电池老化与使用模式的敏感性，验证模型的稳健性。

对于任务四，我们基于功耗占比与敏感性结果提出用户节能策略，并构建兼顾功耗、网络体验与视觉体验的优化模型，同时展示模型在电池老化预测与可穿戴设备能耗建模中的可扩展性。

= Assumptions and Justifications

This paper is based on the establishment of the models under the following assumptions.

#[#set list(marker: [◆])

- *Assumption 1:*电池有效容量在短时间内保持恒定。

  *Justification:*温度变化与电池老化是属于缓慢变化的状态量，其变化时间尺度远大于 SOC 放电过程。

- *Assumption 2:*电池输出电压在放电过程中近似为常数(标称电压)。

  *Justification:*锂离子电池在主要工作区间内缓慢变化，其输出电压对SOC的影响较小，且远不及负载功耗变化所带来的影响。

- *Assumption 3:*各模块功耗相互独立，可直接相加得到总功耗。

  *Justification:*由于智能手机各硬件模块在电源结构上属于并联供电，模块间的电功率互相独立；同时主流能耗模型均采用功耗可加性假设并在实验中验证其误差极小，因此将总功耗表示为各模块功耗的线性叠加是合理的。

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

为构建智能手机电池的连续时间耗电模型，我们从电池核电状态定义出发，构建模型的基本框架。紧接着从能量守恒出发，把电池当成一个“被各种负载抽电”的储能罐，逐步考虑屏幕，WiFi，移动数据，GPS，处理器以及后台任务等耗电因素，得到最终的SOC连续时间模型。

#figure(
  image("figures/41.pdf", page: 1, width: 80%),
  caption: [总模型流程图]
)<img41>

== 最简模型构建

电池的核电状态($#mitex(`SOC(t)`)$)定义为当前剩余电量与电池总可用容量的比值，通常以百分比表示。用公式表达为:

#mitex(`SOC\left( t \right) =\frac{Q\left( t \right)}{C}`)

电池的实际有效容量($#mitex(`C_{eff}`)$)并非常数，它会随着温度 ($T$) 降低而减小，随着等效循环次数增加 ($N$) 而永久性衰减。因此，我们需要将分母中的标称容量$C$替换为与工况相关的有效容量$#mitex(`C_{eff}(T,N)`)$，并得到了更为精确的定义式:

#mitex(`SOC\left( t \right) =\frac{Q\left( t \right)}{C_{eff}\left( T,N \right)}`)

由于在当前时间尺度内，温度与等效循环次数均属于缓慢变化的状态量，其变化速率显著低于SOC的动态变化。因此我们将$#mitex(`C_{eff}(T,N)`)$视为常数。再对上式两边对时间求导，即可得到电池荷电状态变化率的表达式:

#mitex(`\frac{dSOC\left( t \right)}{dt}=\frac{1}{C_{eff}\left( T,N \right)}\cdot \frac{dQ\left( t \right)}{dt}`)

根据电学基本原理，电流$I\(t\)$是电荷量$Q\(t\)$对时间的导数，输出功率$P\(t\)$等于输出电流与输出电压$V\(t\)$的乘积。据此可得:

#mitex(
  `\frac{dQ\left( t \right)}{dt}=-I\left( t \right) ,\ \ \ \ \ \ P\left( t \right) =I\left( t \right) \cdot V\left( t \right)`,
)

将二者代入电池荷电状态变化率表达式，便可以得到:

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) \cdot V\left( t \right)}`)

由于锂离子电池在放电过程中，大部分容量对应的端电压变化非常平缓，近似稳定在一个“平台”区域。因此为方便计算，我们将电池输出电压近似为一个固定常数，即标称电压$#mitex(`V_{nom}`)$。利用标称电压替换输出电压，我们便得到了关于电池耗电的*基本模型框架*:

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}`)

== 屏幕功耗分析

=== 开关状态分析

考虑屏幕在“开”和“关”两种状态下的能耗差异。令$#mitex(`P_{screen}(t)`)$表示与屏幕状态相关的系统功耗，我们将其分解为屏幕关闭时的基线功耗($#mitex(`P_{off}`)$)以及屏幕点亮后相对关屏的附加功耗($#mitex(`\varDelta P_{on}\left( t \right) `)$)，并引入决策变量$#mitex(`x_{on}(t)`)$表示屏幕是否开启，得出屏幕功耗总表达式:

$ P_(s c r e e n)\(t\)=P_(o f f)+x_(o n)\(t\) dot Delta P_(o n)\(t\)\,quad x_(o n)\(t\)=cases(0\, quad #text[Screen Off], 1\, quad #text[Screen On] ) $

=== 亮屏增量分析

即使屏幕点亮但显示黑色像素，AMOLED显示驱动、时钟、扫描链路仍需工作，因此屏幕在点亮状态下仍需消耗相应功率。同时当屏幕显示更亮内容时，像素发光带来额外消耗。因此可以将亮屏增量进一步分解为:

#mitex(`\varDelta P_{on}\left( t \right) =\left( P_{on}-P_{off} \right) +P_{emit}\left( t \right)`)

其中$#mitex(`P_{on}`)$为屏幕点亮且显示黑屏时的功耗水平；$#mitex(`P_{on}-P_{off}`)$为从关屏到黑屏点亮的功率固定增量；$#mitex(`P_{emit}(t)`)$为像素发光引起的可变功耗。

=== 可变功耗分析

屏幕的可变功耗随亮度与内容的变化而变化。为衡量内容与亮度，我们引入亮度因子$b\(t\)$与内容因子$c\(t\)$。

#[#set list(marker: [◆])
  
  - *亮度因子:$b\(t\)$*
    
    定义$#mitex(`L(t)`)$为操作系统的全局亮度设定值，其范围为$\[L_min\,L_max\]$。我们对全局亮度设定值进行归一化处理，便得到了用来衡量全局亮度的无量纲亮度因子$b\(t\)$:
    
    $ b lr(\( t \)) = frac(L lr(\( t \)) - L_(min ), L_(max )- L_(min ))\, quad b\(t\) in lr(\[ 0 \,1 \]) $
    
    当$b(t)=0$时，表示亮度处于最低水平；而$b(t)=1$表示达到最大设定值。
  
  - *内容因子:$c\(t\)$*
    
    设屏幕在时刻$t$的显示帧由$N$个像素组成，像素索引为$#mitex(`i\in \left\{ 1,2,...,N \right\} `)$。每个像素的灰阶编码值为$#mitex(`G_{i}^{code}\left( t \right) \in \left\{ 0,1,...,255 \right\} `)$。
    
    根据灰阶编码值可以得出第$i$个像素的归一化灰阶强度:
    
    $ L_(i )lr(\( t \)) = frac(G_(i )^(c o d e )lr(\( t \)), 2 5 5)\, quad L_(i )lr(\( t \)) in lr(\[ 0 \,1 \]) $

    通过归一化灰阶强度，便可得到用于刻画图像整体亮度水平的内容因子：

    $ c lr(\( t \)) = frac(1, N)sum_(i = 1 )^(N )L i \( t \)\, quad c\(t\) in lr(\[ 0 \,1 \]) $
    
    $c(t)=0$对应全黑画面，而$c(t)=1$对应全白画面；$c(t)$越大表示画面整体越亮、内容强度越高，反屏幕呈现内容的发光功耗需求也越强。
  - *可变功耗计算*
    
    研究 @5227097 表明，OLED 屏幕的可变功耗主要由两个因素共同决定： (1) 系统亮度设置上限； (2) 当前显示内容的平均灰度亮度。前者对应亮度因子 $b(t)$，后者对应内容因子$c(t)$。由于 OLED 像素发光功耗随亮度升高而增长，因此屏幕可变功耗与亮度和灰阶强度呈强相关，为此可将亮度因子和内容因子视为相互独立变量，构建乘积形式的功耗模型：
    
    #mitex(`P_{emit}\left( t \right) \propto b\left( t \right) \cdot c\left( t \right)`)
    
    该形式并非对像素级模型的精确表达，而是基于实验规律的工程化简化，能够在保持主要功耗趋势的同时显著降低模型复杂度。引入$k_s$为比例系数，即可得到屏幕的可变功耗为:
    
    #mitex(`P_{emit}\left( t \right) =k_s\cdot b\left( t \right) \cdot c\left( t \right)`)

]

=== 总功耗分析

将关屏基线功耗，亮屏增量功耗与可变功耗结合，便得到了最终的*屏幕总功耗模型*:

#mitex(
  `P_{screen}\left( t \right) =P_{off}+x_{on}\left( t \right) \cdot \left( \left( P_{on}-P_{off} \right) +k_s\cdot b\left( t \right) \cdot c\left( t \right) \right)`,
)

我们获取了一系列不同状态下的屏幕功耗 @10930080 ，并拟合出总功耗模型中的各个参数。

#figure(
  table(
    columns: 4,
    stroke: none,
    table.hline(),
    table.header([Parameter], [$P_(o f f)$], [$k_s$], [$P_(o n)$]),
    table.hline(stroke: 0.5pt),
    [Value], [0.026], [0.941], [0.273],
    table.hline(),
  ),
  caption: [Screen power model parameters],
)

通过将各个参数引入最终屏幕功耗公式，我们得到了如 @img42 所示的总消耗功率与亮度因子和内容因子的关系。可以得出，随着亮度因子与内容因子的的增大，屏幕总功耗进一步增大。

#figure(
  image("figures/42.svg", width: 80%),
  caption: [屏幕功率与亮度和内容的关系],
)<img42>

== WiFi功耗分析

WiFi模块的能耗主要来源可分为两类:

+ *维持连接/监听/协议开销*
  
  此类能耗在无数据传输时仍然存在，通常近似为常量功耗$#mitex(`P_{wifi,idle}`)$。

+ *数据传输强度相关的额外耗能*

  当有数据需要上传、下载、编码、调制、发送或接收时，基带处理等操作会随单位时间内传输的数据量增加而显著提升功耗。我们令$#mitex(`r_{wifi}(t)`)$为瞬时传输速率，$#mitex(`\varepsilon _{wifi}`)$为传输1bit数据时所需的能耗。利用数据传输时常采用的一阶线性近似 @6888881，可以得到动态数据传输功率$#mitex(`P_{wifi,dyn}(t)`)$的表达式:
  
  #mitex(`P_{wifi,dyn}=\varepsilon _{wifi}\cdot r_{wifi}\left( t \right)`)

结合上述两个WiFi功耗影响因素，我们引入决策变量$#mitex(`x_{wifi}`)$来表示WiFi是否开启，得出了*WiFi功耗模型:*

$ P_(w i f i)\(t\)=x_(w i f i)\(t\) dot \(P_(w i f i,i d l e)+ε_(w i f i) dot r_(w i f i)\(t\)\)\, quad x_(w i f i)\(t\)=cases(0\, quad #text[WiFi Off], 1\, quad #text[WiFi On]) $

根据查询不同状态下的使用数据 @6888881 ，我们可以代入模型中进行计算，得到公式中的两个参数值如下所示:

#mitex(
  `\left\{ \begin{array}{l}
	P_{wifi,idle}=0.3503W\\
	\varepsilon _{wifi}=1.31\times 10^{-8}J/bit\\
\end{array} \right.`,
)

== 蜂窝网络功耗分析

蜂窝网络模块的能耗主要来源可分为两类:

+ *固定功耗*:蜂窝网络开启时会产生固定的功率消耗:$#mitex(`P_{lte,idle}`)$。

+ *数据传出功耗*:定义上行业务速率$#mitex(`r_{ul}(t)`)$为$#mitex(`t`)$时刻时终端向基站传输数据的速率，$#mitex(`k_{ul}`)$为每传输1bit数据所消耗的能量。由此可以得出数据传出功耗:
  
  #mitex(`P_{ul}\left( t \right) =k_{ul}\cdot r_{ul}\left( t \right)`)


+ *数据接收功耗*:定义下行业务速率$#mitex(`r_{dl}(t)`)$为$#mitex(`t`)$时刻时终端从基站接收数据的速率，$#mitex(`k_{dl}`)$为每传输1bit数据所消耗的能量。由此可以得出数据传出功耗:
  
  #mitex(`P_{dl}\left( t \right) =k_{dl}\cdot r_{dl}\left( t \right)`)

+ *尾部功耗*:为了保持快速响应，手机会在数据传输结束后，像怠速的汽车一样，在高功耗状态“空转”一段时间，从而产生不必要的能耗(尾部功耗)。 我们定义尾部功耗为$#mitex(`\varDelta P_{tail}\left( t \right) `)$，表达式为:
  
  #mitex(`\varDelta P_{tail}\left( t \right) =P_{tail}\cdot x_{tail}\left( t \right)`)
  
  上式中$#mitex(`P_{tail}`)$为尾部状态完全激活时的附加功率；用$#mitex(`x_{tail}(t)`)$反应尾部的激活程度，且$#mitex(`x_{tail}(t)`)$在$#mitex(`[0,1]`)$范围内连续变化。本文采用指数核来刻画尾部损耗随时间增长而下降且下降速率不断减少，因此$#mitex(`x_{tail}(t)`)$符合指数衰减趋势。为判断在$#mitex(`(t_{0},t)`)$时间范围内是否有数据活动，我们引入决策变量$#mitex(`x_{act}(t)`)$以及激活程度在$#mitex(`t_{0}`)$时刻的取值$#mitex(`x_{0}`)$。再引入弛豫时间$#mitex(`\tau `)$对衰减模型进行描述 @Huang2012ACE ，便可以得到:
  
  #mitex(`x_{tail}\left( t \right) =x_0\cdot e^{\left( -\frac{t-t_0}{\tau} \right)},\ \ \ x_{act}(t)=0`)
  
  #mitex(`x_{tail}=1-\left( 1-x_0 \right) \cdot e^{\left( -\frac{t-t_0}{\tau} \right)},\ \ \ x_{act}(t)=1`)
  
  利用决策变量$#mitex(`x_{act}(t)`)$对二者进行整合，我们可以得到关于尾部功耗激活程度的微分方程:
  
  #mitex(
    `\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right)`,
  )

+ *总功耗:*整合上述四种功耗，我们得出了*蜂窝网络总功耗模型*:
  
  #mitex(
    `\left\{ \begin{array}{l}
	\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right)\\
	x_{tail}\left( t_0 \right) =x_0\\
	P_{lte}\left( t \right) =x_{lte}\left( t \right) \cdot \left( P_{lte,idle}+k_{dl}r_{dl}\left( t \right) +k_{ul}r_{ul}\left( t \right) +P_{tail}x_{tail}\left( t \right) \right)\\
\end{array} \right.`,
  )


为求解出最后的蜂窝网络功耗图，我们查询了总模型的一系列参数 @Balasubramanian2009EnergyCI @6970731 ，并对尾部损耗的微分方程采用向前欧拉法对其离散化处理:

#mitex(
  `x_{tail}\left( t_{k+1} \right) =e^{-\frac{\varDelta t}{\tau}}x_{tail}\left( t_k \right) +\left( 1-e^{-\frac{\varDelta t}{\tau}} \right) \cdot x_{act}\left( t \right)`,
)

我们令$10s$为数据传输停止的时刻，得到如下图所示的蜂窝网络功耗图:

#figure(
  image("figures/43.svg", width: 80%),
  caption: [蜂窝网络功耗图],
)<img43>

== GPS及输入输出设备功耗分析

为判断GPS和扬声器是否开启，我们分别引入决策变量$#mitex(`x_{gps}(t)`)$和$#mitex(`x_{sp}(t)`)$。在二者处于关闭待机状态时，功耗约为0，因此不考虑其基线功耗。则总功耗$#mitex(`P_{gms}`)$表示为:

#mitex(`P_{gms}=x_{gps}\left( t \right) P_{gps}+x_{sp}\left( t \right) P_{sp}`)


通过查询具体型号设备的数据 @9322317 ，我们分别得到了关于二者开启时的固定功耗:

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
  caption: [GPS及扬声器设备功耗],
)

== 处理器功耗分析

现代处理器普遍采用互补金属氧化物半导体(Complementary Metal-Oxide-Semiconductor,CMOS)工艺实现，其功耗主要由*动态功耗(Dynamic Power)和静态功耗(Static Power)*两部分组成。动态功耗来源于晶体管在逻辑状态切换过程中对负载电容的反复充放电，而静态功耗则主要由晶体管在非理想关断状态下产生的漏电流引起。

#[#set list(marker: [◆])
  
  - *静态功耗:*处理器固定消耗的功率$#mitex(`P_{cpu,idle}`)$。
  
  - *动态功耗:*在CMOS数字电路中，每一次逻辑翻转都需要将等效负载电容$#mitex(`C`)$充电至供电电压$#mitex(`V`)$,单次翻转所消耗的能量与$#mitex(`CV^{2}`)$成正比。考虑到电路中并非所有节点在每个时钟周期内都会发生翻转，引入开关活动因子$alpha$用以刻画单位时钟周期内平均参与切换的电路比例。由此，CPU的动态功耗可以表示为:
    
    #mitex(`P_{dyn}=\alpha CV^2f`)
    
    式中$#mitex(`f`)$表示处理器的时钟频率。在给定处理器架构和运行负载条件下，参数$alpha$与等效电容$#mitex(`C`)$可近似视为常数，从而动态功耗主要由$#mitex(`V^{2}`)$和$#mitex(`f`)$决定。根据查询到的真实数据 @cpuk ，我们拟合出关于动态功耗表达式中的参数: $#mitex(`\alpha C\approx 0.3W\cdot GHz^{-1}\cdot V^{-2}`)$。
  
  - *总功耗分析:*结合处理器静态功耗与动态功耗，我们得到了*CPU总功耗模型*:
    
    #mitex(`P_{cpu}=P_{cpu,idle}+\alpha CV^2f`)

]

将该模型代入具体代码实现，我们便得到了如下图所示的CPU功耗随CPU电压与时钟功率升高而增大的空间曲面图:

#figure(
  image("figures/44.svg", width: 80%),
  caption: [CPU功耗曲面图],
)<img44>

== 后台任务功耗分析

后台任务功耗分为其余后台固定消耗$#mitex(`P_{bg,idle}`)$与维持程序后台持续运行的唤醒功耗 @Carroll2010AnAO 。由于应用需要定期在后台运行以避免被系统终止或维持后台存活，其典型采样周期为 30 秒，对应的单位开销系数：$#mitex(`k_{bg}`)$约为$39.42m W$ @6258304 ;同时令$#mitex(`u_{bg}(t)`)$为挂在后台的进程数，由此可以得到后台唤醒功耗。在查询到后台固定能耗约为$#mitex(`9\times 10^{-3}W`)$，并结合后台任务固定消耗后，可以得出*后台任务总功耗表达式*:

#mitex(`P_{bg}\left( t \right) =P_{bg,idle}+k_{bg}u_{bg}\left( t \right)`)

== SOC连续时间总模型

基于前文建立的基础模型框架，并在此基础上进一步引入智能手机各组件的功耗分析，我们最终得到完整的*SOC连续时间模型*:

#mitex(`\left\{ \begin{array}{l}
	\frac{dSOC\left( t \right)}{dt}=-\frac{P_{total}\left( t \right)}{C_{eff}\left( T,N \right) V_{nom}}\\
	P_{total}\left( t \right) =P_{screen}\left( t \right) +P_{wifi}\left( t \right) +P_{gms}\left( t \right) +P_{cpu}\left( t \right) +P_{bg}\left( t \right) +P_{lte}\left( t \right)\\
	P_{screen}\left( t \right) =P_{off}+x_{on}\left( t \right) \left( \left( P_{on}-P_{off} \right) +k_sb\left( t \right) c\left( t \right) \right)\\
	P_{wifi}\left( t \right) =x_{wifi}\left( t \right) \left( P_{wifi,idle}+\varepsilon _{wifi}r_{wifi}\left( t \right) \right)\\
	P_{gms}\left( t \right) =x_{gps}\left( t \right) P_{gps}+x_{sp}\left( t \right) P_{sp}\\
	P_{cpu}=P_{cpu,idle}+\alpha CV^2f\\
	P_{bg}\left( t \right) =P_{bg,idle}+k_{bg}u_{bg}\left( t \right)\\
	P_{lte}\left( t \right) =x_{lte}\left( t \right) \left( P_{lte,idle}+k_{dl}r_{dl}\left( t \right) +k_{ul}r_{ul}\left( t \right) +P_{tail}x_{tail}\left( t \right) \right)\\
	\frac{dx_{tail}\left( t \right)}{dt}=\frac{1}{\tau}\left( x_{act}\left( t \right) -x_{tail}\left( t \right) \right) ,\ x_{tail}\left( t_0 \right) =x_0\\
\end{array} \right. `)

为求解出总模型中的SOC关于时间的连续曲线，我们将模型中的微分方程进行离散化，利用前向欧拉法通过迭代的方式绘制出整个曲线。迭代方程如下所示:

#mitex(
  `SOC\left( t_{k+1} \right) =SOC\left( t_k \right) -\frac{P\left( t_k \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}\varDelta t`,
)


我们利用该迭代方程，分别引入四种不同的使用方式(待机，轻度使用，中度使用以及重度使用)，得到了具体的SOC连续曲线图以及在这个过程中的能耗分配:

#figure(
  image("figures/45.svg", width: 100%),
  caption: [SOC连续曲线图],
)<img45>

= SOC预测模型应用 Task 2

在得到SOC连续时间模型之后，我们将其代入具体的生活中的手机使用场景，对电池的耗尽时间进行预测并分析出手机耗电的主要驱动因素。最后将预测结果与真实合理情况进行对比，验证模型的正确性与实用性。TTE具体表达式为：

#mitex(`\frac{dSOC\left( t \right)}{dt}=-\frac{P\left( t \right)}{C_{eff}\left( T,N \right) V_{nom}}\ \Rightarrow \ TTE=\int_0^{SOC\left( t=0 \right)}{\frac{C_{eff}\left( T,N \right) V_{nom}}{P\left( t \right)}}dSOC`)

== 场景分析

我们将具体智能手机使用场景分为以下几种情况:

+ *待机状态:*此时手机处于息屏状态，仅有网络，CPU以及后台任务在耗电。

+ *轻度使用:*我们将这种状态定义为用户浏览网页时的具体情况。此时屏幕，CPU，网络等因素都为耗电因素。

+ *中度使用:*我们将这种状态定义为用户浏览网页时的具体情况。此时，屏幕、CPU 、网络等因素均为耗电因素。

+ *重度使用:*我们将这种状态定义为用户打游戏时的具体场景。此时屏幕，CPU，网络等耗电因素耗电能力最大化。


鉴于室外环境通常依赖蜂窝移动数据，室内环境则可提供稳定的 WiFi 覆盖，本文在建模与分析中将上述四种场景划分为室内与室外两类。在室内使用WiFi上网，关闭蜂窝网络与GPS；而在户外使用蜂窝网络，关闭WiFi，开启GPS。

为表示手机电池在不同场景下的耗电因素，我们从GreenHub Dataset提取了真实数据样本并进行分析，设计了如下所示的耗电能力参数表:

#figure(
  table(
    columns: (16.5%, 9%, 12.5%, 13%, 13.5%, 10.5%, 10%, 15%),
    align: center + horizon,
    table.header(
      [],
      [Screen\ ($W$)],
      [WiFi\ ($M B\/s$)],
      [Data Upload\ ($M B\/s$)],
      [Data\ Download\ ($M B\/s$)],
      [CPU Power\ ($W$)],
      [Sound\ System],
      [Background\ Process],
    ),
    [Standby], [0], [0.2], [0.2], [0.1], [0.122], [Off], [3],
    [Light Use], [0.225], [2], [2], [0.5], [0.188], [On], [5],
    [Moderate Use], [0.42], [9], [8], [1], [0.232], [On], [5],
    [Heavy Use], [0.56], [12], [8], [4], [0.936], [On], [3],
  ),
  caption: [耗电能力参数表],
)

== Time-to-Empty Predictions

在将SOC连续时间模型引入具体使用场景后，我们分别对初始电量为$#mitex(`100\%`)$与$#mitex(`50\%`)$的手机电池的Time-to-Empty进行预测，得到了如下图所示的结果:

#figure(
  image("figures/51.svg", width: 100%),
  caption: [满电状态Time-to-Empty预测],
)<img51>

#figure(
  image("figures/52.svg", width: 100%),
  caption: [一半电量状态Time-to-Empty预测],
)<img52>

通过图像分析，我们可以发现SOC随着时间变化大致呈线性下降的趋势；待机状态，轻度使用，中度使用以及重度使用的Time-to-Empty逐级减少；在户外开启蜂窝网络与GPS时，在同一种使用模式下，Time-to-Empty明显比在室内仅开启WiFi更短。

== 不确定性量化与模型表现

为进一步量化模型在对结果进行预测过程中的不确定性，我们引入Standardized Deviation。其定义为:

#mitex(`z=\frac{TTE_{model}-\overline{TTE_{real}}}{\sigma _{real}}`)

上式中$#mitex(`TTE_{total}`)$是利用模型所预测的电量耗尽时间，$#mitex(`\overline{TTE_{real}}`)$是真实耗尽时间数据的平均值，$#mitex(`\sigma_{real}`)$是真实数据的标准差。我们给出一组真实电池耗尽时间数据$#mitex(`\left\{ TTE_{real}^{\left( 1 \right)},TTE_{real}^{\left( 2 \right)},...,TTE_{real}^{\left( K \right)} \right\} `)$，其中平均值与与标准差的计算式为:

#mitex(`\overline{TTE_{real}}=\frac{1}{K}\sum_{i=1}^K{TTE_{real}^{\left( i \right)}}`)

#mitex(`\sigma _{real}=\sqrt{\frac{1}{K-1}\sum_{i=1}^K{\left( TTE_{real}^{\left( i \right)}-\overline{TTE} \right)^2}}`)

$#mitex(`z`)$是基于标准差尺度的数学分层，可以用其绝对值来衡量结果的不确定性。当$#mitex(`\left| z \right|<1`)$时，表示低不确定性；当$#mitex(`1\le \left| z \right|<2`)$时表示中等不确定性；当$#mitex(`\left| z \right|\ge 2`)$时表示高度不确定性。

=== CPU不确定性分析

仅考虑CPU的功耗，我们能够得到关于TTE的预测结果；代入TTE的真实数据，我们可以得到关于$#mitex(`TTE_{real}`)$分布的提琴图。

#figure(
  image("figures/55.svg", width: 100%),
  caption: [CPU预测分析图],
)<img55>

经过代入模型分析与真实数据计算，预测结果$#mitex(`TTE_{model}`)$为$182.21m i n$；平均值为$182.12m i n$；标准差为$0.298m i n$。最终求得Standardized Deviation为0.3，属于低不确定性。这说明我们的模型在CPU预测方面的表现是非常优异的。

=== 蜂窝网络不确定性分析

仅考虑蜂窝网络的功耗并参考真实数据，我们也得到了关于TTE的预测结果与$#mitex(`TTE_{real}`)$分布的提琴图。

#figure(
  image("figures/54.svg", width: 100%),
  caption: [蜂窝网络预测分析图],
)<img54>

经过代入模型分析与真实数据计算，预测结果$#mitex(`TTE_{model}`)$为$182.1m i n$；平均值为$179.1m i n$；标准差为$2.1m i n$。最终求得Standardized Deviation为1.428，属于中等不确定性。这说明我们的模型在蜂窝网络预测方面的表现并未那么理想。

== 耗电因素分析

我们将初始电量为$100\%$的手机代入SOC Time-to-Empty Predictions Model进行分析，得到了如下图所示的功耗占比图:

#figure(
  image("figures/53.svg", width: 100%),
  caption: [功耗占比图],
)<img53>

通过图像分析，我们发现在户外使用时，蜂窝网络是导致电池快速耗尽的*具体驱动因素*；而在户内使用时，WiFi网络是导致电池快速耗尽的*具体驱动因素*。

以下几种组件为导致电池续航时间大幅缩短的*主要耗电因素*:

#[#set list(marker: [◆])
  
  - *第一大耗电因素:网络*
    
    在所有户外使用场景中，蜂窝网络都是绝对主要的耗电组件，占比从$45\%$到$60.9\%$不等。尤其是在户外重度使用时，其功耗占比超过$60\%$。而在户内使用情形中，WiFi是主要耗电因素，在耗电占比图中占主导因素，仅在轻度使用时与屏幕消耗功率相差无几。结合Time-to-Empty predictions中户外使用的Time-to-Empty更短，功耗更快，可以推断出蜂窝网络的功耗大于WiFi。
  
  - *第二大耗电因素:屏幕*
    
    无论在户内或户外使用情况中，在屏幕开启时屏幕都是仅次于网络的第二大耗电因素，占比在室内轻度使用时功耗一度超过WiFi，成为主要的耗电因素。
  
  - *第三大耗电因素:CPU与Speaker*
    
    CPU与Speaker的耗电占比相差不大，哪种因素更耗电取决于具体的使用环境。在二者都开启时，轻度使用与中度使用的能耗占比中Speaker占更大权重；而在进入重度使用的游戏模式中，手机对CPU使用率的要求更高，耗电占比也更加大。
  
  - *较小耗电因素:*
    
    在多数场景下，GPS 的耗电占比较小，对整体续航影响有限。根据功耗占比图，GPS 在轻度、中度与重度使用下的能耗均不足总能耗的几个百分点；在待机状态中（屏幕与Speaker关闭），其占比约为$17\%$。

]

= 敏感性分析 Task 3

我们对模型最开始的电压与有效电容量不改变的假设进行改动，分析模型对电压与温度的敏感性。

== 对电压的敏感性

在实际上，电池的输出电压并非一个定值，而是与SOC相关的一个变量。锂离子电池的开路电压(OCV)与荷电状态(SOC)之间具有显著的非线性特征：在低 SOC 与高 SOC 区域电位变化陡峭，而在中等 SOC 区间则相对平缓但仍保持一定曲率。选取双指数加二次项的形式可以很好地刻画这一特征 @en11092408 :

#mitex(`V\left( SOC \right) =A_1e^{B_1SOC}+A_2e^{B_2SOC}+A_3SOC^2`)

我们从CALCE Battery Data获取了锂电池的实验数据，并利用非线性最小二乘回归确定了参数:

#figure(
  table(
    columns: (10%, 10%, 10%, 10%, 10%),
    table.header([$A_1$], [$B_1$], [$A_2$], [$B_2$], [$A_3$]),
    [1.56], [1.45], [1.76], [-0.54], [-3.44],
  ),
  caption: [OCV-SOC参数表]
)

将得到的具体OCV与SOC的关系式后，我们将其拟合成曲线，并与真实数据拟合成的曲线进行比较:

#figure(
  image("figures/61.svg", width: 80%),
  caption: [OCV-SOC曲线图],
)<img61>

可以发现在大部分区域表达式与真实数据是非常贴合的，而低 SOC 端 OCV 数据的波动主要源于电池在深度放电状态下的固有行为以及极化过程在静置阶段未能完全消退所导致的结构性测量扰动。此类现象在 OCV–SOC 特性测试中具有普遍性，通常被视为低 SOC 区域的典型测试特征，而非实验异常。

我们将电压的扰动代入重度使用场景进行敏感性分析，得到了如下的对比图:

#figure(
  image("figures/62.svg", width: 100%),
  caption: [电压敏感性分析图],
)<img62>

由 @img62 可知，模型预测TTE在电压恒定与变化时相差不大，表明模型输出对电压参数并不敏感。因此我们在任务一开始时认为电压为定值对预测结果影响不大，是合理的简化假设。

== 对温度的敏感性

手机电池的有效容量与温度大小息息相关，温度的变化会进一步影响模型的预测结果。van't Hoff-Arrhenius关系式给出了速率随温度变化的微分形式，在电化学中其被广泛用于刻画热激活参数的温度响应行为:

#mitex(
  `\frac{d\ln \delta}{dT}=\frac{E_a}{k_BT^2}\ \ \ \ \Rightarrow \ \ \ \ \frac{d\delta}{\delta}=\frac{E_a}{k_BT^2}dT`,
)

上式中$delta$是扩散系数，$E_a$为活化能，$k_B$为玻尔兹曼常数。考虑到实际电池中活化能随温度呈现一定非线性变化，本文采用二次项对其修正，即:

#mitex(`E_a\left( T \right) =\overline{E_a}+m\left( T-T_0 \right) ^2`)

其中$overline(E_a)$为参考活化能，$m$为温度敏感系数。对上式在区间$\[T_0,T\]$上积分，有:

#mitex(
  `\ln \frac{\delta \left( T \right)}{\delta \left( T_0 \right)}=\int_{T_0}^T{\frac{\bar{E}_a+m\left( T-T_0 \right) ^2}{k_BT^2}}dT`,
)

文献 @batteries11120439 在温度敏感性建模中给出了有效容量与温度影响因子之间的归一化关系：

#mitex(
  `\frac{\delta \left( T \right)}{\delta \left( T_0 \right)}=\frac{C_{eff}\left( T \right)}{C_{eff}\left( T_0 \right)}`,
)

将该等式代入之前的积分式中，便可得到最终的电池有效容量表达式:

#text(size: 0.92em)[#mitex(
  `C_{eff}\left( T \right) =C_{eff}\left( T_0 \right) \exp \left\{ -\frac{\bar{E}_a}{k_B}\left( \frac{1}{T}-\frac{1}{T_0} \right) +\frac{m}{k_B}\left( T-T_0-2T_0\ln \frac{T}{T_0}-T_{0}^{2}\left( \frac{1}{T}-\frac{1}{T_0} \right) \right) \right\}`,
)]

我们将室温22℃为基准温度，利用预测模型对待机情况下不同温度所导致的结果预测，得到了下图:

#figure(
  image("figures/63.svg", width: 100%),
  caption: [温度敏感性分析图],
)<img63>

通过图像分析可以得知，电池的Time-to-Empty随着温度的变化持续增大，随着温度的减小持续缩小。此外，这种增加或减少的趋势会随着温度差异的扩大而进一步增强。上述现象表明，模型输出对温度变化具有明显的敏感性。

== 对等效循环次数的敏感性

随着等效循环次数的增加，手机电池的容量会不断减少。为衡量容量与使用循环次数的关系，我们引入容量衰减因子$S=beta sqrt(N)$，表示容量损失占初始容量的比例 @Pinson_2013 :

$ S=beta sqrt(N) $

系数$beta$为衰减强度系数,根据容量衰减因子，可以得出$N$次等效循环后的容量表达式:

#mitex(`C_{eff}\left( N \right) =C\left( 1-\beta \sqrt{N} \right)`)

将等效循环次数对电池有效容量的影响代入待机状态的具体使用情形并分析预测结果，我们得到了随着等效循环次数增加的电池耗尽时间变化图；

#figure(
  image("figures/64.svg", width: 100%),
  caption: [等效循环次数敏感性分析图],
)<img64>

图像显示，随着等效循环次数的不断增加，电池耗尽时间不断减少，并且减少的幅度随着使用次数的增加而不断降低。总体而言，预测结果对等效循环次数具有较高的敏感性。

== 对使用模式的敏感性

为考察用户使用模式波动以及相应功耗分布变化对预测结果的影响程度，我们利用蒙特卡洛模拟对用户的使用模式进行评估，并将这些使用模式代入模型进行预测。以标准差为基准，我们建立了涵盖了$95\%$变化范围的预测结果图:

#figure(
  image("figures/65.svg", width: 100%),
  caption: [使用模式敏感性分析图],
)<img65>

图中黑线为预测均值线，随着颜色变浅涵盖范围不断增加。由图可知结果的最大差值可达$100m i n$，变化较大，由此可以得出模型对使用模式是敏感的。

= 策略建议及优化扩展模型 Task 4

== 用户行为建议

根据我们在任务二中对各类耗电因素耗电占比与耗电量的分析，我们为用户延长电池续航给出了一些行为上的建议:

+ *切换网络模式*
  
  网络是电池耗电的最主要因素，对于电池续航能力的影响是最大的。在分析中，我们发现蜂窝网络的功耗大于WiFi的功耗，因此用户在室内的时候尽量切换至WiFi，或者在不传输数据时关闭网络，可以极大延长电池续航。

+ *调低屏幕亮度*
  
  屏幕是仅次于网络的耗电因素，耗电量较大。用户可以适当调低屏幕的亮度，或者在不使用手机时及时熄屏，这样也能大大提升电池的续航能力。

+ *关闭GPS及后台任务*
  
  GPS以及后台任务在耗电因素中占比并不大，但用户在不使用的时候可以及时关闭GPS以及后台任务，在一定程度上也可以提升电池的续航能力。

== 系统省电策略优化模型

在用户使用手机的过程中，各组件的具体功耗及系统如何对其进行能量分配，是制定节能策略时需重点考虑的问题。在节省电量的过程中，降低屏幕刷新率能够减少能耗，但可能对用户的视觉体验造成影响；同样，降低蜂窝网络频率切换可以有效降低通信模块功耗，但可能导致数据传输速率下降@8930492 。因此，我们需要建立一个策略优化模型，得出在屏幕与网络功耗限制下的系统省电的最优分配。

在进行策略优化的过程中，我们主要考虑对下面三个目标进行优化:

+ *平均消耗功率最小化*
  
  我们将$#mitex(`t_{end}`)$作为计算平均消耗功率的截至时间，要求平均消耗功率尽可能小。
  
  #mitex(`P_{avg}\left( t_{end} \right) =\frac{1}{t_{end}}\int_0^{t_{end}}{P_{total}\left( t \right) dt}`)

+ *网络体验最大化*
  
  网络模块通常是智能手机中的主要耗电组件之一，因此在优化网络功耗的同时保持基本的网络体验尤为重要，因此我们引入削弱因子$#mitex(`\omega _{net}\left( t \right) `)$表示对网络功耗的抑制程度，并定义$#mitex(`Q_{net}(t)`)$为网络体验因子:
  
  #mitex(`Q_{net}\left( t \right) =1-\omega _{net}\left( t \right)`)

+ *显示体验最大化*
  
  屏幕刷新率对显示流畅度具有直接影响，影响用户的屏幕显示体验。因此引入刷新率$#mitex(`r\left( t \right) \in \left[ r_{\min},r_{\max} \right] `)$，对其进行归一化处理以构造显示体验指标:
  
  #mitex(`Q_{disp}\left( t \right) =\frac{r\left( t \right) -r_{\min}}{r_{\max}-r_{\min}}`)

综合三个优化目标，可以得到如下所示的*多目标优化模型*:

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

为刻画可行解之间的权衡关系，我们利用代码对其不断筛选，得出了三目标之间可实现的*最优折衷集合*，即帕累托曲面:

#figure(
  image("figures/71.svg", width: 80%),
  caption: [帕累托前沿],
)<img71>

从帕累托前沿可以看出，三个优化目标之间存在显著的权衡关系：当提高节能效果时，网络体验与显示体验有所下降；而在保持较高体验指标的区域内，平均功率则会相应升高。帕累托前沿清晰地展示了折衷的最优解集合，为策略选择提供了参考依据。

本文将另外两个目标转化为约束条件，为了获得唯一、可执行的最优解，从而问题转化为了*单目标优化模型*：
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


将上述约束优化问题采用内点法进行处理：通过引入障碍函数将不等式约束嵌入目标函数，从而把原问题转化为可数值求解的无约束问题。随后得到了优化前后的SOC连续时间预测结果以及优化前后的耗电因素占比图:

#figure(
  image("figures/72.svg", width: 100%),
  caption: [优化后的SOC连续时间预测结果],
)<img72>

#figure(
  image("figures/73.svg", width: 70%),
  caption: [优化后的SOC连续时间预测结果],
)<img73>

通过分析图像可以得知优化后的TTE明显增加。在功耗分配优化中，减小了网络与屏幕的功耗占比，通过减小这两个主要功耗因素实现了减少总功耗，达到了系统节能优化的目的。

== 模型拓展

+ *电池老化*
  
  锂离子电池在长期使用过程中会发生容量衰减，正与我们在敏感性分析中所提到的等效循环次数所对应。随着等效循环次数的不断增加与电池的老化，TTE不断减少。

+ *其他便携设备*
  
  我们将模型推广运用至智能手环。智能手环的功耗模块主要包括：显示、传感、通信和处理模块，处理方式与手机类似。以下将智能手机模型中的对应模块进行适配:
  
  #[#set list(marker: [◆])
    
    - *显示模块:*构建的功耗模型与智能手机的模型高度一致。设手环屏幕亮度因子$b\(t\)$与内容因子$c\(t\)$。则屏幕功耗为:
      
      #text(size: 0.9em)[#mitex(
        `P_{OLED}\left( t \right) =P_{off,band}+x_{on}\left( t \right) \left( P_{on,band}-P_{off,band}+k_{s,band}b_{band}\left( t \right) c_{band}\left( t \right) \right)`,
      )]
    
    - *传感模块:*手环的心率传感器采用光电体积脉搏(PPG)技术，工作模式为间歇采样。令$tau$为采样周期其功耗可建模为周期函数：
      
      #mitex(
        `P_{sensor}\left( t \right) =\left\{ \begin{array}{l}
	P_{active},t\in \tau _{sample}\\
	P_{idle}\\
\end{array} \right.`,
      )
    
    - *通信模块:*手环依赖BLE进行数据传输，其功耗模型与智能手机的WiFi模块结构一致:
      
      #mitex(
        `P_{BLE}\left( t \right) =x_{BLE}\left( t \right) \left( P_{BLE,idle}+\varepsilon_{BLE}r_{BLE}\left( t \right) \right)`,
      )
    
    - *处理模块:*手环使用低功耗MCU,其功耗模型类比智能手机CPU,但负载更平稳:
      
      #mitex(`P_{mcu}=P_{mcu,idle}+\alpha CV^2f`)
    
    综合这几个功耗子模块与电池耗电基本模型，我们能够得到*智能手环拓展模型*:
    
    #mitex(
      `\left\{ \begin{array}{l}
	\frac{dSOC\left( t \right)}{dt}=-\frac{P_{total}\left( t \right)}{C_{eff}\left( T,N \right) \cdot V_{nom}}\\
	P_{total}\left( t \right) =P_{OLED}\left( t \right) +P_{sensor}\left( t \right) +P_{BLE}\left( t \right) +P_{mcu}\left( t \right)\\
\end{array} \right.`,
    )
  
  ]

= 模型优缺点分析

#[#set list(marker: [◆])
  
  - *优点:*
    
    *模块化结构扩展性强:*本文以独立功率项的形式对屏幕、WiFi、LTE、CPU、GPS、扬声器、后台任务等子模块建模，使总功耗具备明确的分解结构。这种模块化设计不仅利于对单一子模块进行扩展或修正，而且增强了模型的可扩展性。
    
    *敏感性分析，增强模型可信度:*本文通过对输出电压、温度与容量衰减等敏感性分析，验证了电压简化假设的合理性，并证明温度与老化对有效容量的影响显著。增强了模型的严谨性可信度。
  
  - *缺点:*
    
    *部分参数平均化处理，个体适配性有限:*模型中部分参数采用文献统计值。这增强了模型的普适性，但降低了对特定用户及特定设备的精确拟合能力。
    
    *未完全刻画电池的电化学非线性行为:*尽管在敏感性分析中引入了 OCV–SOC 非线性关系，但本文忽略了极化、电池内阻变化等复杂因素。对于极端使用场景可能存在一定误差。

]

= 执行摘要

本研究通过连续时间电池模型分析了智能手机在不同场景下的耗电规律，并识别出影响续航的关键因素。结果表明：

- 蜂窝网络是户外耗电的第一大耗电因素，其功耗占总能耗的 45%–60%。且弱信号区域耗电更快。
- 屏幕亮度与内容亮度是第二大耗电因素，深色模式与降低亮度能显著延长续航。
- CPU 与扬声器在重度使用场景中耗电显著增加，游戏与外放会明显缩短续航。
- 温度与电池老化会降低有效容量，低温环境和长期使用都会使续航缩短。

基于模型结果，我们建议用户：

+ 优先使用 WiFi，弱信号区域减少重度使用
+ 降低屏幕亮度、使用深色模式
+ 避免长时间游戏或外放音频
+ 关闭不必要的后台刷新与定位权限

这些行为可在不影响体验的前提下显著延长续航。

#bibliography("references.bib")
