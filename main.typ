#import "@preview/cumcm-muban:0.4.0": *

#let appendixx(title, body) = {
  table(
    fill: (_, row) => if row == 0  {luma(200)} else {none},
    rows: 2,
    columns: 1fr,
    text[*#title*],
    body
  )}
  
#show: thmrules

#show: cumcm.with(
  title: "基于多种优化算法的烟幕干扰弹的投放策略分析",
  problem-chosen: "A",
  team-number: "1234",
  college-name: " ",
  member: (
    A: " ",
    B: " ",
    C: " ",
  ),
  advisor: " ",
  date: datetime(year: 2024, month: 9, day: 8),

  cover-display: true,

  abstract: [
本文围绕“无人机投放烟幕干扰弹以实现对来袭导弹的有效遮蔽”这一核心军事应用场景，构建了一套由简入繁、逐级递进的优化模型体系。我们旨在通过现代智能优化算法，为复杂战场环境下的多无人机协同任务规划，提供一套科学、高效的最优投放策略，以实现对保护目标的最大化遮蔽。#cite(<google2025gemini>)

    
*针对问题1*，即基础模型的构建与仿真， 我们的首要任务是将现实中的物理对抗过程转化为精确的数学语言。为此，我们建立了烟幕弹在重力场下的*三维运动学模型*和*“视线遮蔽”判定的几何模型*，通过判断导弹与目标之间的连线是否被烟幕云团所阻断，来量化“有效遮蔽”这一核心概念。此步骤不仅为后续所有优化工作提供了统一的、可计算的评价函数——总有效遮蔽时长为评估优化算法的性能提供了一个明确的参照系。
    
*针对问题2*，即单弹投放策略的优化， 我们将研究从“描述性仿真”推向“指导性优化”。我们将无人机的飞行航向、速度以及烟幕弹的投放时机、引信延时这四个关键参数定义为决策变量，构建了一个*四维连续优化问题*。考虑到该模型的非线性特性以及目标函数难以求导的特点，我们选择了*粒子群优化算法（PSO）*进行求解。PSO作为一种模拟鸟群觅食行为的群体智能算法，能够通过粒子间的协作与信息共享，在复杂的搜索空间中高效地寻找全局最优解。

*针对问题3*，我们将问题升级为单机多弹的协同优化， 决策空间维度也相应提升至八维。这一阶段的核心挑战在于，不仅要优化每一枚干扰弹的投放参数，还必须处理弹与弹之间的时序协同与约束（如最小投放间隔）。为此，我们对标准PSO算法进行了改进，引入了专门的*约束处理机制*和*动态调整惯性权重*的策略，以增强算法在高维空间中的探索能力并避免其过早陷入局部最优，从而实现了单个智能体内部多任务的有效协同。

*针对问题4*，在多机协同这一更复杂的场景下， 决策变量的急剧增加（十二维）使得传统的优化算法极易遭遇“维度灾难”。直接进行全局搜索不仅效率低下，且难以获得高质量解。为了有效应对这一挑战，我们设计了一种创新的*“分阶段贪心定位+最终联合寻优”混合算法*。首先，通过*贪心策略*为每架无人机快速规划出一个具备较高遮蔽潜力的初始投放区域；然后，在此基础上，再运用优化算法对所有无人机的策略进行联合微调。这种方法通过一个高质量的初始解缩减了后续联合寻优的搜索空间，规避了高维优化陷阱。

*针对问题5*，我们最终面对的是五机三弹、多目标的全局顶层复杂场景， 其决策空间高达四十维，传统优化方法已难以胜任。为此，我们引入并实施了*协同进化算法（Cooperative Co-evolution）*。它将四十维的巨大问题分解为五个与无人机一一对应的低维子问题，并为每个子问题分配一个独立的进化种群。各个种群独立进化，但通过“合作评估”机制紧密耦合——即在评估某个体（一套无人机策略）的优劣时，必须将其与其他种群的当前最优个体组合，才能计算全局目标函数。这种“分解任务，协同评估”的机制，完美地模拟了无人机集群的协同作战模式，最终求解出全局最优的协同投放方案。
  ],
  keywords: (strong[无人机协同],strong[烟幕遮蔽],strong[轨迹与投放优化],strong[协同进化算法],strong[粒子群优化]),
)

= 问题重述

== 问题背景

烟幕干扰技术：烟幕干扰弹是一种高性价比的防御手段，它通过燃烧或爆炸形成能够遮蔽目标的烟幕云团，从而干扰敌方导弹的瞄准和攻击 。精确投放能力：随着技术发展，现在已经可以通过多种方式精确控制烟幕弹到达预定位置，并通过时间引信来精准控制其起爆时间 。无人机作战平台：本次任务使用具有长续航能力的无人机作为投放平台。无人机在特定空域巡飞，一旦接到指令，便飞往指定区域，在来袭武器和我方保护目标之间投放烟幕弹，形成有效的烟幕遮蔽 。该问题要求我们基于上述技术背景，为无人机规划出一套最优的飞行和投放方案，以应对具体的导弹来袭威胁 。

== 问题提出

用无人机投放烟幕干扰弹，以保护一个固定的圆柱形真目标 。
当前情景是：我方警戒雷达发现3枚来袭的空地导弹（$"M1","M2","M3"$），它们正以 $"300m/s"$ 的速度飞向一个预设的假目标 。与此同时，我方有$5$架无人机（$"FY1"$ 至 $"FY5"$）在不同位置待命 。接到任务后，无人机可以瞬时调整航向，并以 $"70m/s"$ 至 $"140m/s"$ 的速度进行等高匀速直线飞行 。要求建立数学模型解决以下问题:

 #strong()[问题1]: 计算由无人机FY1投放的单枚烟幕弹对来袭导弹 $"M1"$ 的有效遮蔽总时长 。在此次任务中，无人机FY1的飞行策略是预先设定的。我们需要基于这些给定的飞行与时间参数，建立模型并精确求解出这枚烟幕弹能够提供有效遮蔽的总时长 。

  #strong()[问题2]: 求解一个最优投放策略。在利用无人机FY1投放单枚烟幕弹干扰导弹 $"M1"$ 的条件下，需要将无人机的飞行方向、飞行速度、烟幕弹的投放时机以及引信起爆时间作为决策变量，通过建立优化模型，寻找一组能使有效遮蔽时长达到最大化的最佳组合。
    
  #strong()[问题3]: 要求利用单架无人机FY1投放3枚烟幕弹对来袭导弹 $"M1"$ 实施干扰 。核心是设计一个完整的多弹投放策略，为全部3枚干扰弹分别确定最优的无人机飞行方案（包括航向与速度）、投放时机与引信设置，目标是实现对 $"M1"$ 的总有效遮蔽时间最大化。

  #strong()[问题4]: 多无人机协同干扰，要求利用 $"FY1,FY2,FY3"$ 这 $3$ 架无人机，各自投放 $1$ 枚烟幕弹，共同对来袭的 $"M1"$ 导弹实施干扰 。本题的核心是为这3架无人机分别设计一套包含飞行方向、速度、投放点和起爆点的最优策略 ，旨在最大化由这3枚分散部署的烟幕弹对 $"M1"$ 所造成的总有效遮蔽时长 。

  #strong()[问题5]: 设计一个全局最优的烟幕投放策略，以最大化所有烟幕弹对所有真目标的总有效遮蔽时间 。此策略不仅需要决定每架无人机的飞行方案（航向与速度），还需要解决一个复杂的分配问题：指派哪几架无人机、在何时、何地、投放多少枚烟幕弹，去分别应对哪枚来袭导弹。

#pagebreak()

= 问题分析

== 问题1的分析

问题1的分析旨在基于给定的固定参数，通过动态仿真和几何判断求解总有效遮蔽时长 。首先，需根据无人机与导弹的初始状态及运动规则，建立各自的轨迹方程，并结合投放与引信时间，精确计算出烟幕弹的投放点与起爆点坐标 。随后，在烟幕云团生效的20秒时间窗口内，通过连续检验连接导弹与真目标圆柱体的视线是否与匀速下沉的烟幕球体相交这一几何条件，来判定每一时刻的遮蔽状态。最终，通过对所有满足遮蔽条件的离散时间进行累加，即可得到总有效遮蔽时长。

== 问题2的分析

问题2的分析核心是构建一个以总有效遮蔽时长最大化为目标的优化模型，用以求解无人机FY1的最优投放策略，其决策变量包括无人机的飞行速度、飞行方向角、烟幕弹的投放时间及引信时间。该问题的目标函数（总遮蔽时长）是非线性的的，没有显式解析式，决策变量数目较少的连续性变量。针对此类优化问题，采用粒子群优化算法（Particle Swarm Optimization, PSO）进行全局寻优。该算法能够有效地平衡全局探索（Exploration）与局部开发（Exploitation），适合在本项目这种目标函数值需要通过大量仿真计算、无法求导的复杂非线性空间中，高效地搜索最优策略组合。#cite(<ding2022python>)

== 问题3的分析

问题3将单点干扰任务升级为多点、时序协同干扰的优化问题。其核心是为单架无人机 $"FY1"$ 规划一个包含三次投放行为的最优策略，旨在最大化三枚烟幕弹对导弹M1所形成的总有效遮蔽时长（即三个遮蔽时间区间的并集）。该问题的决策变量扩展为一个八维向量，包含无人机统一的飞行速度与方向，以及三枚弹各自独立的投放与引信时间 。问题的复杂性不仅体现在决策维度的增加，更在于引入了“两次投放间隔需大于等于 $1$ 秒”的关键时序约束，使得三次投放行为相互耦合 。同时，目标函数也变为对多个可能重叠的时间区间求并集总时长，计算更为复杂。因此，该问题需要在满足特定时序约束的高维空间中，借助智能优化算法寻找最优的协同投放策略 。

== 问题4的分析

问题4将优化任务从单机作战升级为多机协同干扰，要求为三架无人机（$"FY1, FY2, FY3"$）分别规划最优投放策略，以最大化三枚烟幕弹对导弹 $"M1"$ 形成的有效遮蔽时长并集 。该问题本质上是一个高维度的多智能体协同优化问题，其决策变量为一个包含全部三架无人机策略参数的十二维向量 。核心挑战在于，三架无人机从各不相同的初始位置出发，其决策相互耦合，需要在广阔的十二维解空间中寻找最优的协同策略 。由于直接进行全局寻优面临“维度灾难”与计算成本过高的困境，本解法采用了一种分阶段的混合优化策略：首先通过贪心算法序列化构建一个高质量的近似解，再以此为起点进行全局联合精调，从而在保证解质量的同时，显著提升了在高维空间中的搜索效率 。

== 问题5的分析

问题5是一个全局性的多智能体、多目标协同优化问题，其决策空间扩展至 $40$ 维，带来了巨大的计算挑战。为应对由此产生的“维度灾难”，我们采用协同进化（Cooperative Co-evolution）算法 。该算法遵循“分而治之”的策略，将庞大的全局问题分解为 $5$ 个与各无人机关联的、更易于处理的 $8$ 维子问题并独立进化 。在评估某一无人机的候选策略时，算法会将其与其余四架无人机的当前最优策略组合成一个完整的全局方案进行评估 。通过这种“合作评估”的方式，在降低问题维度的同时有效引导全局解的协同寻优。

= 模型假设

 1. *质点假设*：将无人机、来袭导弹、烟幕干扰弹均视为质点，忽略其物理尺寸与形态。
 2. *瞬时动作假设*：无人机调整飞行状态以及烟幕弹起爆形成云团的过程均在瞬间完成。
 3. *理想弹道假设*：烟幕弹脱离无人机后，只受恒定重力作用做抛体运动，忽略空气阻力。
 4. *理想环境假设*：任务空域为无风、无其他气象干扰的均匀重力场，重力加速度 $g$ 取 $9.8 text("m/s")^2$，同时忽略地球曲率。
 5. *运动独立性假设*：各个导弹，无人机，干扰但和烟幕云团的运动相互独立，互不干扰。


#pagebreak()
 
= 符号说明

#figure(
  table(
    columns: 4,
    align: center + horizon,
    stroke: none,
    table.hline(),
    table.header(
      table.cell("符号"),
      
      table.cell("意义"),

      table.cell("单位"),
      table.cell("备注"),
    ),
    table.hline(stroke: 0.4pt),
    [$"M"i$],[导弹 $"M"i$],[/],[$i=1,2,3$],
    [$"FY"i$],[无人机 $"FY"i$],[/],[$i=1,2,3,4,5$],
    [$"P"$],[烟幕干扰弹],[/],[/],
    [$"C"$],[云团中心],[/],[/],
    [$arrow(x)$],[决策变量组合成的决策向量],[/],[/],
    [$arrow(F)$],[无人机的决策向量],[/],[/],
    [$t$],[时间],[$"s"$],[警戒雷达发现导弹时开始计时],
    [$t_("drop")$],[无人机投放烟幕干扰弹的时间],[$"s"$],[警戒雷达发现导弹时开始计时],
    [$t_("det")$],[烟幕干扰弹起爆时间],[$"s"$],[警戒雷达发现导弹时开始计时],
    [$t_("m")$],[导弹击中假目标的时间],[$"s"$],[警戒雷达发现导弹时开始计时],
    [$T_("total")$],[有效遮蔽时间],[$"s"$],[/],
    [$Delta t$],[将时间序列进行离散化的步长],[$"s"$],[/],
    [$Delta t_"det"$],[干扰弹从投放到起爆结果的时间],[$"s"$],[/],
    [$Delta t_"drop"$],[投放干扰弹的时间间隔],[$"s"$],[/],
    [$arrow(P)_X (t)$],[$t$ 时刻对象 $X$ 的位置矢量],[$"m"$],[三维向量，$X="M"i,"FY"i,"P","C"$],
    [$arrow(P)_("drop")$],[投放干扰弹的位置矢量],[$"m"$],[三维向量],
    [$arrow(P)_("det")$],[干扰弹起爆的位置矢量],[$"m"$],[三维向量],
    [$arrow(T)$],[真目标中心的位置矢量],[$"m"$],[三维向量，题中 $arrow(T)=(0,200,5)$],
    [$d(t)$],[$t$ 时刻云团中心到导弹与真目标连线所连成的线段之间的最短距离],[$"m"$],[/],
    [$H_X$],[无人机 $X$ 的高度],[$"m"$],[$X="FY"i$],
    [$R_("C")$],[烟幕云团的半径],[$"m"$],[题中 $R_"C"=10$],
    [$arrow(V)_X$],[对象 $X$ 的速度矢量],[$"m/s"$],[三维向量，$X="M"i,"FY"i,"P","C"$],
    [$V_X$],[对象 $X$ 的速度大小],[$"m/s"$],[三维向量，$X="M"i,"FY"i,"P","C"$],
    [$arrow(g)$],[重力加速度矢量],[$"m/s"^2$],[三维向量],
    [$g$],[重力加速度大小],[$"m/s"^2$],[取 $g=9.8$],
    
    table.hline()
  ),
  caption: ""
)

#pagebreak()


= 模型的建立与求解

== 问题1的模型建立与求解

=== 建模思路

问题1要求计算无人机 $"FY"1$ 投放单枚烟幕弹对来袭导弹 $"M"1$ 的有效遮蔽总时长。这是一个具有确定性参数的物理仿真问题，需要模拟各对象的空间运动，并根据几何关系烟幕团何时何地能有效阻断导弹与目标之间的视线。

我们选择建立空间运动学模型来描述无人机、导弹和烟幕弹的轨迹。通过各自的初始状态和运动规则，推导出它们随时间变化的位矢方程。随后，构建几何遮蔽模型，用于判断在任意时刻，烟幕云团是否能有效遮蔽导弹与真目标之间的视线。为了计算有效遮蔽时间，我们采用时间累积模型，用离散化的方式计算，以保证可行性。

=== 模型的建立 
*A. 空间运动学模型*

根据题目条件与运动学知识，建立无人机、导弹和烟幕弹的运动学模型，推导出各自的轨迹方程如下： \

导弹 $"M"1$ 匀速沿直线飞向假目标，直到 $t_"m"$ 时刻击中假目标，飞行速度为 $V_("M"1)$， 则导弹 $"M"1$ 的位矢方程
$ arrow(P)_("M"1)(t)=arrow(P)_("M"1)(0) + t arrow(V)_("M"1)quad(0<=t<=t_"m") $
其中$ arrow(V)_("M"1) = V_("M"1) (arrow(P)_("M"1)(0)) /(|arrow(P)_("M"1)(0)|) $
$ |arrow(P)_("M"1)(0)| = V_("M"1) t_"m" $

无人机 $"FY"1$ 沿直线飞向假目标，飞行速度为 $V_("FY"1)$，经过 $t_("drop")$ 后投放干扰弹于位置 $arrow(P)_("drop")$,则 $ arrow(P)_("drop") = arrow(P)_("FY"1 )(t_("drop"))=arrow(P)_("FY"1 )(0)+t_("drop")arrow(V)_("FY"1) $
记 $x_("FY"1),y_("FY"1)$ 分别为 $arrow(V)_("FY"1)$ 在 $x,y$ 方向上的分量，则
$ arrow(V)_("FY"1) = V_("FY"1) ( (x_("FY"1),y_("FY"1),0) ) /sqrt(x_("FY"1)^2+y_("FY"1)^2) $
烟幕弹（记为 $"P"$）被抛出后做初速度为 $arrow(V)_("FY"1)$ 的平抛运动，则起爆位置 $ arrow(P)_("det")= arrow(P)_("P")(t_("det"))=arrow(P)_("drop")+ (t_("det")-t_("drop"))arrow(V)_("FY"1) +(t_("det")-t_("drop"))^2/2 arrow(g) $

起爆后，烟幕云团中心（记为 $"C"$）以 $arrow(V)_("C")$ 匀速下落，则 $"C"$ 的位矢方程 $ arrow(P)_("C") (t)=arrow(P)_("det")+(t-t_("det"))arrow(V)_("C")  quad (t_"det"<=t<=t_"m" ) $




*B. 几何遮蔽模型* \

本模型用于在任意时刻 $t (t>=t_det)$ 判断导弹 $"M"1$ 与真目标圆柱体之间的视线是否被烟幕云团遮蔽。 \

首先计算出云团中心到导弹与真目标连线所连成的线段之间的最短距离 $d(t)$。

设真目标中心为 $arrow(T)$，计算投影比例因子 $ k= (arrow(m) dot arrow(n)) /(|arrow(n)|^2) $
其中
$ arrow(m) = arrow(P)_("C")(t)- arrow(P)_("M"1)(t) $
$ arrow(n) = arrow(T)- arrow(P)_("M"1)(t) $

根据 $k$ 的大小，由几何知识
$ d(t)=cases(|arrow(m)| "           if" k <0,sqrt(|arrow(m)|^2+|k arrow(n)|^2) "  if" 0<=k<=1,|arrow(n)| "            if" k>1) quad (t_("det")<=t<=min{t_"m",t_"det"+20}) $

将目标视为质点时，可通过以下方式判断是否为有效遮蔽：\
若计算出的最短距离 $d(t)$ 满足： $ d(t) <= R_"C" $则判定为有效遮蔽。\
*C. 时间累积模型*

最终的遮蔽时长即为区间 $[t_"det",min{t_"m",t_"det"+20}]$ 中满足条件的区间总长度，即有效遮蔽时长$ T_"total"=integral_(t_"det")^(min{t_"m",t_"det"+20}) lambda "d"t $
其中 $ lambda=cases(1quad"if" d(t)<=R_"C",0quad"if" d(t)>R_"C") $
这是一个连续型变量的积分问题，不易求解，考虑区间分割成若干小份，转化为离散型问题。取步长为 $Delta t$，则所求有效遮蔽时长 $ T_("total")=sum_(d(t_("det")+i Delta t)<=R_"C") Delta t $
当 $Delta t$ 足够小时，可以得到较为准确的结果。 



=== 问题结果的求解

根据上述分析，我们采用一个时间驱动的循环进行计算。这个循环从烟幕起效的初始时刻 $t_("det")$ 开始，以固定的步长 $Delta t$ 向前推进，直到 $t_("")$ 结束。在循环每一次迭代中，程序都模拟了一个特定时间点 $t$ 的“快照”，并执行以下操作： \
*A. 更新系统状态：*

根据空间运动学模型计算出 $t$ 时刻 云团中心的位置 $arrow(P)_"C"$ 和导弹的位置 $arrow(P)_("M"1)$。\

#pagebreak()
*B. 判断遮蔽条件：*

当该时刻 $t$ 所有关键点的位置都确定后，根据空间遮蔽模型计算出 $d(t)$ 并将其与 $R_("C")$ 进行比较，判断是否构成有效遮蔽。\
*C. 时间累加计算：*

若当前时刻满足有效遮蔽的条件，则将步长 $Delta t$ 累加到答案 $T_"total"$ 中。


因此由题意知 $arrow(P)_("M"1)(0)=(20000,0,2000),arrow(P)_("FY"1)(0)=(17800,0,1800),V_("M"1)=200,V_("FY"1)=120,t_"drop"=1.5,t_"det"=1.5+3.6=5.1$ ，将真目标视为质点，取真目标中心作为真目标的坐标 $arrow(T) = (0,200,5)$，取步长 $Delta t=0.01$ 代入上述数据运行求解。



#appendixx( "问题 1 求解伪代码",
 $ \ t<-t_"det", T_"total"<-0, Delta t<-0.01 \ "while "t<= t_"m" \ "    if "d(t)<=R_("C") \ "        "T_("total")<-T_("total")+Delta t \ "    end" \ "    " t <-t+Delta t \ "end"$  
)


===  结果输出与结论分析 

基于上述模型和求解方法，利用 Python 编程进行计算得 $ T_"total"=1.43 $

在问题1给定的固定策略下（即无人机以 $120"m/s"$ 的速度朝向假目标等高飞行，在 $1.5"s"$ 时投弹，$3.6"s"$ 后引爆），无人机 $"FY"1$ 投放的单枚烟幕干扰弹对来袭导弹 $"M"1$ 的总有效遮蔽时长为 $1.43"s"$。

有效遮蔽区间与视线与云团中心距离结果示意图如下：


#figure(
  image("asset1/5.1.2.B.png",height:139pt),
  caption: [
    视线与云团中心距离与有效遮蔽区间示意图
  ]
)
\

为了更直观地展示该固定策略在空间上的战术布局，我们将烟幕弹的起爆点与需保护的目标进行了三维与二维可视化，如下图所示。

#figure(
  image("asset1/5.1.2.png",height: 250pt),
  caption: [
    问题1运动与遮蔽三维示意图
  ]
)


#figure(
  
  image("asset1/5.1.4.png",height:250pt ),
  caption: [
    问题1运动与遮蔽二维示意图
  ]
)

分析该图可知，在烟幕起爆后的有效期内，仅有一个非常短暂的时间窗口，烟幕云团的轨迹恰好与高速移动的导弹视线在空间上发生重叠，使得最短距离小于 $10"m"$ 的有效半径，从而形成遮蔽。在其余大部分时间里，烟幕云团与导弹视线均“擦肩而过”，无法形成有效拦截。


== 问题2的模型建立与求解

=== 模型思路

问题2的核心任务是在无人机 $"FY"1$ 投放单枚烟幕弹干扰导弹 $"M"1$ 的条件下，求解一个最优投放策略，以使有效遮蔽时长最大化。该策略的决策变量包括无人机的飞行速度、飞行方向角、烟幕弹的投放时间以及引信时间。因此，我们需要建立一个单目标、连续型、非线性、多变量的优化模型。


=== 决策变量与目标函数

根据题⽬要求，我们确定了四个核⼼决策变量，它们共同构成了⼀套完整的投放策略
$ arrow(x)=(V_("FY"1),theta,t_("drop") , t_("det")) $

由问题1的分析可知，$T_"total"$ 可由 $arrow(x)=(V_("FY"1),theta,t_("drop") , t_("det"))$ 唯一确定，即 $ T_"total"=f(arrow(x))=f(V_("FY"1),theta,t_("drop") , t_("det")) $
我们的优化⽬标是最⼤化总有效遮蔽时⻓ $T_"total"$，即
$ "Maximize" T_("total") =f(V_("FY"1),theta,t_("drop") , t_("det")) $



=== 约束条件 <intro>
1. 无人机飞行速度约束 $ 70<=V_("FY"1)<=140 $
2. 飞行方向角约束 $ 0 <= theta < 2 pi $ 
3. 时间非负约束 $ t_("det") - t_("drop")>=0 $ $  t_("drop") >= 0 $  
4. 时间有效约束\ 研究时间应在导弹击中假目标之前，故 $ t_"det"<=t_"m" $
5. 有效拦截⾼度约束\ 该约束确保烟幕弹在起爆时，其形成的云团最⾼点不低于 $z=0$ 平⾯，从⽽保证其具备拦截⾼处视线的可能性。即$  z_("det")+R_"C">=0 $\其中 $z_("det")$ 是起爆点的 $z$ 坐标。设⽆⼈机 $"FY"1$ 投放⾼度为 $H_("FY1")$，烟幕弹作平抛运动，因此$ z_("det")=H_("FY"1) - frac(1,2) g ( t_("det")-t_("drop"))^2 $解得$ t_"det"-t_"drop"<=sqrt((2(H_("FY"1)+R_"C"))/g) $令 $ t_"impact" = sqrt((2(H_("FY"1)+R_"C"))/g) $



=== 问题求解算法分析与选择

首先，为便于计算，将决策变量转化为 $(V_("FY"1),theta,t_("drop") , Delta t_("det"))$，其中$ Delta t_("det") = t_"det"-t_"drop" $则问题转化为： $ "Maximize" T_("total") =f(V_("FY"1),theta,t_("drop") , Delta t_("det")) \ s.t.quad cases(70<=V_("FY"1)<=140,0<=theta<2pi,t_("drop")>=0,0<=Delta t_("det")<=t_("impact")=sqrt((2(H_("FY"1)+R_"C"))/g),t_("drop")+Delta t_("det")<=t_("m")) $
接下来计算 $T_"total"=f(V_("FY"1),theta,t_("drop") , Delta t_("det"))$。
与问题1类似，其中 $ arrow(V)_("FY"1)=V_("FY"1)(cos theta,sin theta ,0) $另外根据题意有 $H_("FY"1)=1800$ 其它参数与计算过程与问题1相同，代入问题1程序即可求出任意策略 $(V_("FY"1),theta,t_("drop") Delta t_("det"))$ 所对应的有效遮蔽时间 $T_"total"$。

由上述模型可知，该优化问题具有决策变量数量较少、目标函数无显式解析表达、目标函数非线性与非凸性的特点，因此我们我们选用粒子群优化 （Particle Swarm Optimization, PSO）算法来求解该优化问题。

PSO算法通过模拟鸟群中个体（粒子）的协作与竞争来寻找最优解。每个粒子在搜索空间中代表一个潜在的解决方案，并根据自身的飞行经验（个体最优 pbest）和群体的共享经验（全局最优 gbest）来调整自己的速度和位置。粒子们在解空间中“飞行”，不断更新 pbest 和 gbest，最终收敛到最优解或接近最优解。

PSO的全局搜索机制使其能够有效应对目标函数的非线性和非凸性，增加找到全局最优解的可能性。此外，PSO不依赖梯度，非常适合这种“黑箱”优化问题。因此，粒子群优化算法的特点与本问题的优化模型高度契合。

结合目标函数的计算与PSO算法即可计算出最大有效遮蔽时间和最有策略。


=== 结果输出与结论

根据上述模型与算法进行编程计算，最终收敛得到一组最优投放策略参数组合。该最优策略为：无人机 $"FY"1$ 以 $70 "m/s"$ 的速度，沿方向角 $8.76 degree$ 飞行，在任务开始后 $0$ 秒时投放烟幕弹，并设定引信时间为 $1.04"s"$ ,投放点坐标为 $(17800,0,1800)$,⼲扰起爆点坐标为 $(1781.89,11.33,1794.70)$ 执行此策略，最终实现了对导弹M1长达 $4.82"s"$ 的有效遮蔽。

值得注意的是，最优的策略并不是唯一的，下面给出部分最优策略：

#figure(
  table(
    columns: 5,
    align: center + horizon,
    stroke: none,
    table.hline(),
    table.header(
      table.cell(rowspan: 2, [$V_("FY1")$]),
       table.cell(rowspan: 2, [ $theta$]), 
       table.cell(rowspan: 2, [$t_("drop")$ ]),
       table.cell(rowspan: 2, [ $Delta t_det$]),
       table.cell(rowspan: 2, [$T_"total"$]),
    ),
    table.hline(stroke: 0.4pt),
   [70.07], [8.91], [0.00], [1.04], [4.82],
  [70.00], [8.78], [0.00], [1.05], [4.82],
  [89.03], [7.82], [0.00], [0.94], [4.82],
  [81.10], [8.39], [0.00], [0.97], [4.82],
  [140.00], [5.28], [0.88], [0.00], [4.82],
    table.hline()
  ),
  caption: ""
)

== 问题3的模型建立与求解

=== 模型思路

问题3相比问题2而言主要模型基本一致，但是由于干扰弹的数目增加，以及投放间隔的限制，对决策变量进与约束条件进行重新设计。

=== 决策变量的设计

由于⽆⼈机的⻜⾏策略（速度和⽅向）对3枚弹是统⼀的，⽽每枚弹的投放和起爆时机是独⽴的，初步
看我们有 $8$ 个决策变量。但考虑到“投放间隔⾄少为 $1"s"$”的约束，直接优化绝对投放时间 $(t_("drop1"),t_("drop2"),t_("drop3"))$ 会使约束处理变得复杂。
为了更优雅地处理这个耦合约束，我们对决策变量进⾏了重新设计：我们不直接优化后两枚弹的绝对投放时间，⽽是优化它们相对于前⼀枚弹的投放间隔。
由此，我们最终确定了 $8$ 个独⽴的决策变量，构成⼀个完整的策略向量 
$ arrow(x) = (V_("FY"1),theta,t_("drop1"),Delta t_("drop2"),Delta t_("drop3"),Delta t_("det1"),Delta t_("det2"),Delta t_("det3")) $

通过这种设计，复杂的耦合约束 $Delta t_("drop",i+1)=t_("drop",i+1)−t_("drop",i)≥1$ 就被转化为了对新变量 $Delta t_("drop",i+1)$ 的⼀个简单的边界约束 $Delta t_("drop",i+1)>=1(i=1,2)$。

=== ⽬标函数：遮蔽时⻓的并集计算

优化⽬标是最⼤化总有效遮蔽时⻓ $T_"total"$。与前面的问题不同的是，这个时⻓是3个烟幕云团遮蔽时间段的并集的总长度，而不是简单相加。

首先分别计算三个云团中心到导弹与真目标连线所连成的线段之间的最短距离 $d_i (t)$，计算方法与问题1相同。
对于某一时刻 $t$，能够有效遮挡意味着至少有一个云团能够有效遮挡，即
$ exists i in {1,2,3} ,d_i (t)<=R_"C"quad (t_("drop"1)<=t<=t_"m") $
同样采用离散化策略

 $ T_"total"=sum_(exists i in {1,2,3},d_i (t_("drop"1)+j Delta t)<=R_"C") Delta t $

#pagebreak()

=== 约束条件与推导

对于问题3，基本的约束条件与问题2相同。此外，还需满足投放间隔约束 $ Delta t_("drop",i) >=1quad (i=2,3) $


=== 问题求解

经过上述讨论，问题可以表述为 $ "Maximize" T_("total") =f(V_("FY"1),theta,t_("drop1"),Delta t_("drop2"),Delta t_("drop3"),Delta t_("det1"),Delta t_("det2"),Delta t_("det3")) \ s.t.quad cases(70<=V_("FY"1)<=140,0<=theta<2pi,t_("drop"1)>=0,0<=Delta t_("det",i)<=t_("impact")=sqrt((2(H_("FY"1)+R_"C"))/g)quad(i=1,2,3),t_("drop"3)+Delta t_("det"3)<=t_("m"),Delta t_("drop",i)>=1quad (i=2,3)) $ \

因此，在计算 $f$ 时与前面的问题类似，只需在判断是否遮蔽时对三团烟幕进行判断，只要至少有一团烟幕能够有效遮挡，就计入到总时间中。

最终以伪代码的形式呈现如下：
#appendixx( "问题3目标函数求解伪代码",
 $ \ t<-t_"det1", T_"total"<-0, Delta t<-0.01 \ "while "t<= t_"m" \ "    if "exists i in {1,2,3} ,d_i (t)<=R_"C" \ "        "T_("total")<-T_("total")+Delta t \ "    end" \ "    " t <-t+Delta t \ "end"$  
)\

该优化模型特点与问题2类似，因此可以沿用问题 3 中使用的粒子群算法（PSO）。但是由于决策变量数目的增加，我们需要在计算过程中进行改进与优化。

为提高收敛效率与效果，我们根据问题逻辑采用了启发式约束与搜索空间剪枝策略，对搜索空间进行了启发式剪枝。经过暴力搜索及多次运行智能优化算法，缩小了 $theta$ 范围到 $[330degree,360degree]$ 以及 $[0,60degree]$。

最后，结合修改后的目标函数计算方式与优化后的粒子群算法对该优化模型进行计算。


// 

=== 问题求解结果与结论

/*综上所述，对于单架无人机使用3枚干扰弹拦截单枚导弹的问题，最优策略并非将三枚弹全部利用，而是一种资源集约化的“瞬时闪电部署”模式。该模式要求无人机以高速沿精确的近东方位飞行，并在任务开始的前1秒内，以零延迟、最小间隔的方式连续部署并引爆两枚干扰弹。模型分析表明，在该策略下，第三枚干扰弹已成为冗余资源，无法为总遮蔽时长带来有效增益。*/

针对问题3的单机多弹协同干扰任务，我们基于粒子群优化算法对所构建的八维决策变量模型进行了求解。经过充分的迭代寻优，我们计算了最优策略（计算结果保存在result1.xlsx中），并确定了该策略下的最大有效遮蔽时长$ T_("total")=6.44 $计算过程表明，该高维优化问题的解并非唯一的孤立点，而是在最优解附近形成了一个包含多组高质量策略的“平台区”。这意味着可以通过略微不同的飞行与投弹参数组合，同样达到最优的遮蔽效果。下表展示了部分能够实现最大遮蔽时长的代表性策略组合：

#figure(
  table(
    columns: 10,
    align: center + horizon,
    stroke: none,
    // 顶部横线
    table.hline(),
    // 表头
    table.header(
      table.cell("序号"),
      table.cell([ $V_("FY"1)$]),
      table.cell([ $theta$]),
      table.cell([$t_("drop1")$]),
      table.cell([$Delta t_("drop2")$]),
      table.cell([$Delta t_("drop3")$]),
      table.cell([$Delta t_("det1")$]),
      table.cell([$Delta t_("det2")$]),
      table.cell([$Delta t_("det3")$]),
      table.cell([$T_"total"$]),
    ),
    // 表头下方的细线
    table.hline(stroke: 0.4pt),
    // 表格数据内容
    [1], [120.71], [6.96], [0.00], [1.00], [2.15], [0.00], [0.00], [0.00], [6.44],
    [2], [112.09], [7.86], [0.00], [1.00], [12.29], [0.00], [0.00], [0.00], [6.44],
    [3], [109.36], [8.65], [0.00], [1.00], [1.00], [0.00], [0.00], [0.00], [6.44],
    [4], [120.33], [7.08], [0.00], [1.00], [4.32], [0.00], [0.00], [6.99], [6.44],
    [5], [102.58], [9.10], [0.01], [1.00], [6.56], [0.00], [0.00], [0.00], [6.44],
    // 底部横线
    table.hline(),
  ),
  caption: [问题3：部分高效策略组合参数]
)
通过对结果的分析表明，较优的策略中，第三枚干扰弹往往难以发挥作用，进一步分析其原因可知，无人机飞行速度较慢，导弹飞行速度较快，当第三枚干扰弹投下时，导弹已经更为靠近目标，因此第三枚干扰弹难以对导弹产生影响。

== 问题4的模型建立与求解

=== 模型思路

本题模型在继承前述问题所建立的核心模型框架基础上，针对多机协同场景进行了适应性调整。本问题的关键区别与核心调整在于初始条件的异构性：三架无人机的初始高度各不相同，导致其各自的等高度飞行处于不同海拔平面。这一差异将直接影响每枚烟幕弹的投放高度，进而改变其抛体运动轨迹与时间，是进行协同策略优化时必须考虑的关键独立初始条件。

=== 决策变量、目标函数与约束条件

用 $arrow(F)_i=(V_("FY"i),theta_i,t_("drop",i),Delta t_("det",i))$ 表示无人机 $"FY"i$ 的决策 $(i=1,2,3)$，则总的决策变量可以表示为 $arrow(x) = (arrow(F)_1,arrow(F)_2,arrow(F)_3)$


目标函数为总的遮蔽时长 $T_"total"=f(arrow(x))=f(arrow(F)_1,arrow(F)_2,arrow(F)_3)$。
与问题3类似，总的遮蔽时⻓为 $3$ 个烟幕云团遮蔽时间段的并集的总长度。分别计算三个无人机产生的云团中心到导弹与真目标连线所连成的线段之间的最短距离并判断是否遮蔽，若至少有一个云团能够遮蔽，则计入有效遮蔽时长。


基本约束条件与问题2相同。

综上，问题可表述为 $ "Maximize" T_("total") =f(arrow(F)_1,arrow(F)_2,arrow(F)_3) \ s.t.quad cases(70<=V_("FY"i)<=140,0<=theta_i<2pi,t_("drop",i)>=0,0<=Delta t_("det",i)<=t_("impact",i)=sqrt((2(H_("FY"i)+R_"C"))/g),t_("drop",i)+Delta t_("det",i)<=t_("m")) quad(i=1,2,3) $


=== 问题求解

针对该问题的多无人机协同优化场景，其决策变量由三架无人机各自的飞行与投放参数共同构成，形成了一个十二维的高维连续解空间。随着决策变量维度从单机任务的四维跃升至十二维，解空间的体积呈指数级增长。这使得高质量解在广阔的搜索空间中变得极其稀疏，朴素PSO算法的搜索效率急剧下降，难以有效探索并找到最优解。此外，为确保足够的搜索覆盖率以应对高维度问题，朴素PSO算法需要大幅增加种群规模和迭代次数，这会带来巨大的计算资源消耗和时间成本，使得求解过程效率低下 #cite(<si2015>)。



考虑到三架⽆⼈机作为“独⽴”决策主体的特性，以及直接全局优化⾯临的挑战，我们设计并采⽤了⼀种更先进、更符合逻辑的混合优化策略——分阶段贪⼼与最终联合优化相结合的算法。该⽅法的核⼼思想是“化整为零，先分后合”，先通过分步求解找到⼀个⾼质量的近似解，再以此为基础进⾏全局精调。

该方法分为以下两步：

*A. 分阶段贪⼼优化 (Staged Greedy Optimization) *

将⼀个复杂的12维问题，分解为⼀系列更简单、更易于处理的4维⼦问题，模拟⼀个智能的、循序渐进的战术决策过程。我们使⽤经过优化的粒⼦群算法（PSO）作为每个⼦阶段的核⼼优化引擎。

具体地，先按照问题2的求解方法独立地计算三架无人机的最大有效遮蔽时长，
即 $ "Maximize" T_i=f(arrow(F)_i) quad (i in{1,2,3}) $然后找出其中作用有效遮蔽时长最长的无人机，不妨设是无人机 $"FY"m$ 将其的策略 $arrow(F)_("best",m)$ 固定，在此基础上计算其余无人机与无人机 $"FY"m$ 组合后的有效遮蔽时长，即
$ "Maximize" T_i=f(arrow(F)_("best",m),arrow(F)_i) quad(i in{1,2,3}-{m}) $ 不妨设此时使遮蔽时长最大的无人机为 $"FY"n$，对应最佳策略 $arrow(F)_("best",n)$，固定其策略，最后计算第三架无人机的组合的最优策略，即 $ "Maximize" T_i =f(arrow(F)_("best",m),arrow(F)_("best",n),arrow(F)_i)quad (i in{1,2,3}-{m,n})


$

\

*B. 最终联合优化 (Final Joint Optimization)*

分阶段贪⼼算法能够快速地为我们找到⼀个质量⾮常⾼的12维近似解。但由于其“贪⼼”的本质（每⼀步都做局部最优选择），这个解未必是真正的全局最优解，因此选择最终联合优化进行全局精调。

我们启动⼀个标准的、全维度（12维）的PSO优化器。其关键在于，我们将贪⼼算法得到的12维解作为这个全局优化器的*“种⼦”*（即初始种群中的最优个体），⽽不是让算法从完全随机的状态开始搜索。

这个阶段相当于以⼀个极佳的初始点，在最优解附近进⾏⼀次⾼强度的、全局协同的精细化搜索，能够在不耗费⼤量时间的情况下，进⼀步提升解的质量，找到更优的协同策略。



=== 求解结果与分析

根据上述分析，经过编程计算，得到了本题背景下的最优策略（具体数据保存在result2.xlsx中），在此策略下，所能达到的最大有效遮蔽时长 $ T_("total")=14.9 $
将该策略下各个事件按时间序列作图如下：

#figure(
  image("asset4/gantt.png",width: 500pt),
  caption: [任务时序和遮蔽效果图]
)
由上图分析可知，该最优策略通过控制三枚干扰弹先后起爆，尽量使烟幕的遮挡时间没有重叠，较为高效地实现了干扰。

该协同策略的三维示意图如下：

#figure(
  image("asset4/3d.png"),
  caption: [最优协同策略三维轨迹示意图]
)

== 问题5的模型建立与求解

=== 模型思路

本题模型需要同时分析 $5$ 架无人机，$15$ 枚干扰弹，$3$ 枚导弹。运动学模型，决策变量的设计均可沿用前面的分析过程。与之前问题不同的是，本题需要考虑对三枚导弹的有效遮蔽，目标函数的设计有所不同，此外，本题决策变量的数目大大增加，需要选取更加高效合理的算法进行求解。

=== 决策变量与约束条件

对于每架无人机，其决策变量为一个八维向量 $ arrow(F)_i=(V_("FY"i),theta_i,t_("drop1",i),Delta t_("drop2",i),Delta t_("drop3",i),Delta t_("det1",i),Delta t_("det2",i),Delta t_("det3",i)) $

则总的决策变量为
$ arrow(x)=(arrow(F)_1,arrow(F)_2,arrow(F)_3,arrow(F)_4,arrow(F)_5) $

对于每一架无人机，其约束条件与问题 $3$ 相同。

=== 目标函数

实际作战中，我们希望遮蔽尽量多的导弹，遮蔽尽量多的时间，因此将目标函数设置为对三枚导弹的有效遮蔽时长之和，即
$ T_"total"=T_"total1"+T_"total2"+T_"tota3"=f(arrow(x)) $

=== 模型求解

对于本题的模型，决策变量的数量极大，为了得到高效合理的结果，我们采用协同进化算法（Cooperative Co-evolution）进行计算。

该算法的核心是“分工进化，合作评估”。它将一个庞大的 $40$ 维问题，分解为 $5$ 个独立的、更易于处理的 $8$ 维子问题（每个子问题对应一架无人机）。我们为每架无人机建立一个独立的子种群，专门负责进化其自身的 $8$ 个策略参数。

在评估某个子种群（例如 $"FY"1$ 的种群）中一个“候选策略”的好坏时，算法会从其他四个子种群中，各自挑选出它们当前最优的策略，将它们临时组合成一个完整的 $40$ 维策略，然后计算这个“临时战队”的总得分。这个总得分，就是 $"FY"1$ 这个“候选策略”的适应度。

=== 求解结果与分析

根据上述分析，进行编程计算可得得到最优策略（保存在result3.xlsx中），在改策略下总有效遮蔽时间 $ T_"total"=21.9 $将导弹投放流程按时序作图可得
#figure(
  image("figures/69875d1464dc314d6d8b03209d74da1b.png",height:300pt),
  caption: [投放时序，烟幕有效期与导弹遮蔽区间]
)
从图中我们可以清晰的看出各个飞机投放干扰弹的时间和有效遮蔽时长分布。

同时我们还统计了该策略下对每枚导弹的遮蔽时长以及每架无人机的贡献。

#figure(
  grid(
    columns:2,
    gutter:2pt,
    image("figures/4ebf04331bb2eef8fe9f2241deb45176.png",width:auto),
    image("figures/4445553cc5df667a405a6b94a1fd3f09.png",height: 160pt),
    text("（a）各导弹有效时间分布",size:8pt),text("（b）每架无人机的贡献",size:8pt)
  ),
  caption: [各导弹有效时间分布和每架无人机贡献对比]
)
从上图可知，在该策略下主要遮蔽目标为 $"M1"$，而各架无人机均有所贡献，体现了协同作战策略的高效性。

#figure(
  image("figures/f2f450d269c197e05b531c8f830be707.png",height:350pt),
  caption: [最优策略下的三维示意图]
)

#pagebreak()

= 模型的检验与分析

== 误差分析

本模型的误差主要源于将真目标视为质点，而真实的目标为圆柱所带来的误差。该误差主要存在于计算 $ T_"total" = f(V_("FY"i),theta_i,t_"drop",Delta t_"det") $的过程中。

我们对问题1-3将真目标视为质点和圆柱的结果进行比较。其中计算圆柱时，我们通过在圆柱表面随机取大量点，判断是否全部被遮蔽的方式计算。计算与比较结果如下：

#figure(
  image("figures/f3.png",height: 170pt),
  caption: [“真目标”集合模型假设的误差分析]
)

由图可知，将目标视为质点带来的误差并不大且在可以接受的范围内，因此为了平衡计算效率和精度，将目标视为质点具有一定的合理性。

== 灵敏度分析

=== 初始条件分析

在本问题中，主要的初始条件有烟幕云团有效半径 $R_"C"$，导弹飞行速度 $V_"M"$，以及最小投放间隔时间 $min{Delta t_("drop",i)}$。我们选取问题3对这几个变量进行灵敏度分析。

=== 烟幕云团有效半径

#figure(
  image("figures/sensitivity_smoke_radius.png",width:300pt),
  caption: [烟幕有效半径对结果影响]
)
由图可以看出烟幕有效半径越大，最优遮蔽时长越长。当半径达到一定程度，遮蔽时长变化不大。

=== 导弹飞行速度

#figure(
  image("figures/sensitivity_missile_speed_2.png",width:300pt),
  caption: [导弹飞行速度对结果影响]
)
由图可以看出，导弹速度越快，最优遮蔽时长越短，且降低幅度变大。

=== 投放时间间隔
#figure(
  image("figures/sensitivity_launch_interval.png",width:300pt),
  caption: [投放时间间隔对结果影响]
)
由图可以看出，最小投放间隔越大，有效遮蔽时长越短。

=== 综合比较

从上述分析可得，将初始条件变化相同的幅度，改变导弹飞行速度导致结果的变化最大，改变烟幕云团有效半径导致结果的变化最小。可见最长遮蔽时间对导弹飞行速度最为敏感，对云团有效半径最不敏感。

= 模型的推广与评价

== 模型的优点
+ 结构系统性强：模型采用“由简入繁、层层递进”的思路 ，从单机单弹到多机多弹逐级深入，构建了一个逻辑清晰、层次分明的完整模型体系 。
+ 算法选择精准：针对不同维度的问题，模型精准地匹配了从粒子群（PSO）到协同进化等不同的智能优化算法 ，特别是为高维问题设计的混合算法与协同进化算法，有效克服了“维度灾难”的挑战 。
+ 结果实用性高：模型不仅是理论构建，更通过求解给出了一系列具体的、可量化的最优投放策略 ，为实际任务提供了直接的决策支持和实践价值 。

== 模型的不足
+ 环境与对抗的理想化：模型将作战环境简化为无风、无其他气象干扰的理想状态 ，且未考虑导弹可能的主动变轨规避等动态对抗行为，与复杂的真实战场存在差距。

+ 算法结果的非唯一性：模型核心采用的粒子群、协同进化等智能算法具有随机性 ，这意味着求解结果是高质量的近似最优解，而非理论上唯一的全局最优解，多次运行结果可能存在细微差异。

== 模型的推广
+ 核心框架通用性：本研究建立的“多智能体协同优化与动态资源部署”核心框架具有很强的通用性，可解决动态环境下的资源分配与区域覆盖难题。

+ 应用领域可迁移性：该框架可直接推广应用于其他领域，例如多机器人协同搜索救援、物流无人机网络调度、以及分布式传感器网络的最优部署等复杂问题。#cite(<google2025gemini>)
= 参考文献与引用

#bib(bibliography("refs.bib"))



#pagebreak()

= 附录

== 支撑材料列表

#figure(
  table(
    columns: 2,
    align: center + horizon,
    stroke: none,
    table.hline(),
    table.header(
      table.cell("文件名"),
      table.cell("文件内容"),
    ),
    table.hline(stroke: 0.4pt),
    [问题1\_绘图.py],[问题1计算与结果可视化程序],
    [问题1\_圆柱体精确计算.py],[问题1将目标视为圆柱体下的计算程序],
    [问题2\_绘图.py],[问题1计算与结果可视化程序],
    [问题2\_圆柱体精确计算.py],[问题1将目标视为圆柱体下的计算程序],
    [问题3\_多次分析绘图.py],[问题3计算与结果可视化程序],
    [问题3\_绘制特解的图片.py],[问题3特解的可视化程序],
    [问题3\_圆柱体精确计算.py],[问题3将目标视为圆柱体下的计算程序],
    [问题4\_先贪心后联合优化.py],[问题4计算程序],
    [问题4\_由xls文件可视化绘图.py],[问题4可视化程序],
    [问题5\_协同优化算法并绘图.py],[问题5计算与结果可视化程序],
    [误差分析图生成脚本.py],[误差分析图生成程序],
    [以问题3为基准的三个参数灵敏度分析.py],[灵敏度分析程序],
    [AI工具使用详情.pdf],[AI使用关键记录],
    [result1.xlsx],[结果表1],
    [result2.xlsx],[结果表2],
    [result3.xlsx],[结果表3],
    table.hline()
  ),
  caption: ""
)

== 程序代码

// 记得修改题目
#appendix(
  "问题1_绘图.py",
  ```py
import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
v_M1 = 300.0
v_F1 = 120.0
t_drop = 1.5
delta_t_det = 3.6
t_det = t_drop + delta_t_det
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_T = np.array([0.0, 200.0, 5.0])
V_M1 = v_M1 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
dir_F1_xy = np.array([P_FT[0], P_FT[1]]) - np.array([P_F1_0[0], P_F1_0[1]])
V_F1 = v_F1 * np.array([dir_F1_xy[0], dir_F1_xy[1], 0.0]) / np.linalg.norm(dir_F1_xy)
P_drop = P_F1_0 + V_F1 * t_drop
V_drop = V_F1
P_det = P_drop + V_drop * delta_t_det + 0.5 * G * delta_t_det ** 2
T_total = 0.0
dt = 0.01
t_start_sim = t_det
t_end_sim = t_det + 20.0
time_points, distance_points = ([], [])
concealment_active_moments = []
t_conceal_start, t_conceal_end = (-1, -1)
min_dist, t_min_dist = (float('inf'), -1)
for t in np.arange(t_start_sim, t_end_sim, dt):
    P_M1 = P_M1_0 + V_M1 * t
    delta_t_prime = t - t_det
    P_C = P_det + V_C * delta_t_prime
    M, C, T = (P_M1, P_C, P_T)
    vec_MT, vec_MC = (T - M, C - M)
    norm_vec_MT = np.linalg.norm(vec_MT)
    if norm_vec_MT < 1e-06:
        continue
    k = np.dot(vec_MC, vec_MT) / norm_vec_MT ** 2
    if k < 0:
        d = np.linalg.norm(vec_MC)
    elif k > 1:
        d = np.linalg.norm(T - C)
    else:
        d = np.linalg.norm(np.cross(vec_MT, vec_MC)) / norm_vec_MT
    time_points.append(t)
    distance_points.append(d)
    if d < min_dist:
        min_dist, t_min_dist = (d, t)
    if d <= R_C:
        T_total += dt
        if t_conceal_start < 0:
            t_conceal_start = t
        t_conceal_end = t
        if not concealment_active_moments:
            concealment_active_moments.append({'t': t, 'P_M1': P_M1, 'P_C': P_C})
output_text = f'\n--- 问题1：计算结果概要 ---\n总有效遮蔽时长: {T_total:.4f} 秒\n遮蔽效率: {T_total / 20.0 * 100:.2f}% (相对于20秒烟幕潜力)\n--- 关键事件分析 ---\n遮蔽发生时间窗口: 从 {t_conceal_start:.2f} 秒 开始，至 {t_conceal_end:.2f} 秒 结束。\n视线最近距离: {min_dist:.4f} 米，发生在 {t_min_dist:.2f} 秒 时刻。\n--- 关键点三维坐标 (米) ---\n烟幕弹投放点 (t={t_drop:.2f}s): {np.round(P_drop, 2)}\n烟幕弹起爆点 (t={t_det:.2f}s): {np.round(P_det, 2)}\n'
print(output_text)
print('\n正在生成可视化图片...')
output_dir = 'Problem1'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
t_vector = np.arange(0, t_end_sim + 1, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in t_vector])
f1_traj = np.array([P_F1_0 + V_F1 * t for t in t_vector if t <= t_drop])
p_traj_t = np.arange(t_drop, t_det, 0.1)
p_traj = np.array([P_drop + V_drop * (t - t_drop) + 0.5 * G * (t - t_drop) ** 2 for t in p_traj_t])
import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
v_M1 = 300.0
v_F1 = 120.0
t_drop = 1.5
delta_t_det = 3.6
t_det = t_drop + delta_t_det
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_T = np.array([0.0, 200.0, 5.0])
V_M1 = v_M1 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
dir_F1_xy = np.array([P_FT[0], P_FT[1]]) - np.array([P_F1_0[0], P_F1_0[1]])
V_F1 = v_F1 * np.array([dir_F1_xy[0], dir_F1_xy[1], 0.0]) / np.linalg.norm(dir_F1_xy)
P_drop = P_F1_0 + V_F1 * t_drop
V_drop = V_F1
P_det = P_drop + V_drop * delta_t_det + 0.5 * G * delta_t_det ** 2
T_total = 0.0
dt = 0.01
t_start_sim = t_det
t_end_sim = t_det + 20.0
time_points, distance_points = ([], [])
concealment_active_moments = []
t_conceal_start, t_conceal_end = (-1, -1)
min_dist, t_min_dist = (float('inf'), -1)
for t in np.arange(t_start_sim, t_end_sim, dt):
    P_M1 = P_M1_0 + V_M1 * t
    delta_t_prime = t - t_det
    P_C = P_det + V_C * delta_t_prime
    M, C, T = (P_M1, P_C, P_T)
    vec_MT, vec_MC = (T - M, C - M)
    norm_vec_MT = np.linalg.norm(vec_MT)
    if norm_vec_MT < 1e-06:
        continue
    k = np.dot(vec_MC, vec_MT) / norm_vec_MT ** 2
    if k < 0:
        d = np.linalg.norm(vec_MC)
    elif k > 1:
        d = np.linalg.norm(T - C)
    else:
        d = np.linalg.norm(np.cross(vec_MT, vec_MC)) / norm_vec_MT
    time_points.append(t)
    distance_points.append(d)
    if d < min_dist:
        min_dist, t_min_dist = (d, t)
    if d <= R_C:
        T_total += dt
        if t_conceal_start < 0:
            t_conceal_start = t
        t_conceal_end = t
        if not concealment_active_moments:
            concealment_active_moments.append({'t': t, 'P_M1': P_M1, 'P_C': P_C})
output_text = f'\n--- 问题1：计算结果概要 ---\n总有效遮蔽时长: {T_total:.4f} 秒\n遮蔽效率: {T_total / 20.0 * 100:.2f}% (相对于20秒烟幕潜力)\n--- 关键事件分析 ---\n遮蔽发生时间窗口: 从 {t_conceal_start:.2f} 秒 开始，至 {t_conceal_end:.2f} 秒 结束。\n视线最近距离: {min_dist:.4f} 米，发生在 {t_min_dist:.2f} 秒 时刻。\n--- 关键点三维坐标 (米) ---\n烟幕弹投放点 (t={t_drop:.2f}s): {np.round(P_drop, 2)}\n烟幕弹起爆点 (t={t_det:.2f}s): {np.round(P_det, 2)}\n'
print(output_text)
print('\n正在生成可视化图片...')
output_dir = 'Problem1'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
t_vector = np.arange(0, t_end_sim + 1, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in t_vector])
f1_traj = np.array([P_F1_0 + V_F1 * t for t in t_vector if t <= t_drop])
p_traj_t = np.arange(t_drop, t_det, 0.1)
p_traj = np.array([P_drop + V_drop * (t - t_drop) + 0.5 * G * (t - t_drop) ** 2 for t in p_traj_t])
try:
    fig_dist, ax_dist = plt.subplots(figsize=(12, 6))
    ax_dist.plot(time_points, distance_points, label='烟幕中心到视线的距离')
    ax_dist.axhline(y=R_C, color='r', linestyle='--', label=f'有效半径 ({R_C}m)')
    if t_conceal_start > 0:
        ax_dist.axvspan(t_conceal_start, t_conceal_end, color='green', alpha=0.2, label=f'有效遮蔽时段 ({T_total:.2f}s)')
    ax_dist.set_xlabel('时间 (s)')
    ax_dist.set_ylabel('最短距离 (m)')
    ax_dist.set_title('图3: 遮蔽距离随时间变化图')
    ax_dist.grid(True)
    ax_dist.set_ylim(0, max(min(distance_points) * 3, 30))
    ax_dist.plot(t_min_dist, min_dist, 'o', color='purple', markersize=8)
    ax_dist.annotate(f'最近距离\n({t_min_dist:.2f}s, {min_dist:.2f}m)', xy=(t_min_dist, min_dist), xytext=(t_min_dist + 0.5, min_dist + 5), arrowprops=dict(facecolor='purple', shrink=0.05, width=1, headwidth=8), fontsize=12, bbox=dict(boxstyle='round,pad=0.3', fc='yellow', ec='black', lw=1, alpha=0.7))
    ax_dist.legend()
    fig_dist.savefig(os.path.join(output_dir, 'distance_vs_time.png'))
    print(f'  - 图3: distance_vs_time.png 已保存到 {output_dir} 文件夹。')
    plt.close(fig_dist)
except Exception as e:
    print(f'  - 错误：保存图3时发生错误: {e}')
print('\n所有图片已成功保存。')
try:
    fig_dist, ax_dist = plt.subplots(figsize=(12, 6))
    ax_dist.plot(time_points, distance_points, label='烟幕中心到视线的距离')
    ax_dist.axhline(y=R_C, color='r', linestyle='--', label=f'有效半径 ({R_C}m)')
    ax_dist.fill_between(time_points, distance_points, R_C, where=np.array(distance_points) <= R_C, color='green', alpha=0.3, label=f'有效遮蔽时段 (共{T_total:.2f}s)')
    ax_dist.set_xlabel('时间 (s)')
    ax_dist.set_ylabel('最短距离 (m)')
    ax_dist.set_title('图3: 遮蔽距离随时间变化图')
    ax_dist.grid(True)
    if distance_points:
        ax_dist.set_ylim(0, max(min(distance_points) * 3, 30))
    if t_conceal_start > 0:
        ax_dist.annotate(f'遮蔽开始\n{t_conceal_start:.2f}s', xy=(t_conceal_start, R_C), xytext=(t_conceal_start, R_C + 10), arrowprops=dict(facecolor='green', shrink=0.05, width=1, headwidth=8), ha='center', va='center')
        ax_dist.annotate(f'遮蔽结束\n{t_conceal_end:.2f}s', xy=(t_conceal_end, R_C), xytext=(t_conceal_end, R_C + 10), arrowprops=dict(facecolor='green', shrink=0.05, width=1, headwidth=8), ha='center', va='center')
    if t_min_dist > 0:
        ax_dist.plot(t_min_dist, min_dist, 'o', color='purple', markersize=8)
        ax_dist.annotate(f'最近距离\n({t_min_dist:.2f}s, {min_dist:.2f}m)', xy=(t_min_dist, min_dist), xytext=(t_min_dist + 0.5, min_dist + 5), arrowprops=dict(facecolor='purple', shrink=0.05, width=1, headwidth=8), fontsize=12, bbox=dict(boxstyle='round,pad=0.3', fc='yellow', ec='black', lw=1, alpha=0.7))
    ax_dist.legend()
    fig_dist.savefig(os.path.join(output_dir, 'distance_vs_time.png'))
    print(f'  - 图3: distance_vs_time.png 已保存到 {output_dir} 文件夹。')
    plt.close(fig_dist)
except Exception as e:
    print(f'  - 错误：保存图3时发生错误: {e}')
print('\n所有图片已成功保存。')

  ```
)

#appendix(
  "问题1_圆柱体精确计算.py",
  ```py
import numpy as np
import math
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
v_M1 = 300.0
v_F1 = 120.0
t_drop = 1.5
delta_t_det = 3.6
t_det = t_drop + delta_t_det
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
T_CYLINDER_BASE_CENTER = np.array([0.0, 200.0, 0.0])
T_CYLINDER_RADIUS = 7.0
T_CYLINDER_HEIGHT = 10.0
V_M1 = v_M1 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
dir_F1_xy = np.array([P_FT[0], P_FT[1]]) - np.array([P_F1_0[0], P_F1_0[1]])
V_F1 = v_F1 * np.array([dir_F1_xy[0], dir_F1_xy[1], 0.0]) / np.linalg.norm(dir_F1_xy)
P_drop = P_F1_0 + V_F1 * t_drop
V_drop = V_F1
P_det = P_drop + V_drop * delta_t_det + 0.5 * G * delta_t_det ** 2
def get_cylinder_sample_points(n_samples=100):
    points = []
    n_side = int(n_samples * (2 * T_CYLINDER_HEIGHT) / (2 * T_CYLINDER_HEIGHT + 2 * T_CYLINDER_RADIUS))
    n_caps = n_samples - n_side
    for _ in range(n_side):
        h = np.random.uniform(0, T_CYLINDER_HEIGHT)
        phi = np.random.uniform(0, 2 * np.pi)
        x = T_CYLINDER_BASE_CENTER[0] + T_CYLINDER_RADIUS * np.cos(phi)
        y = T_CYLINDER_BASE_CENTER[1] + T_CYLINDER_RADIUS * np.sin(phi)
        points.append([x, y, h])
    for _ in range(n_caps):
        r = T_CYLINDER_RADIUS * np.sqrt(np.random.random())
        phi = np.random.uniform(0, 2 * np.pi)
        z = 0 if np.random.random() < 0.5 else T_CYLINDER_HEIGHT
        x = T_CYLINDER_BASE_CENTER[0] + r * np.cos(phi)
        y = T_CYLINDER_BASE_CENTER[1] + r * np.sin(phi)
        points.append([x, y, z])
    return np.array(points)
def is_concealed_cylinder(M, C, sample_points):
    cnt = 0
    sum = 0
    for T_k in sample_points:
        vec_MT = T_k - M
        vec_MC = C - M
        norm_vec_MT = np.linalg.norm(vec_MT)
        if norm_vec_MT < 1e-06:
            continue
        k = np.dot(vec_MC, vec_MT) / norm_vec_MT ** 2
        if k < 0:
            d = np.linalg.norm(vec_MC)
        elif k > 1:
            d = np.linalg.norm(T_k - C)
        else:
            d = np.linalg.norm(np.cross(vec_MT, vec_MC)) / norm_vec_MT
        if d <= R_C:
            cnt += 1
        sum += 1
    if cnt == sum:
        return True
    else:
        return False
print('正在使用高精度圆柱体模型进行计算...')
T_total = 0.0
dt = 0.01
cylinder_points = get_cylinder_sample_points(n_samples=200)
t_start = t_det
t_end = t_det + 20.0
for current_time in np.arange(t_start, t_end, dt):
    P_M1 = P_M1_0 + V_M1 * current_time
    delta_t_prime = current_time - t_det
    P_C = P_det + V_C * delta_t_prime
    if is_concealed_cylinder(P_M1, P_C, cylinder_points):
        T_total += dt
print('\n--- 计算完成 ---')
print(f'将真目标视为圆柱体，计算得到的总有效遮蔽时长为: {T_total:.4f} 秒')

  ```
)

#appendix(
  "问题2_绘图.py",
  ```py
  import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
import time
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAX = np.sqrt(2 * (P_F1_0[2] + R_C) / -G[2])
np.set_printoptions(precision=4, suppress=True)
def angle_to_compass(angle_deg):
    angle_deg = angle_deg % 360
    directions = {'东': (0, 22.5), '东北': (22.5, 67.5), '北': (67.5, 112.5), '西北': (112.5, 157.5), '西': (157.5, 202.5), '西南': (202.5, 247.5), '南': (247.5, 292.5), '东南': (292.5, 337.5)}
    for direction, (lower, upper) in directions.items():
        if lower <= angle_deg < upper:
            return direction
    return '东'
def calculate_T_total(x):
    v_f1, theta, t_drop, dt_det = x
    if t_drop + dt_det >= T_IMPACT:
        return 0.0
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    p_drop = P_F1_0 + v_f1_vec * t_drop
    p_det = p_drop + v_f1_vec * dt_det + 0.5 * G * dt_det ** 2
    t_total = 0.0
    dt = 0.02
    t_det = t_drop + dt_det
    t_start_sim, t_end_sim = (t_det, t_det + 20.0)
    for t in np.arange(t_start_sim, t_end_sim, dt):
        if t >= T_IMPACT:
            break
        p_m1 = P_M1_0 + V_M1 * t
        p_c = p_det + V_C * (t - t_det)
        vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
        norm_vec_mt = np.linalg.norm(vec_mt)
        if norm_vec_mt < 1e-06:
            continue
        k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
        if k < 0:
            d = np.linalg.norm(vec_mc)
        elif k > 1:
            d = np.linalg.norm(P_T - p_c)
        else:
            d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
        if d <= R_C:
            t_total += dt
    return t_total
n_particles = 80
max_iter = 30
w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
bounds = [(70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAX)]
lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
pos = np.random.rand(n_particles, 4) * (ub - lb) + lb
vel = np.random.uniform(-1, 1, (n_particles, 4))
pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total(p) for p in pos])
gbest_pos = pbest_pos[np.argmax(pbest_fit)]
gbest_fit = np.max(pbest_fit)
start_time = time.time()
print('PSO 优化开始 (问题2)...')
for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = (np.random.random(4), np.random.random(4))
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] += vel[j]
        pos[j] = np.clip(pos[j], lb, ub)
        current_fit = calculate_T_total(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
    if np.max(pbest_fit) > gbest_fit:
        gbest_fit = np.max(pbest_fit)
        gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    print(f'迭代 {i + 1}/{max_iter}: 最长遮蔽时间 = {gbest_fit:.4f} 秒')
print('\nPSO 优化完成！')
v_f1_opt, theta_opt, t_drop_opt, dt_det_opt = gbest_pos
t_det_opt = t_drop_opt + dt_det_opt
theta_rad_opt = np.deg2rad(theta_opt)
v_f1_vec_opt = v_f1_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
p_drop_opt = P_F1_0 + v_f1_vec_opt * t_drop_opt
p_det_opt = p_drop_opt + v_f1_vec_opt * dt_det_opt + 0.5 * G * dt_det_opt ** 2
time_points, distance_points, active_moments = ([], [], [])
t_conceal_start, t_conceal_end = (-1, -1)
min_dist, t_min_dist = (float('inf'), -1)
for t in np.arange(t_det_opt, t_det_opt + 20.0, 0.01):
    if t >= T_IMPACT:
        break
    p_m1 = P_M1_0 + V_M1 * t
    p_c = p_det_opt + V_C * (t - t_det_opt)
    vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
    norm_vec_mt = np.linalg.norm(vec_mt)
    if norm_vec_mt < 1e-06:
        continue
    k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
    if k < 0:
        d = np.linalg.norm(vec_mc)
    elif k > 1:
        d = np.linalg.norm(P_T - p_c)
    else:
        d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
    time_points.append(t)
    distance_points.append(d)
    if d < min_dist:
        min_dist, t_min_dist = (d, t)
    if d <= R_C:
        if t_conceal_start < 0:
            t_conceal_start = t
        t_conceal_end = t
        if not active_moments:
            active_moments.append({'t': t, 'P_M1': p_m1, 'P_C': p_c})
output_dir = 'Problem2'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
t_vector = np.arange(0, t_det_opt + 20.1, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in t_vector])
f1_traj = np.array([P_F1_0 + v_f1_vec_opt * t for t in t_vector if t <= t_drop_opt])
p_traj_t = np.arange(t_drop_opt, t_det_opt, 0.1)
if len(p_traj_t) > 0:
    p_traj = np.array([p_drop_opt + v_f1_vec_opt * (t - t_drop_opt) + 0.5 * G * (t - t_drop_opt) ** 2 for t in p_traj_t])
else:
    p_traj = np.array([])
fig3d = plt.figure(figsize=(12, 9))
ax3d = fig3d.add_subplot(111, projection='3d')
ax3d.plot(m1_traj[:, 0], m1_traj[:, 1], m1_traj[:, 2], c='r', label='导弹M1轨迹')
if f1_traj.size > 0:
    ax3d.plot(f1_traj[:, 0], f1_traj[:, 1], f1_traj[:, 2], c='b', label='无人机FY1轨迹')
if p_traj.size > 0:
    ax3d.plot(p_traj[:, 0], p_traj[:, 1], p_traj[:, 2], c='g', ls='--', label='烟幕弹轨迹')
ax3d.scatter(*P_T, c='c', s=100, marker='s', label='真目标')
ax3d.scatter(*P_FT, c='k', s=100, marker='x', label='假目标')
if active_moments:
    moment = active_moments[0]
    ax3d.scatter(*moment['P_M1'], c='m', s=50, label=f"导弹 (t={moment['t']:.2f}s)")
    ax3d.scatter(*moment['P_C'], c='gray', s=50, label=f"烟幕中心 (t={moment['t']:.2f}s)")
    u, v = np.mgrid[0:2 * np.pi:20j, 0:np.pi:10j]
    x, y, z = (moment['P_C'][0] + R_C * np.cos(u) * np.sin(v), moment['P_C'][1] + R_C * np.sin(u) * np.sin(v), moment['P_C'][2] + R_C * np.cos(v))
    ax3d.plot_wireframe(x, y, z, color='grey', alpha=0.3)
    los_x, los_y, los_z = ([moment['P_M1'][0], P_T[0]], [moment['P_M1'][1], P_T[1]], [moment['P_M1'][2], P_T[2]])
    ax3d.plot(los_x, los_y, los_z, c='orange', ls='-.', label='被拦截的视线')
ax3d.set_xlabel('X 坐标 (m)')
ax3d.set_ylabel('Y 坐标 (m)')
ax3d.set_zlabel('Z 坐标 (m)')
ax3d.set_title('图1: 最优策略三维轨迹图')
ax3d.legend()
if active_moments:
    center_pt = active_moments[0]['P_C']
    ax3d.set_xlim(center_pt[0] - 100, center_pt[0] + 100)
    ax3d.set_ylim(center_pt[1] - 50, center_pt[1] + 50)
    ax3d.set_zlim(center_pt[2] - 150, center_pt[2] + 150)
fig3d.savefig(os.path.join(output_dir, 'problem2_3d_trajectory.png'))
plt.close(fig3d)
print(f'图1已保存至 {output_dir}/problem2_3d_trajectory.png')
fig2d, ax2d = plt.subplots(figsize=(10, 8))
ax2d.plot(m1_traj[:, 0], m1_traj[:, 1], c='r', label='导弹M1轨迹')
if f1_traj.size > 0:
    ax2d.plot(f1_traj[:, 0], f1_traj[:, 1], c='b', label='无人机FY1轨迹')
if p_traj.size > 0:
    ax2d.plot(p_traj[:, 0], p_traj[:, 1], c='g', ls='--', label='烟幕弹轨迹')
ax2d.scatter(*P_T[:2], c='c', s=100, marker='s', label='真目标')
ax2d.scatter(*P_FT[:2], c='k', s=100, marker='x', label='假目标')
if active_moments:
    moment = active_moments[0]
    ax2d.scatter(*moment['P_M1'][:2], c='m', s=50, label=f"导弹 (t={moment['t']:.2f}s)")
    ax2d.scatter(*moment['P_C'][:2], c='gray', s=50, label=f"烟幕中心 (t={moment['t']:.2f}s)")
    smoke_circle = plt.Circle(moment['P_C'][:2], R_C, color='gray', alpha=0.3)
    ax2d.add_patch(smoke_circle)
    ax2d.plot([moment['P_M1'][0], P_T[0]], [moment['P_M1'][1], P_T[1]], c='orange', ls='-.', label='被拦截的视线')
ax2d.set_xlabel('X 坐标 (m)')
ax2d.set_ylabel('Y 坐标 (m)')
ax2d.set_title('图2: 最优策略二维俯视图')
ax2d.legend()
ax2d.grid(True)
if active_moments:
    center_pt_2d = active_moments[0]['P_C']
    ax2d.set_xlim(center_pt_2d[0] - 200, center_pt_2d[0] + 200)
    ax2d.set_ylim(-100, 150)
fig2d.savefig(os.path.join(output_dir, 'problem2_2d_top_view.png'))
plt.close(fig2d)
print(f'图2已保存至 {output_dir}/problem2_2d_top_view.png')
fig_dist, ax_dist = plt.subplots(figsize=(12, 6))
ax_dist.plot(time_points, distance_points, label='烟幕中心到视线的距离')
ax_dist.axhline(y=R_C, c='r', ls='--', label=f'有效半径 ({R_C}m)')
ax_dist.fill_between(time_points, distance_points, R_C, where=np.array(distance_points) <= R_C, color='g', alpha=0.3, label=f'有效遮蔽时段 (共{gbest_fit:.2f}s)')
ax_dist.set_xlabel('时间 (s)')
ax_dist.set_ylabel('最短距离 (m)')
ax_dist.set_title('图3: 最优策略下的遮蔽距离-时间图')
ax_dist.grid(True)
if distance_points:
    ax_dist.set_ylim(0, max(min(distance_points) * 3, 30))
    ax_dist.set_xlim(0, 15)
if t_conceal_start > 0:
    ax_dist.annotate(f'遮蔽开始\n{t_conceal_start:.2f}s', xy=(t_conceal_start, R_C), xytext=(t_conceal_start, R_C + 10), arrowprops=dict(facecolor='green', shrink=0.05, width=1, headwidth=8), ha='center', va='center', fontsize=10, bbox=dict(boxstyle='round,pad=0.3', fc='palegreen', ec='black', lw=1, alpha=0.8))
    ax_dist.annotate(f'遮蔽结束\n{t_conceal_end:.2f}s', xy=(t_conceal_end, R_C), xytext=(t_conceal_end, R_C + 10), arrowprops=dict(facecolor='green', shrink=0.05, width=1, headwidth=8), ha='center', va='center', fontsize=10, bbox=dict(boxstyle='round,pad=0.3', fc='palegreen', ec='black', lw=1, alpha=0.8))
if t_min_dist > 0:
    ax_dist.plot(t_min_dist, min_dist, 'o', color='purple', markersize=8)
    ax_dist.annotate(f'最近距离\n({t_min_dist:.2f}s, {min_dist:.2f}m)', xy=(t_min_dist, min_dist), xytext=(t_min_dist + 1.5, min_dist + 5), arrowprops=dict(facecolor='purple', shrink=0.05, width=1, headwidth=8), fontsize=12, bbox=dict(boxstyle='round,pad=0.3', fc='yellow', ec='black', lw=1, alpha=0.7))
ax_dist.legend()
fig_dist.savefig(os.path.join(output_dir, 'problem2_distance_vs_time.png'))
plt.close(fig_dist)
print(f'图3已保存至 {output_dir}/problem2_distance_vs_time.png')
v_f1_opt, theta_opt, t_drop_opt, dt_det_opt = gbest_pos
theta_rad_opt = np.deg2rad(theta_opt)
direction_vector = np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt)])
compass_direction = angle_to_compass(theta_opt)
v_f1_vec_opt = v_f1_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
p_drop_opt = P_F1_0 + v_f1_vec_opt * t_drop_opt
v_drop_opt = v_f1_vec_opt
p_det_opt = p_drop_opt + v_drop_opt * dt_det_opt + 0.5 * G * dt_det_opt ** 2
print('找到的最优策略及关键点坐标为:')
print(f'  - 无人机飞行速度 (v_f1): {v_f1_opt:.4f} m/s')
print(f'  - 烟幕弹投放时间 (t_drop): {t_drop_opt:.4f} 秒')
print(f'  - 烟幕弹起爆延迟 (dt_det): {dt_det_opt:.4f} 秒')
print(f'  - 烟幕弹起爆时间 (t_det): {dt_det_opt + t_drop_opt:.4f} 秒')
print('\n  - 无人机飞行方向:')
print(f'    - 角度 (theta): {theta_opt:.4f} 度')
print(f'    - 水平单位向量: {np.round(direction_vector, 4)}')
print(f'    - 直观方向: {compass_direction}')
print('\n  - 关键点坐标:')
print(f"    - 烟幕干扰弹投放点: [{'   '.join([f'{coord:.2f}' for coord in p_drop_opt])}]")
print(f"    - 烟幕干扰弹起爆点: [{'   '.join([f'{coord:.2f}' for coord in p_det_opt])}]")
print('-' * 50)
print(f'对应的最长有效遮蔽时长为: {gbest_fit:.4f} 秒')

  ```
)


#appendix(
  "问题2_圆柱体精确计算.py",
  ```py
import numpy as np
import time
import math
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAX = np.sqrt(2 * (P_F1_0[2] + R_C) / -G[2])
T_CYLINDER_BASE_CENTER = np.array([0.0, 200.0, 0.0])
T_CYLINDER_RADIUS = 7.0
T_CYLINDER_HEIGHT = 10.0
np.set_printoptions(precision=4, suppress=True)
def get_cylinder_key_points(M):
    T_center_xy = T_CYLINDER_BASE_CENTER[:2]
    M_xy = M[:2]
    vec_v = T_center_xy - M_xy
    vec_perp = np.array([-vec_v[1], vec_v[0]]) / np.linalg.norm(vec_v)
    T_left_xy = T_center_xy - T_CYLINDER_RADIUS * vec_perp
    T_right_xy = T_center_xy + T_CYLINDER_RADIUS * vec_perp
    return np.array([[T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], T_CYLINDER_HEIGHT], [T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], 0], [T_left_xy[0], T_left_xy[1], T_CYLINDER_HEIGHT / 2], [T_right_xy[0], T_right_xy[1], T_CYLINDER_HEIGHT / 2], [T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], T_CYLINDER_HEIGHT / 2]])
def get_cylinder_random_points(n_samples=200):
    points = []
    n_side = int(n_samples * (2 * T_CYLINDER_HEIGHT) / (2 * T_CYLINDER_HEIGHT + 2 * T_CYLINDER_RADIUS))
    n_caps = n_samples - n_side
    for _ in range(n_side):
        h, phi = (np.random.uniform(0, T_CYLINDER_HEIGHT), np.random.uniform(0, 2 * np.pi))
        points.append([T_CYLINDER_BASE_CENTER[0] + T_CYLINDER_RADIUS * np.cos(phi), T_CYLINDER_BASE_CENTER[1] + T_CYLINDER_RADIUS * np.sin(phi), h])
    for _ in range(n_caps):
        r, phi = (T_CYLINDER_RADIUS * np.sqrt(np.random.random()), np.random.uniform(0, 2 * np.pi))
        z = 0 if np.random.random() < 0.5 else T_CYLINDER_HEIGHT
        points.append([T_CYLINDER_BASE_CENTER[0] + r * np.cos(phi), T_CYLINDER_BASE_CENTER[1] + r * np.sin(phi), z])
    return np.array(points)
def is_concealed_cylinder(M, C, sample_points):
    sum = 0
    cnt = 0
    for T_k in sample_points:
        vec_MT, vec_MC = (T_k - M, C - M)
        norm_vec_MT = np.linalg.norm(vec_MT)
        if norm_vec_MT < 1e-06:
            continue
        k = np.dot(vec_MC, vec_MT) / norm_vec_MT ** 2
        if k < 0:
            d = np.linalg.norm(vec_MC)
        elif k > 1:
            d = np.linalg.norm(T_k - C)
        else:
            d = np.linalg.norm(np.cross(vec_MT, vec_MC)) / norm_vec_MT
        if d <= R_C:
            cnt += 1
        sum += 1
    if cnt == sum:
        return True
    else:
        return False
def calculate_T_total_coarse(x):
    v_f1, theta, t_drop, dt_det = x
    if t_drop + dt_det >= T_IMPACT:
        return 0.0
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    p_drop = P_F1_0 + v_f1_vec * t_drop
    p_det = p_drop + v_f1_vec * dt_det + 0.5 * G * dt_det ** 2
    t_total = 0.0
    dt = 0.1
    t_det = t_drop + dt_det
    for t in np.arange(t_det, t_det + 20.0, dt):
        if t >= T_IMPACT:
            break
        p_m1 = P_M1_0 + V_M1 * t
        p_c = p_det + V_C * (t - t_det)
        key_points = get_cylinder_key_points(p_m1)
        if is_concealed_cylinder(p_m1, p_c, key_points):
            t_total += dt
    return t_total
def calculate_T_total_precise(x):
    print('\n正在对最优解进行高精度验算...')
    v_f1, theta, t_drop, dt_det = x
    cylinder_points = get_cylinder_random_points(n_samples=500)
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    p_drop = P_F1_0 + v_f1_vec * t_drop
    p_det = p_drop + v_f1_vec * dt_det + 0.5 * G * dt_det ** 2
    t_total = 0.0
    dt = 0.01
    t_det = t_drop + dt_det
    for t in np.arange(t_det, t_det + 20.0, dt):
        if t >= T_IMPACT:
            break
        p_m1 = P_M1_0 + V_M1 * t
        p_c = p_det + V_C * (t - t_det)
        if is_concealed_cylinder(p_m1, p_c, cylinder_points):
            t_total += dt
    return t_total
n_particles, max_iter = (80, 100)
w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
bounds = [(70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAX)]
lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
pos = np.random.rand(n_particles, 4) * (ub - lb) + lb
vel = np.random.uniform(-1, 1, (n_particles, 4))
pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total_coarse(p) for p in pos])
gbest_pos = pbest_pos[np.argmax(pbest_fit)]
gbest_fit = np.max(pbest_fit)
start_time = time.time()
print('PSO 优化开始 (问题2 - 圆柱体模型)...')
for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = (np.random.random(4), np.random.random(4))
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] += vel[j]
        pos[j] = np.clip(pos[j], lb, ub)
        current_fit = calculate_T_total_coarse(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
    if np.max(pbest_fit) > gbest_fit:
        gbest_fit = np.max(pbest_fit)
        gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    print(f'迭代 {i + 1}/{max_iter}: 最长遮蔽时间(粗算) = {gbest_fit:.4f} 秒')
end_time = time.time()
print('\nPSO 优化完成！')
print(f'总耗时: {end_time - start_time:.2f} 秒')
print('-' * 50)
print(f'优化过程中找到的近似最长时长为: {gbest_fit:.4f} 秒')
final_precise_time = calculate_T_total_precise(gbest_pos)
print('-' * 50)
print(f'【最终结果】\n将真目标视为圆柱体，最优策略下的高精度有效遮蔽时长为: {final_precise_time:.4f} 秒')

  ```
)


#appendix(
  "问题3_多次分析绘图.py",
  ```py
import numpy as np
import time
import math
import pandas as pd
import os
import matplotlib.pyplot as plt
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAX = math.sqrt(2 * (P_F1_0[2] + R_C) / -G[2])
np.set_printoptions(precision=4, suppress=True)
def calculate_T_total(x):
    v_f1, theta_mapped, t_drop1, dt_drop2, dt_drop3, dt_det1, dt_det2, dt_det3 = x
    if theta_mapped <= 60:
        theta = theta_mapped
    else:
        theta = 330 + (theta_mapped - 60)
    t_drops = np.array([t_drop1, t_drop1 + dt_drop2, t_drop1 + dt_drop2 + dt_drop3])
    dt_dets = np.array([dt_det1, dt_det2, dt_det3])
    t_dets = t_drops + dt_dets
    if np.any(t_dets >= T_IMPACT):
        return (0.0, [0.0, 0.0, 0.0])
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    dt = 0.04
    total_time_steps = math.ceil(T_IMPACT / dt)
    is_concealed = np.full(total_time_steps, False)
    individual_times = [0.0, 0.0, 0.0]
    for i in range(3):
        p_drop = P_F1_0 + v_f1_vec * t_drops[i]
        p_det = p_drop + v_f1_vec * dt_dets[i] + 0.5 * G * dt_dets[i] ** 2
        t_start, t_end = (t_dets[i], t_dets[i] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            p_m1 = P_M1_0 + V_M1 * current_time
            p_c = p_det + V_C * (current_time - t_dets[i])
            vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-06:
                continue
            k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
            if k < 0:
                d = np.linalg.norm(vec_mc)
            elif k > 1:
                d = np.linalg.norm(P_T - p_c)
            else:
                d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C:
                individual_times[i] += dt
                is_concealed[idx] = True
    total_time_union = np.sum(is_concealed) * dt
    return (total_time_union, individual_times)
def run_one_pso_optimization():
    n_particles, max_iter = (100, 30)
    w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
    bounds = [(70, 140), (0, 90), (0, 5), (1, 15), (1, 15), (0, 19.22), (0, 19.22), (0, 19.22)]
    lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
    pos = np.zeros((n_particles, 8))
    for i in range(8):
        pos[:, i] = np.random.uniform(lb[i], ub[i], n_particles)
    vel = np.random.uniform(-1, 1, (n_particles, 8))
    pbest_pos = np.copy(pos)
    pbest_fit = np.array([calculate_T_total(p)[0] for p in pos])
    gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    gbest_fit = np.max(pbest_fit)
    for i in range(max_iter):
        w = w_max - (w_max - w_min) * (i / max_iter)
        for j in range(n_particles):
            r1, r2 = (np.random.random(8), np.random.random(8))
            vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
            pos[j] += vel[j]
            pos[j] = np.clip(pos[j], lb, ub)
            current_fit, _ = calculate_T_total(pos[j])
            if current_fit > pbest_fit[j]:
                pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
        if np.max(pbest_fit) > gbest_fit:
            gbest_fit = np.max(pbest_fit)
            gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    final_gbest_pos = np.copy(gbest_pos)
    if final_gbest_pos[1] > 60:
        final_gbest_pos[1] = 330 + (final_gbest_pos[1] - 60)
    return (final_gbest_pos, gbest_fit)
N_RUNS = 6
all_results = []
start_time = time.time()
for i in range(N_RUNS):
    print(f'\n===== 正在执行第 {i + 1}/{N_RUNS} 次独立优化... =====')
    best_solution, best_fitness = run_one_pso_optimization()
    all_results.append(np.append(best_solution, best_fitness))
    print(f'完成第 {i + 1} 次运行, 获得最长遮蔽时间: {best_fitness:.4f} 秒')
print(f'\n--- 所有 {N_RUNS} 次优化运行完成，总耗时: {time.time() - start_time:.2f} 秒 ---')
columns = ['v_f1', 'theta', 't_drop1', 'dt_drop2', 'dt_drop3', 'dt_det1', 'dt_det2', 'dt_det3', '遮蔽时长']
df_results = pd.DataFrame(all_results, columns=columns)
output_dir = 'Problem3_Analysis'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
table_path = os.path.join(output_dir, 'representative_optimal_solutions_p3.csv')
df_results.to_csv(table_path, index_label='运行次数', float_format='%.4f')
print('\n--- 1. 代表性最优策略集 ---')
print(df_results)
print(f'\n表格已保存至: {table_path}')
print('\n--- 2. 正在生成关键变量分布箱形图 ---')
try:
    fig, ax = plt.subplots(figsize=(16, 8))
    df_results.iloc[:, :-1].boxplot(ax=ax)
    ax.set_title('问题3：关键决策变量的稳定性分布箱形图 (6次独立运行)')
    ax.set_ylabel('参数取值')
    plt.xticks(rotation=15)
    plot_path = os.path.join(output_dir, f'stability_box_plots_p3.png')
    fig.savefig(plot_path)
    plt.close(fig)
    print(f'箱形图已保存至: {plot_path}')
except Exception as e:
    print(f'绘制箱形图时出错: {e}')

  ```
)

#appendix(
  "问题3_绘制特解的图片.py",
  ```py
import numpy as np
import time
import math
import pandas as pd
import openpyxl
import os
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAX = math.sqrt(2 * (P_F1_0[2] + R_C) / -G[2])
np.set_printoptions(precision=4, suppress=True)
def angle_to_compass(angle_deg):
    angle_deg = angle_deg % 360
    directions = {'东': (0, 22.5), '东北': (22.5, 67.5), '北': (67.5, 112.5), '西北': (112.5, 157.5), '西': (157.5, 202.5), '西南': (202.5, 247.5), '南': (247.5, 292.5), '东南': (292.5, 337.5)}
    for direction, (lower, upper) in directions.items():
        if lower <= angle_deg < upper:
            return direction
    return '东'
def calculate_T_total(x):
    v_f1, theta_mapped, t_drop1, dt_drop2, dt_drop3, dt_det1, dt_det2, dt_det3 = x
    if theta_mapped <= 60:
        theta = theta_mapped
    else:
        theta = 330 + (theta_mapped - 60)
    t_drops = np.array([t_drop1, t_drop1 + dt_drop2, t_drop1 + dt_drop2 + dt_drop3])
    dt_dets = np.array([dt_det1, dt_det2, dt_det3])
    t_dets = t_drops + dt_dets
    if np.any(t_dets >= T_IMPACT):
        return (0.0, [0.0, 0.0, 0.0])
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    dt = 0.04
    total_time_steps = math.ceil(T_IMPACT / dt)
    is_concealed = np.full(total_time_steps, False)
    individual_times = [0.0, 0.0, 0.0]
    for i in range(3):
        p_drop = P_F1_0 + v_f1_vec * t_drops[i]
        p_det = p_drop + v_f1_vec * dt_dets[i] + 0.5 * G * dt_dets[i] ** 2
        t_start, t_end = (t_dets[i], t_dets[i] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            p_m1 = P_M1_0 + V_M1 * current_time
            p_c = p_det + V_C * (current_time - t_dets[i])
            vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-06:
                continue
            k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
            if k < 0:
                d = np.linalg.norm(vec_mc)
            elif k > 1:
                d = np.linalg.norm(P_T - p_c)
            else:
                d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C:
                individual_times[i] += dt
                is_concealed[idx] = True
    total_time_union = np.sum(is_concealed) * dt
    return (total_time_union, individual_times)
n_particles = 100
max_iter = 30
w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
bounds = [(70, 140), (0, 90), (0, 5), (1, 15), (1, 15), (0, 19.22), (0, 19.22), (0, 19.22)]
lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
pos = np.zeros((n_particles, 8))
for i in range(8):
    pos[:, i] = np.random.uniform(lb[i], ub[i], n_particles)
vel = np.random.uniform(-1, 1, (n_particles, 8))
pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total(p)[0] for p in pos])
gbest_pos = pbest_pos[np.argmax(pbest_fit)]
gbest_fit = np.max(pbest_fit)
start_time = time.time()
print('PSO 优化开始 (问题3)...')
for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = (np.random.random(8), np.random.random(8))
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] += vel[j]
        pos[j] = np.clip(pos[j], lb, ub)
        current_fit, _ = calculate_T_total(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
    if np.max(pbest_fit) > gbest_fit:
        gbest_fit = np.max(pbest_fit)
        gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    print(f'迭代 {i + 1}/{max_iter}: w={w:.2f}, 最长遮蔽时间 = {gbest_fit:.4f} 秒')
end_time = time.time()
gbest_fit, gbest_individual_fits = calculate_T_total(gbest_pos)
print('\nPSO 优化完成！')
print(f'总耗时: {end_time - start_time:.2f} 秒')
print('-' * 50)
v_f1_opt, theta_mapped_opt, t_drop1_opt, dt_drop2_opt, dt_drop3_opt, dt_det1_opt, dt_det2_opt, dt_det3_opt = gbest_pos
if theta_mapped_opt <= 60:
    theta_opt = theta_mapped_opt
else:
    theta_opt = 330 + (theta_mapped_opt - 60)
t_drops_opt = np.array([t_drop1_opt, t_drop1_opt + dt_drop2_opt, t_drop1_opt + dt_drop2_opt + dt_drop3_opt])
dt_dets_opt = np.array([dt_det1_opt, dt_det2_opt, dt_det3_opt])
t_dets_opt = t_drops_opt + dt_dets_opt
theta_rad_opt = np.deg2rad(theta_opt)
direction_vector = np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt)])
compass_direction = angle_to_compass(theta_opt)
v_f1_vec_opt = v_f1_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
print('找到的最优策略及关键点信息为:')
print(f'  - 无人机飞行速度 (v_f1): {v_f1_opt:.4f} m/s')
print('\n  - 无人机飞行方向:')
print(f'    - 角度 (theta): {theta_opt:.4f} 度')
print(f'    - 水平单位向量: {direction_vector}')
print(f'    - 直观方向: {compass_direction}')
results_data = []
for i in range(3):
    p_drop_opt = P_F1_0 + v_f1_vec_opt * t_drops_opt[i]
    p_det_opt = p_drop_opt + v_f1_vec_opt * dt_dets_opt[i] + 0.5 * G * dt_dets_opt[i] ** 2
    print(f'\n--- 第 {i + 1} 枚干扰弹 ---')
    print(f'  - 关键时间点:')
    print(f'    - 投放时刻: {t_drops_opt[i]:.4f} 秒')
    print(f'    - 起爆延迟: {dt_dets_opt[i]:.4f} 秒')
    print(f'    - 爆炸时刻: {t_dets_opt[i]:.4f} 秒')
    print(f'  - 独立有效遮蔽时长: {gbest_individual_fits[i]:.4f} 秒')
    print(f'  - 关键点坐标:')
    print(f"    - 投放点: [{'   '.join([f'{coord:.2f}' for coord in p_drop_opt])}]")
    print(f"    - 起爆点: [{'   '.join([f'{coord:.2f}' for coord in p_det_opt])}]")
    results_data.append({'无人机运动方向': theta_opt, '无人机运动速度 (m/s)': v_f1_opt, '烟幕干扰弹编号': i + 1, '烟幕干扰弹投放点的x坐标 (m)': p_drop_opt[0], '烟幕干扰弹投放点的y坐标 (m)': p_drop_opt[1], '烟幕干扰弹投放点的z坐标 (m)': p_drop_opt[2], '烟幕干扰弹起爆点的x坐标 (m)': p_det_opt[0], '烟幕干扰弹起爆点的y坐标 (m)': p_det_opt[1], '烟幕干扰弹起爆点的z坐标 (m)': p_det_opt[2], '有效干扰时长 (s)': gbest_individual_fits[i]})
print('-' * 50)
print(f'对应的最长有效遮蔽时长 (并集) 为: {gbest_fit:.4f} 秒')
try:
    import openpyxl
    workbook = openpyxl.load_workbook('result1.xlsx')
    sheet = workbook.active
    df_results = pd.DataFrame(results_data)
    for i in range(len(df_results)):
        row_to_write = i + 2
        sheet.cell(row=row_to_write, column=1, value=df_results.iloc[i]['无人机运动方向'])
        sheet.cell(row=row_to_write, column=2, value=df_results.iloc[i]['无人机运动速度 (m/s)'])
        sheet.cell(row=row_to_write, column=4, value=df_results.iloc[i]['烟幕干扰弹投放点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=5, value=df_results.iloc[i]['烟幕干扰弹投放点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=6, value=df_results.iloc[i]['烟幕干扰弹投放点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=7, value=df_results.iloc[i]['烟幕干扰弹起爆点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=8, value=df_results.iloc[i]['烟幕干扰弹起爆点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=9, value=df_results.iloc[i]['烟幕干扰弹起爆点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=10, value=df_results.iloc[i]['有效干扰时长 (s)'])
    output_filename = 'result1_filled.xlsx'
    workbook.save(output_filename)
    print('-' * 50)
    print(f'结果已成功写入到 {output_filename} 文件中，并保留了原有格式。')
except FileNotFoundError:
    print('-' * 50)
    print('错误：未在程序同目录下找到 result1.xlsx 文件。')
except ImportError:
    print('-' * 50)
    print("错误：需要安装 openpyxl 库才能执行此操作。请运行 'pip install openpyxl'")
except Exception as e:
    print('-' * 50)
    print(f'写入Excel时发生错误: {e}')
output_dir = 'Problem3_Analysis'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
v_f1_opt, theta_mapped_opt, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = gbest_pos
if theta_mapped_opt <= 60:
    theta_opt = theta_mapped_opt
else:
    theta_opt = 330 + (theta_mapped_opt - 60)
t_drops_opt = np.array([t_d1, t_d1 + dt_d2, t_d1 + dt_d2 + dt_d3])
dt_dets_opt = np.array([dt_det1, dt_det2, dt_det3])
t_dets_opt = t_drops_opt + dt_dets_opt
theta_rad_opt = np.deg2rad(theta_opt)
v_f1_vec_opt = v_f1_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
p_drops_opt = np.array([P_F1_0 + v_f1_vec_opt * t for t in t_drops_opt])
p_dets_opt = np.array([p_drops_opt[i] + v_f1_vec_opt * dt_dets_opt[i] + 0.5 * G * dt_dets_opt[i] ** 2 for i in range(3)])
time_vector = np.arange(0, T_IMPACT, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in time_vector])
f1_traj = np.array([P_F1_0 + v_f1_vec_opt * t for t in time_vector if t <= t_drops_opt[-1]])
proj_trajs = []
for i in range(3):
    p_traj_t = np.arange(t_drops_opt[i], t_dets_opt[i], 0.1)
    if len(p_traj_t) > 0:
        proj_trajs.append(np.array([p_drops_opt[i] + v_f1_vec_opt * (t - t_drops_opt[i]) + 0.5 * G * (t - t_drops_opt[i]) ** 2 for t in p_traj_t]))
dt_plot = 0.1
time_axis_plot = np.arange(0, T_IMPACT, dt_plot)
concealment_timeline = np.full(len(time_axis_plot), False)
for i in range(3):
    t_start, t_end = (t_dets_opt[i], t_dets_opt[i] + 20.0)
    for t_idx, t in enumerate(time_axis_plot):
        if t >= t_start and t < t_end:
            p_m1 = P_M1_0 + V_M1 * t
            p_c = p_dets_opt[i] + V_C * (t - t_dets_opt[i])
            vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-06:
                continue
            k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
            if k < 0:
                d = np.linalg.norm(vec_mc)
            elif k > 1:
                d = np.linalg.norm(P_T - p_c)
            else:
                d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C:
                concealment_timeline[t_idx] = True
fig3d = plt.figure(figsize=(14, 10))
ax3d = fig3d.add_subplot(111, projection='3d')
ax3d.plot(m1_traj[:, 0], m1_traj[:, 1], m1_traj[:, 2], c='r', ls='--', label='导弹M1轨迹')
if f1_traj.size > 0:
    ax3d.plot(f1_traj[:, 0], f1_traj[:, 1], f1_traj[:, 2], c='b', label='无人机FY1轨迹')
for i, p_traj in enumerate(proj_trajs):
    if p_traj.size > 0:
        ax3d.plot(p_traj[:, 0], p_traj[:, 1], p_traj[:, 2], c='g', ls=':', label=f'烟幕弹{i + 1}轨迹' if i == 0 else '')
ax3d.scatter(p_drops_opt[:, 0], p_drops_opt[:, 1], p_drops_opt[:, 2], c='blue', marker='o', s=40, label='投放点')
ax3d.scatter(p_dets_opt[:, 0], p_dets_opt[:, 1], p_dets_opt[:, 2], c='purple', marker='*', s=60, label='起爆点')
ax3d.scatter(*P_T, c='c', s=200, marker='s', label='真目标')
ax3d.scatter(*P_FT, c='k', s=200, marker='x', label='假目标')
ax3d.set_xlabel('X (m)')
ax3d.set_ylabel('Y (m)')
ax3d.set_zlabel('Z (m)')
ax3d.set_title('图1: 最优策略三维时序轨迹图')
ax3d.set_xlim(7500, 12500)
ax3d.set_ylim(150, 350)
ax3d.set_zlim(0, 1000)
handles, labels = ax3d.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax3d.legend(by_label.values(), by_label.keys())
center_point = np.mean(p_dets_opt, axis=0)
view_range = 1500
ax3d.set_xlim(center_point[0] - view_range, center_point[0] + view_range)
ax3d.set_ylim(center_point[1] - view_range, center_point[1] + view_range)
ax3d.set_zlim(max(0, center_point[2] - view_range), center_point[2] + view_range)
plt.savefig(os.path.join(output_dir, 'problem3_3d_trajectory.png'))
plt.close(fig3d)
print(f'图1已保存至 {output_dir}/problem3_3d_trajectory.png')
fig2, ax2 = plt.subplots(figsize=(15, 6))
ax2.set_xlabel('时间 (秒)')
ax2.set_title('图2: 最优策略任务时序甘特图')
ax2.set_yticks([0, 1])
ax2.set_yticklabels(['M1被遮蔽状态', '无人机FY1事件'])
ax2.set_ylim(-0.5, 1.5)
ax2.grid(True, axis='x')
concealment_intervals = []
in_conceal = False
for t_idx, is_c in enumerate(concealment_timeline):
    if is_c and (not in_conceal):
        start = time_axis_plot[t_idx]
        in_conceal = True
    elif not is_c and in_conceal:
        end = time_axis_plot[t_idx - 1]
        concealment_intervals.append((start, end - start))
        in_conceal = False
if in_conceal:
    concealment_intervals.append((start, time_axis_plot[-1] - start))
if concealment_intervals:
    ax2.broken_barh(concealment_intervals, (-0.4, 0.8), facecolors='green', label=f'总有效遮蔽时长: {gbest_fit:.2f}s')
for i in range(3):
    ax2.plot(t_drops_opt[i], 1, 'o', c='blue', markersize=8, label='投放' if i == 0 else '')
    ax2.plot(t_dets_opt[i], 1, '*', c='purple', markersize=10, label='起爆' if i == 0 else '')
    ax2.add_patch(plt.Rectangle((t_dets_opt[i], 0.7), 20, 0.6, color='gray', alpha=0.3, label='烟幕潜在有效期' if i == 0 else ''))
handles, labels = ax2.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax2.legend(by_label.values(), by_label.keys(), loc='upper right')
plt.savefig(os.path.join(output_dir, 'problem3_gantt_chart.png'))
plt.close(fig2)
print(f'图2已保存至 {output_dir}/problem3_gantt_chart.png')

  ```
)
#appendix(
  "问题3_圆柱体精确计算.py",
  ```py
import numpy as np
import time
import math
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAX = math.sqrt(2 * (P_F1_0[2] + R_C) / -G[2])
T_CYLINDER_BASE_CENTER = np.array([0.0, 200.0, 0.0])
T_CYLINDER_RADIUS = 7.0
T_CYLINDER_HEIGHT = 10.0
np.set_printoptions(precision=4, suppress=True)
def get_cylinder_key_points(M):
    T_center_xy = T_CYLINDER_BASE_CENTER[:2]
    M_xy = M[:2]
    vec_v = T_center_xy - M_xy
    if np.linalg.norm(vec_v) == 0:
        return np.array([T_CYLINDER_BASE_CENTER + [0, 0, 5]])
    vec_perp = np.array([-vec_v[1], vec_v[0]]) / np.linalg.norm(vec_v)
    T_left_xy = T_center_xy - T_CYLINDER_RADIUS * vec_perp
    T_right_xy = T_center_xy + T_CYLINDER_RADIUS * vec_perp
    return np.array([[T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], T_CYLINDER_HEIGHT], [T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], 0], [T_left_xy[0], T_left_xy[1], T_CYLINDER_HEIGHT / 2], [T_right_xy[0], T_right_xy[1], T_CYLINDER_HEIGHT / 2], [T_CYLINDER_BASE_CENTER[0], T_CYLINDER_BASE_CENTER[1], T_CYLINDER_HEIGHT / 2]])
def get_cylinder_random_points(n_samples=200):
    points = []
    n_side = int(n_samples * (2 * T_CYLINDER_HEIGHT) / (2 * T_CYLINDER_HEIGHT + 2 * T_CYLINDER_RADIUS))
    n_caps = n_samples - n_side
    for _ in range(n_side):
        h, phi = (np.random.uniform(0, T_CYLINDER_HEIGHT), np.random.uniform(0, 2 * np.pi))
        points.append([T_CYLINDER_BASE_CENTER[0] + T_CYLINDER_RADIUS * np.cos(phi), T_CYLINDER_BASE_CENTER[1] + T_CYLINDER_RADIUS * np.sin(phi), h])
    for _ in range(n_caps):
        r, phi = (T_CYLINDER_RADIUS * np.sqrt(np.random.random()), np.random.uniform(0, 2 * np.pi))
        z = 0 if np.random.random() < 0.5 else T_CYLINDER_HEIGHT
        points.append([T_CYLINDER_BASE_CENTER[0] + r * np.cos(phi), T_CYLINDER_BASE_CENTER[1] + r * np.sin(phi), z])
    return np.array(points)
def is_concealed_cylinder(M, C, sample_points):
    cnt = 0
    sum = 0
    for T_k in sample_points:
        vec_MT, vec_MC = (T_k - M, C - M)
        norm_vec_MT = np.linalg.norm(vec_MT)
        if norm_vec_MT < 1e-06:
            continue
        k = np.dot(vec_MC, vec_MT) / norm_vec_MT ** 2
        if k < 0:
            d = np.linalg.norm(vec_MC)
        elif k > 1:
            d = np.linalg.norm(T_k - C)
        else:
            d = np.linalg.norm(np.cross(vec_MT, vec_MC)) / norm_vec_MT
        if d <= R_C:
            cnt += 1
        sum += 1
    if cnt == sum:
        return True
    return False
def calculate_T_total_coarse(x):
    v_f1, theta_mapped, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = x
    if theta_mapped <= 60:
        theta = theta_mapped
    else:
        theta = 330 + (theta_mapped - 60)
    t_drops = np.array([t_d1, t_d1 + dt_d2, t_d1 + dt_d2 + dt_d3])
    dt_dets = np.array([dt_det1, dt_det2, dt_det3])
    t_dets = t_drops + dt_dets
    if np.any(t_dets >= T_IMPACT):
        return 0.0
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    dt = 0.1
    time_axis = np.arange(0, T_IMPACT, dt)
    is_concealed = np.full(len(time_axis), False)
    for i in range(3):
        p_drop = P_F1_0 + v_f1_vec * t_drops[i]
        p_det = p_drop + v_f1_vec * dt_dets[i] + 0.5 * G * dt_dets[i] ** 2
        t_start, t_end = (t_dets[i], t_dets[i] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, len(time_axis))):
            if is_concealed[idx]:
                continue
            current_time = time_axis[idx]
            p_m1 = P_M1_0 + V_M1 * current_time
            p_c = p_det + V_C * (current_time - t_dets[i])
            key_points = get_cylinder_key_points(p_m1)
            if is_concealed_cylinder(p_m1, p_c, key_points):
                is_concealed[idx] = True
    return np.sum(is_concealed) * dt
def calculate_T_total_precise(x):
    print('\n正在对最优解进行高精度验算...')
    v_f1, theta_mapped, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = x
    if theta_mapped <= 60:
        theta = theta_mapped
    else:
        theta = 330 + (theta_mapped - 60)
    cylinder_points = get_cylinder_random_points(n_samples=500)
    t_drops = np.array([t_d1, t_d1 + dt_d2, t_d1 + dt_d2 + dt_d3])
    dt_dets = np.array([dt_det1, dt_det2, dt_det3])
    t_dets = t_drops + dt_dets
    if np.any(t_dets >= T_IMPACT):
        return 0.0
    theta_rad = np.deg2rad(theta)
    v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    dt = 0.01
    time_axis = np.arange(0, T_IMPACT, dt)
    is_concealed = np.full(len(time_axis), False)
    for i in range(3):
        p_drop = P_F1_0 + v_f1_vec * t_drops[i]
        p_det = p_drop + v_f1_vec * dt_dets[i] + 0.5 * G * dt_dets[i] ** 2
        t_start, t_end = (t_dets[i], t_dets[i] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, len(time_axis))):
            if is_concealed[idx]:
                continue
            current_time = time_axis[idx]
            p_m1 = P_M1_0 + V_M1 * current_time
            p_c = p_det + V_C * (current_time - t_dets[i])
            if is_concealed_cylinder(p_m1, p_c, cylinder_points):
                is_concealed[idx] = True
    return np.sum(is_concealed) * dt
n_particles, max_iter = (100, 150)
w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
bounds = [(70, 140), (0, 90), (0, 5), (1, 15), (1, 15), (0, DT_DET_MAX), (0, DT_DET_MAX), (0, DT_DET_MAX)]
lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
pos = np.zeros((n_particles, 8))
for i in range(8):
    pos[:, i] = np.random.uniform(lb[i], ub[i], n_particles)
vel = np.random.uniform(-1, 1, (n_particles, 8))
pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total_coarse(p) for p in pos])
gbest_pos = pbest_pos[np.argmax(pbest_fit)]
gbest_fit = np.max(pbest_fit)
start_time = time.time()
print('PSO 优化开始 (问题3 - 圆柱体模型)...')
for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = (np.random.random(8), np.random.random(8))
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] += vel[j]
        pos[j] = np.clip(pos[j], lb, ub)
        current_fit = calculate_T_total_coarse(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
    if np.max(pbest_fit) > gbest_fit:
        gbest_fit = np.max(pbest_fit)
        gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    print(f'迭代 {i + 1}/{max_iter}: 最长遮蔽时间(粗算) = {gbest_fit:.4f} 秒')
end_time = time.time()
print('\nPSO 优化完成！')
print(f'总耗时: {end_time - start_time:.2f} 秒')
print('-' * 50)
print(f'优化过程中找到的近似最长时长为: {gbest_fit:.4f} 秒')
final_precise_time = calculate_T_total_precise(gbest_pos)
print('-' * 50)
print(f'【最终结果】\n将真目标视为圆柱体，最优策略下的高精度有效遮蔽时长为: {final_precise_time:.4f} 秒')

  ```
)

#appendix(
  "以问题3为基准的三个参数灵敏度分析.py",
  ```py
import numpy as np
import time
import math
import os
import matplotlib.pyplot as plt
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_F1_0 = np.array([17800.0, 0.0, 1800.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
np.set_printoptions(precision=4, suppress=True)
def run_pso_optimization(missile_speed=300.0, smoke_radius=10.0, min_interval=1.0):
    V_M1 = missile_speed * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
    T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / missile_speed
    DT_DET_MAX = math.sqrt(2 * (P_F1_0[2] + smoke_radius) / -G[2])
    def calculate_T_total(x):
        v_f1, theta_mapped, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = x
        if theta_mapped <= 60:
            theta = theta_mapped
        else:
            theta = 330 + (theta_mapped - 60)
        t_drops = np.array([t_d1, t_d1 + dt_d2, t_d1 + dt_d2 + dt_d3])
        dt_dets = np.array([dt_det1, dt_det2, dt_det3])
        t_dets = t_drops + dt_dets
        if np.any(t_dets >= T_IMPACT):
            return 0.0
        theta_rad = np.deg2rad(theta)
        v_f1_vec = v_f1 * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
        dt = 0.04
        time_axis = np.arange(0, T_IMPACT, dt)
        is_concealed = np.full(len(time_axis), False)
        for i in range(3):
            p_drop = P_F1_0 + v_f1_vec * t_drops[i]
            p_det = p_drop + v_f1_vec * dt_dets[i] + 0.5 * G * dt_dets[i] ** 2
            t_start, t_end = (t_dets[i], t_dets[i] + 20.0)
            start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
            for idx in range(start_idx, min(end_idx, len(time_axis))):
                if is_concealed[idx]:
                    continue
                current_time = time_axis[idx]
                p_m1 = P_M1_0 + V_M1 * current_time
                p_c = p_det + V_C * (current_time - t_dets[i])
                vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
                norm_vec_mt = np.linalg.norm(vec_mt)
                if norm_vec_mt < 1e-06:
                    continue
                k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
                if k < 0:
                    d = np.linalg.norm(vec_mc)
                elif k > 1:
                    d = np.linalg.norm(P_T - p_c)
                else:
                    d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
                if d <= smoke_radius:
                    is_concealed[idx] = True
        return np.sum(is_concealed) * dt
    n_particles, max_iter = (100, 20)
    w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
    bounds = [(70, 140), (0, 90), (0, 5), (min_interval, 15), (min_interval, 15), (0, DT_DET_MAX), (0, DT_DET_MAX), (0, DT_DET_MAX)]
    lb, ub = (np.array([b[0] for b in bounds]), np.array([b[1] for b in bounds]))
    pos = np.zeros((n_particles, 8))
    for i in range(8):
        pos[:, i] = np.random.uniform(lb[i], ub[i], n_particles)
    vel = np.random.uniform(-1, 1, (n_particles, 8))
    pbest_pos = np.copy(pos)
    pbest_fit = np.array([calculate_T_total(p) for p in pos])
    gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    gbest_fit = np.max(pbest_fit)
    for i in range(max_iter):
        w = w_max - (w_max - w_min) * (i / max_iter)
        for j in range(n_particles):
            r1, r2 = (np.random.random(8), np.random.random(8))
            vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
            pos[j] += vel[j]
            pos[j] = np.clip(pos[j], lb, ub)
            current_fit = calculate_T_total(pos[j])
            if current_fit > pbest_fit[j]:
                pbest_fit[j] = current_fit
                pbest_pos[j] = pos[j]
        if np.max(pbest_fit) > gbest_fit:
            gbest_fit = np.max(pbest_fit)
            gbest_pos = pbest_pos[np.argmax(pbest_fit)]
    return gbest_fit
output_dir = 'Sensitivity_Analysis'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
start_time_total = time.time()
print('--- 1. 正在进行导弹速度灵敏度分析 ---')
missile_speeds = np.linspace(270, 330, 5)
speed_results = []
for speed in missile_speeds:
    print(f'  分析速度: {speed:.1f} m/s ...')
    result = run_pso_optimization(missile_speed=speed)
    speed_results.append(result)
fig1, ax1 = plt.subplots(figsize=(8, 6))
ax1.plot(missile_speeds, speed_results, 'o-', label='最优遮蔽时长')
ax1.set_xlabel('导弹速度 (m/s)')
ax1.set_ylabel('最大有效遮蔽时长 (s)')
ax1.set_title('灵敏度分析：导弹速度 vs 遮蔽时长')
ax1.grid(True)
ax1.legend()
plt.savefig(os.path.join(output_dir, 'sensitivity_missile_speed.png'))
plt.close(fig1)
print('图1已保存。')
print('\n--- 2. 正在进行烟幕有效半径灵敏度分析 ---')
smoke_radii = np.linspace(8, 12, 5)
radius_results = []
for radius in smoke_radii:
    print(f'  分析半径: {radius:.1f} m ...')
    result = run_pso_optimization(smoke_radius=radius)
    radius_results.append(result)
fig2, ax2 = plt.subplots(figsize=(8, 6))
ax2.plot(smoke_radii, radius_results, 's-', color='green', label='最优遮蔽时长')
ax2.set_xlabel('烟幕有效半径 (m)')
ax2.set_ylabel('最大有效遮蔽时长 (s)')
ax2.set_title('灵敏度分析：烟幕半径 vs 遮蔽时长')
ax2.grid(True)
ax2.legend()
plt.savefig(os.path.join(output_dir, 'sensitivity_smoke_radius.png'))
plt.close(fig2)
print('图2已保存。')
print('\n--- 3. 正在进行最小投放间隔灵敏度分析 ---')
launch_intervals = [1.0, 1.5, 2.0]
interval_results = []
for interval in launch_intervals:
    print(f'  分析最小间隔: {interval:.1f} s ...')
    result = run_pso_optimization(min_interval=interval)
    interval_results.append(result)
fig3, ax3 = plt.subplots(figsize=(8, 6))
bars = ax3.bar([str(i) for i in launch_intervals], interval_results, color='purple', width=0.5)
ax3.bar_label(bars, fmt='%.2f')
ax3.set_xlabel('最小投放间隔 (s)')
ax3.set_ylabel('最大有效遮蔽时长 (s)')
ax3.set_title('灵敏度分析：投放间隔 vs 遮蔽时长')
ax3.grid(axis='y')
plt.savefig(os.path.join(output_dir, 'sensitivity_launch_interval.png'))
plt.close(fig3)
print('图3已保存。')
print(f'\n灵敏度分析全部完成，总耗时: {time.time() - start_time_total:.2f} 秒')
print(f'所有图像已保存至 {output_dir} 文件夹。')

  ```
)

#appendix(
  "问题4_先贪心后联合优化.py",
  ```py
import numpy as np
import time
import math
import openpyxl
import pandas as pd
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
P_Fs_0 = [np.array([17800.0, 0.0, 1800.0]), np.array([12000.0, 1400.0, 1400.0]), np.array([6000.0, -3000.0, 700.0])]
UAV_NAMES = ['FY1', 'FY2', 'FY3']
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAXS = [math.sqrt(2 * (P_Fs_0[0][2] + R_C) / -G[2]), math.sqrt(2 * (P_Fs_0[1][2] + R_C) / -G[2]), math.sqrt(2 * (P_Fs_0[2][2] + R_C) / -G[2])]
np.set_printoptions(precision=2, suppress=True)
def angle_to_compass(angle_deg):
    angle_deg = angle_deg % 360
    directions = {'东 (East)': (0, 22.5), '东北 (Northeast)': (22.5, 67.5), '北 (North)': (67.5, 112.5), '西北 (Northwest)': (112.5, 157.5), '西 (West)': (157.5, 202.5), '西南 (Southwest)': (202.5, 247.5), '南 (South)': (247.5, 292.5), '东南 (Southeast)': (292.5, 337.5)}
    for direction, (lower, upper) in directions.items():
        if lower <= angle_deg < upper:
            return direction
    return '东 (East)'
def calculate_T_total_12d(x):
    params_list = []
    params_reshaped = x.reshape(3, 4)
    for i in range(3):
        params_list.append((i, params_reshaped[i]))
    return calculate_T_total(params_list)
def calculate_T_total(strategy_list):
    dt = 0.05
    total_time_steps = math.ceil(T_IMPACT / dt)
    is_concealed = np.full(total_time_steps, False)
    individual_times = [0.0] * 3
    for uav_idx, params in strategy_list:
        _, _, t_drop, dt_det = params
        if t_drop + dt_det >= T_IMPACT:
            return (0.0, [0.0, 0.0, 0.0])
    for uav_idx, params in strategy_list:
        v_f, theta, t_drop, dt_det = params
        p_f_0 = P_Fs_0[uav_idx]
        theta_rad = np.deg2rad(theta)
        v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
        p_drop = p_f_0 + v_f_vec * t_drop
        p_det = p_drop + v_f_vec * dt_det + 0.5 * G * dt_det ** 2
        t_start, t_end = (t_drop + dt_det, t_drop + dt_det + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            p_m1 = P_M1_0 + V_M1 * current_time
            dt_prime = current_time - (t_drop + dt_det)
            p_c = p_det + V_C * dt_prime
            m, c, t_target = (p_m1, p_c, P_T)
            vec_mt, vec_mc = (t_target - m, c - m)
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-06:
                continue
            k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
            if k < 0:
                d = np.linalg.norm(vec_mc)
            elif k > 1:
                d = np.linalg.norm(t_target - c)
            else:
                d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C:
                individual_times[uav_idx] += dt
                is_concealed[idx] = True
    total_time_union = np.sum(is_concealed) * dt
    return (total_time_union, individual_times)
def pso_optimizer(uav_idx, fixed_strategies=[], stage_name=''):
    n_particles, max_iter = (100, 300)
    w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
    bounds = [(70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[uav_idx])]
    lb = np.array([b[0] for b in bounds])
    ub = np.array([b[1] for b in bounds])
    pos = np.random.rand(n_particles, 4) * (ub - lb) + lb
    vel = np.random.uniform(-1, 1, (n_particles, 4))
    pbest_pos = np.copy(pos)
    pbest_fit = np.array([calculate_T_total(fixed_strategies + [(uav_idx, p)])[0] for p in pos])
    best_idx = np.argmax(pbest_fit)
    gbest_pos = pbest_pos[best_idx]
    gbest_fit = pbest_fit[best_idx]
    for i in range(max_iter):
        w = w_max - (w_max - w_min) * (i / max_iter)
        for j in range(n_particles):
            r1, r2 = (np.random.random(4), np.random.random(4))
            vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
            pos[j] = pos[j] + vel[j]
            pos[j] = np.clip(pos[j], lb, ub)
            current_fit, _ = calculate_T_total(fixed_strategies + [(uav_idx, pos[j])])
            if current_fit > pbest_fit[j]:
                pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
        best_idx_iter = np.argmax(pbest_fit)
        if pbest_fit[best_idx_iter] > gbest_fit:
            gbest_fit, gbest_pos = (pbest_fit[best_idx_iter], pbest_pos[best_idx_iter])
        if (i + 1) % 20 == 0:
            print(f'  -> {stage_name} - 迭代 {i + 1}/{max_iter}: 当前最优 = {gbest_fit:.4f} 秒')
    return (gbest_pos, gbest_fit)
start_time = time.time()
print('分阶段贪心优化开始 (问题4)...')
print('\n--- 阶段一：寻找单机作战能力最强的无人机 (MVP) ---')
stage1_results = []
for i in range(3):
    print(f'正在优化无人机 {UAV_NAMES[i]} 的单机策略...')
    best_sol, best_fit = pso_optimizer(uav_idx=i, fixed_strategies=[], stage_name=f'{UAV_NAMES[i]} 单机')
    stage1_results.append({'uav_idx': i, 'sol': best_sol, 'fit': best_fit})
    print(f' -> {UAV_NAMES[i]} 最大单机贡献: {best_fit:.4f} 秒')
mvp = max(stage1_results, key=lambda x: x['fit'])
remaining_indices = [i for i in range(3) if i != mvp['uav_idx']]
print(f"\n阶段一完成: {UAV_NAMES[mvp['uav_idx']]} 是MVP, 贡献 {mvp['fit']:.4f} 秒。")
print('\n--- 阶段二：为MVP寻找最佳搭档 ---')
stage2_results = []
fixed_mvp = [(mvp['uav_idx'], mvp['sol'])]
for i in remaining_indices:
    print(f'正在优化 {UAV_NAMES[i]} 与MVP的协同策略...')
    best_sol, best_fit = pso_optimizer(uav_idx=i, fixed_strategies=fixed_mvp, stage_name=f'MVP + {UAV_NAMES[i]}')
    stage2_results.append({'uav_idx': i, 'sol': best_sol, 'fit': best_fit})
    print(f' -> MVP + {UAV_NAMES[i]} 最大协同时间: {best_fit:.4f} 秒')
partner = max(stage2_results, key=lambda x: x['fit'])
final_idx = [i for i in remaining_indices if i != partner['uav_idx']][0]
print(f"\n阶段二完成: {UAV_NAMES[partner['uav_idx']]} 是最佳搭档, 组合贡献 {partner['fit']:.4f} 秒。")
print('\n--- 阶段三：为二人组寻找最终补位 ---')
fixed_duo = [(mvp['uav_idx'], mvp['sol']), (partner['uav_idx'], partner['sol'])]
print(f'正在优化 {UAV_NAMES[final_idx]} 的补位策略...')
final_sol, final_fit = pso_optimizer(uav_idx=final_idx, fixed_strategies=fixed_duo, stage_name='最终补位')
print(f'\n阶段三完成: 最终三人协同时间为 {final_fit:.4f} 秒。')
greedy_strategies = [None] * 3
greedy_strategies[mvp['uav_idx']] = mvp['sol']
greedy_strategies[partner['uav_idx']] = partner['sol']
greedy_strategies[final_idx] = final_sol
greedy_solution_12d = np.concatenate(greedy_strategies)
print('\n--- 阶段四：以贪心结果为种子进行最终联合优化 ---')
n_particles, max_iter = (100, 200)
w_max, w_min, c1, c2 = (0.9, 0.4, 2.0, 2.0)
bounds_12d = [(70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[0]), (70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[1]), (70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[2])]
lb_12d = np.array([b[0] for b in bounds_12d])
ub_12d = np.array([b[1] for b in bounds_12d])
pos = np.random.rand(n_particles, 12) * (ub_12d - lb_12d) + lb_12d
pos[0] = greedy_solution_12d
vel = np.random.uniform(-1, 1, (n_particles, 12))
pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total_12d(p)[0] for p in pos])
best_idx = np.argmax(pbest_fit)
gbest_pos = pbest_pos[best_idx]
gbest_fit = pbest_fit[best_idx]
for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = (np.random.random(12), np.random.random(12))
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] = pos[j] + vel[j]
        pos[j] = np.clip(pos[j], lb_12d, ub_12d)
        current_fit, _ = calculate_T_total_12d(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = (current_fit, pos[j])
    best_idx_iter = np.argmax(pbest_fit)
    if pbest_fit[best_idx_iter] > gbest_fit:
        gbest_fit, gbest_pos = (pbest_fit[best_idx_iter], pbest_pos[best_idx_iter])
    print(f'  -> 联合优化 - 迭代 {i + 1}/{max_iter}: 当前最优 = {gbest_fit:.4f} 秒')
final_strategies_12d = gbest_pos
end_time = time.time()
print('\n混合优化完成！')
print(f'总耗时: {end_time - start_time:.2f} 秒')
print('-' * 50)
_, gbest_individual_fits = calculate_T_total_12d(final_strategies_12d)
params_opt = final_strategies_12d.reshape(3, 4)
results_data = []
print('找到的最优协同策略为:')
for i in range(3):
    v_f_opt, theta_opt, t_drop_opt, dt_det_opt = params_opt[i]
    p_f_0_opt = P_Fs_0[i]
    theta_rad_opt = np.deg2rad(theta_opt)
    direction_vector = np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt)])
    compass_direction = angle_to_compass(theta_opt)
    v_f_vec_opt = v_f_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
    p_drop_opt = p_f_0_opt + v_f_vec_opt * t_drop_opt
    p_det_opt = p_drop_opt + v_f_vec_opt * dt_det_opt + 0.5 * G * dt_det_opt ** 2
    t_det_opt = t_drop_opt + dt_det_opt
    print(f'\n--- 无人机 {UAV_NAMES[i]} ---')
    print(f'  - 飞行速度: {v_f_opt:.4f} m/s')
    print(f'  - 飞行方向 (角度): {theta_opt:.4f} 度 ({compass_direction})')
    print(f'  - 关键时间点:')
    print(f'    - 投放时刻: {t_drop_opt:.4f} 秒')
    print(f'    - 起爆延迟: {dt_det_opt:.4f} 秒')
    print(f'    - 爆炸时刻: {t_det_opt:.4f} 秒')
    print(f'  - 独立有效遮蔽时长: {gbest_individual_fits[i]:.4f} 秒')
    print(f'  - 关键点坐标:')
    print(f"    - 投放点: [{'   '.join([f'{coord:.2f}' for coord in p_drop_opt])}]")
    print(f"    - 起爆点: [{'   '.join([f'{coord:.2f}' for coord in p_det_opt])}]")
    results_data.append({'无人机编号': UAV_NAMES[i], '无人机运动方向': theta_opt, '无人机运动速度 (m/s)': v_f_opt, '烟幕干扰弹投放点的x坐标 (m)': p_drop_opt[0], '烟幕干扰弹投放点的y坐标 (m)': p_drop_opt[1], '烟幕干扰弹投放点的z坐标 (m)': p_drop_opt[2], '烟幕干扰弹起爆点的x坐标 (m)': p_det_opt[0], '烟幕干扰弹起爆点的y坐标 (m)': p_det_opt[1], '烟幕干扰弹起爆点的z坐标 (m)': p_det_opt[2], '有效干扰时长 (s)': gbest_individual_fits[i]})
print('-' * 50)
print(f'对应的最长有效遮蔽时长 (并集) 为: {gbest_fit:.4f} 秒')
try:
    workbook = openpyxl.load_workbook('result2.xlsx')
    sheet = workbook.active
    for i in range(len(results_data)):
        row_to_write = i + 2
        sheet.cell(row=row_to_write, column=2, value=results_data[i]['无人机运动方向'])
        sheet.cell(row=row_to_write, column=3, value=results_data[i]['无人机运动速度 (m/s)'])
        sheet.cell(row=row_to_write, column=4, value=results_data[i]['烟幕干扰弹投放点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=5, value=results_data[i]['烟幕干扰弹投放点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=6, value=results_data[i]['烟幕干扰弹投放点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=7, value=results_data[i]['烟幕干扰弹起爆点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=8, value=results_data[i]['烟幕干扰弹起爆点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=9, value=results_data[i]['烟幕干扰弹起爆点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=10, value=results_data[i]['有效干扰时长 (s)'])
    output_filename = 'result2_filled.xlsx'
    workbook.save(output_filename)
    print('-' * 50)
    print(f'结果已成功写入到 {output_filename} 文件中，并保留了原有格式。')
except FileNotFoundError:
    print('-' * 50)
    print('错误：未在程序同目录下找到 result2.xlsx 文件。')
except ImportError:
    print('-' * 50)
    print('错误：需要安装 openpyxl 和 pandas 库才能执行此操作。')
except Exception as e:
    print('-' * 50)
    print(f'写入Excel时发生错误: {e}')

  ```
)
#appendix(
  "问题4_由xls文件可视化绘图.py",
  ```py
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
import math
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
P_Fs_0 = {'FY1': np.array([17800.0, 0.0, 1800.0]), 'FY2': np.array([12000.0, 1400.0, 1400.0]), 'FY3': np.array([6000.0, -3000.0, 700.0])}
UAV_NAMES = ['FY1', 'FY2', 'FY3']
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
np.set_printoptions(precision=4, suppress=True)
try:
    df = pd.read_excel('14_9.xlsx')
    print('成功读取结果文件。')
except FileNotFoundError:
    print("错误：未在程序同目录下找到 '14_9.xlsx' 文件。请确保文件名正确。")
    exit()
except Exception as e:
    print(f'读取Excel文件时发生错误: {e}')
    exit()
print('正在反向推算 t_drop 和 Δt_det...')
strategies = []
for index, row in df.iterrows():
    if pd.isna(row['无人机编号']):
        continue
    uav_name = row['无人机编号']
    p_f_0 = P_Fs_0[uav_name]
    v_f = row['无人机运动速度 (m/s)']
    theta = row['无人机运动方向']
    p_drop = np.array([row['烟幕干扰弹投放点的x坐标 (m)'], row['烟幕干扰弹投放点的y坐标 (m)'], row['烟幕干扰弹投放点的z坐标 (m)']])
    p_det = np.array([row['烟幕干扰弹起爆点的x坐标 (m)'], row['烟幕干扰弹起爆点的y坐标 (m)'], row['烟幕干扰弹起爆点的z坐标 (m)']])
    theta_rad = np.deg2rad(theta)
    v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    t_drop = np.dot(p_drop - p_f_0, v_f_vec) / np.dot(v_f_vec, v_f_vec)
    z_diff = p_det[2] - p_drop[2]
    if G[2] != 0 and z_diff / G[2] >= 0:
        dt_det = math.sqrt(2 * z_diff / G[2])
    else:
        dt_det = 0
    strategies.append({'uav_name': uav_name, 'uav_idx': UAV_NAMES.index(uav_name), 'v_f': v_f, 'theta': theta, 't_drop': t_drop, 'dt_det': dt_det, 'p_drop': p_drop, 'p_det': p_det, 'v_f_vec': v_f_vec})
print('关键时间参数还原成功。')
output_dir = 'Problem4_Analysis'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
time_vector = np.arange(0, T_IMPACT, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in time_vector])
uav_trajs, proj_trajs = ([], [])
for strat in strategies:
    t_det = strat['t_drop'] + strat['dt_det']
    uav_trajs.append(np.array([P_Fs_0[strat['uav_name']] + strat['v_f_vec'] * t for t in time_vector if t <= strat['t_drop']]))
    p_traj_t = np.arange(strat['t_drop'], t_det, 0.1)
    if len(p_traj_t) > 0:
        proj_trajs.append(np.array([strat['p_drop'] + strat['v_f_vec'] * (t - strat['t_drop']) + 0.5 * G * (t - strat['t_drop']) ** 2 for t in p_traj_t]))
dt_plot = 0.1
time_axis_plot = np.arange(0, T_IMPACT, dt_plot)
concealment_timeline = np.full(len(time_axis_plot), False)
for strat in strategies:
    t_start = strat['t_drop'] + strat['dt_det']
    t_end = t_start + 20.0
    for t_idx, t in enumerate(time_axis_plot):
        if t >= t_start and t < t_end:
            p_m1 = P_M1_0 + V_M1 * t
            p_c = strat['p_det'] + V_C * (t - t_start)
            vec_mt, vec_mc = (P_T - p_m1, p_c - p_m1)
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-06:
                continue
            k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
            if k < 0:
                d = np.linalg.norm(vec_mc)
            elif k > 1:
                d = np.linalg.norm(P_T - p_c)
            else:
                d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C:
                concealment_timeline[t_idx] = True
print('正在生成可视化图片...')
fig3d = plt.figure(figsize=(14, 10))
ax3d = fig3d.add_subplot(111, projection='3d')
colors = plt.cm.viridis(np.linspace(0, 1, 3))
ax3d.plot(m1_traj[:, 0], m1_traj[:, 1], m1_traj[:, 2], c='r', ls='--', label='导弹M1轨迹')
for i, strat in enumerate(strategies):
    ax3d.plot(uav_trajs[i][:, 0], uav_trajs[i][:, 1], uav_trajs[i][:, 2], color=colors[i], label=f"无人机{strat['uav_name']}轨迹")
    ax3d.plot(proj_trajs[i][:, 0], proj_trajs[i][:, 1], proj_trajs[i][:, 2], color=colors[i], ls=':')
    ax3d.scatter(*strat['p_drop'], color=colors[i], marker='o', s=50, label=f"{strat['uav_name']}投放点")
    ax3d.scatter(*strat['p_det'], color=colors[i], marker='*', s=80, label=f"{strat['uav_name']}起爆点")
ax3d.scatter(*P_T, c='c', s=200, marker='s', label='真目标')
ax3d.scatter(*P_FT, c='k', s=200, marker='x', label='假目标')
ax3d.set_xlabel('X (m)')
ax3d.set_ylabel('Y (m)')
ax3d.set_zlabel('Z (m)')
ax3d.set_title('图1: 最优协同策略三维轨迹图')
handles, labels = ax3d.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax3d.legend(by_label.values(), by_label.keys())
plt.savefig(os.path.join(output_dir, 'problem4_3d_trajectory.png'))
plt.close(fig3d)
print(f'图1已保存至 {output_dir}/problem4_3d_trajectory.png')
fig2, ax2 = plt.subplots(figsize=(15, 6))
ax2.set_xlabel('时间 (秒)')
ax2.set_title('图2: 任务时序与遮蔽效果甘特图')
y_labels = ['M1被遮蔽状态'] + UAV_NAMES
ax2.set_yticks(np.arange(len(y_labels)))
ax2.set_yticklabels(y_labels)
ax2.set_ylim(-0.5, len(y_labels) - 0.5)
ax2.grid(True, axis='x')
concealment_intervals = []
in_conceal = False
for t_idx, is_c in enumerate(concealment_timeline):
    if is_c and (not in_conceal):
        start = time_axis_plot[t_idx]
        in_conceal = True
    elif not is_c and in_conceal:
        end = time_axis_plot[t_idx - 1]
        concealment_intervals.append((start, end - start))
        in_conceal = False
if in_conceal:
    concealment_intervals.append((start, time_axis_plot[-1] - start))
if concealment_intervals:
    ax2.broken_barh(concealment_intervals, (-0.4, 0.8), facecolors='green', label='M1实际被遮蔽')
smoke_duration_intervals = [[] for _ in range(3)]
for strat in strategies:
    uav_idx = strat['uav_idx']
    start_time = strat['t_drop'] + strat['dt_det']
    duration = min(20.0, T_IMPACT - start_time)
    if duration > 0:
        smoke_duration_intervals[uav_idx].append((start_time, duration))
colors = plt.cm.viridis(np.linspace(0, 1, 3))
for i in range(3):
    if smoke_duration_intervals[i]:
        ax2.broken_barh(smoke_duration_intervals[i], (i + 1 - 0.3, 0.6), facecolors=colors[i], alpha=0.3)
for i, strat in enumerate(strategies):
    uav_y_pos = i + 1
    ax2.plot(strat['t_drop'], uav_y_pos, 'o', c=colors[i], markersize=8, label=f"{strat['uav_name']}投放")
    ax2.plot(strat['t_drop'] + strat['dt_det'], uav_y_pos, '*', c=colors[i], markersize=10, label=f"{strat['uav_name']}起爆")
from matplotlib.patches import Patch
handles, labels = ax2.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
legend_elements = list(by_label.values())
legend_elements.insert(0, Patch(facecolor='gray', alpha=0.3, label='烟幕弹有效期 (20s)'))
legend_elements.insert(0, Patch(facecolor='green', label='M1实际被遮蔽'))
ax2.legend(handles=legend_elements, loc='upper right')
plt.savefig(os.path.join(output_dir, 'problem4_gantt_chart.png'))
plt.close(fig2)
print(f'图2已保存至 {output_dir}/problem4_gantt_chart.png')
print('\n所有图片已成功生成。')

  ```
)
#appendix(
  "问题5_协同优化算法并绘图.py",
  ```py
import numpy as np
import time
import math
import openpyxl
import pandas as pd
import random
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_Ms_0 = [np.array([20000.0, 0.0, 2000.0]), np.array([19000.0, 600.0, 2100.0]), np.array([18000.0, -600.0, 1900.0])]
P_Fs_0 = [np.array([17800.0, 0.0, 1800.0]), np.array([12000.0, 1400.0, 1400.0]), np.array([6000.0, -3000.0, 700.0]), np.array([11000.0, 2000.0, 1800.0]), np.array([13000.0, -2000.0, 1300.0])]
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
UAV_NAMES = ['FY1', 'FY2', 'FY3', 'FY4', 'FY5']
MISSILE_NAMES = ['M1', 'M2', 'M3']
V_Ms = [300.0 * ((P_FT - p) / np.linalg.norm(P_FT - p)) for p in P_Ms_0]
T_IMPACTS = [np.linalg.norm(p - P_FT) / 300.0 for p in P_Ms_0]
T_IMPACT_MIN = min(T_IMPACTS)
DT_DET_MAXS = [math.sqrt(2 * (p[2] + R_C) / -G[2]) for p in P_Fs_0]
np.set_printoptions(precision=4, suppress=True)
def calculate_T_total(full_40d_sol):
    all_uav_params = full_40d_sol.reshape(5, 8)
    dt = 0.1
    total_time_steps = math.ceil(T_IMPACT_MIN / dt)
    active_clouds = []
    for i in range(5):
        v_f, theta, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = all_uav_params[i]
        if t_d1 >= T_IMPACT_MIN:
            continue
        t_drops = [t_d1]
        if t_d1 + dt_d2 < T_IMPACT_MIN:
            t_drops.append(t_d1 + dt_d2)
        if t_d1 + dt_d2 + dt_d3 < T_IMPACT_MIN:
            t_drops.append(t_d1 + dt_d2 + dt_d3)
        dt_dets = [dt_det1, dt_det2, dt_det3]
        theta_rad = np.deg2rad(theta)
        v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
        for j in range(len(t_drops)):
            t_det = t_drops[j] + dt_dets[j]
            if t_det < T_IMPACT_MIN:
                p_drop = P_Fs_0[i] + v_f_vec * t_drops[j]
                p_det = p_drop + v_f_vec * dt_dets[j] + 0.5 * G * dt_dets[j] ** 2
                active_clouds.append({'p_det': p_det, 't_det': t_det})
    if not active_clouds:
        return (0.0, [0.0, 0.0, 0.0])
    timelines = [np.full(total_time_steps, False) for _ in range(3)]
    for cloud in active_clouds:
        t_start, t_end = (cloud['t_det'], cloud['t_det'] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            for m_idx in range(3):
                if timelines[m_idx][idx]:
                    continue
                p_m = P_Ms_0[m_idx] + V_Ms[m_idx] * current_time
                dt_prime = current_time - cloud['t_det']
                p_c = cloud['p_det'] + V_C * dt_prime
                vec_mt = P_T - p_m
                norm_vec_mt = np.linalg.norm(vec_mt)
                if norm_vec_mt < 1e-06:
                    continue
                vec_mc = p_c - p_m
                k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
                if k < 0:
                    d = np.linalg.norm(vec_mc)
                elif k > 1:
                    d = np.linalg.norm(P_T - p_c)
                else:
                    d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
                if d <= R_C:
                    timelines[m_idx][idx] = True
    missile_conceal_times = [np.sum(tl) * dt for tl in timelines]
    total_score = sum(missile_conceal_times)
    return (total_score, missile_conceal_times)
n_pop = 50
max_gen = 250
F, CR = (0.7, 0.9)
bounds_list = []
for i in range(5):
    bounds_list.append([(70, 140), (0, 360), (0, T_IMPACT_MIN + 1), (1, T_IMPACT_MIN), (1, T_IMPACT_MIN), (0, DT_DET_MAXS[i]), (0, DT_DET_MAXS[i]), (0, DT_DET_MAXS[i])])
lbs, ubs, dim = ([np.array([b[0] for b in bounds]) for bounds in bounds_list], [np.array([b[1] for b in bounds]) for bounds in bounds_list], 8)
populations = [np.random.rand(n_pop, dim) * (ubs[i] - lbs[i]) + lbs[i] for i in range(5)]
bsf_sols = [pop[0] for pop in populations]
gbest_sol = np.concatenate(bsf_sols)
gbest_fit, _ = calculate_T_total(gbest_sol)
start_time = time.time()
print('CCDE 优化开始 (问题5)...')
for gen in range(max_gen):
    for i in range(5):
        pop = populations[i]
        lb, ub = (lbs[i], ubs[i])
        context_sols = bsf_sols[:i] + bsf_sols[i + 1:]
        for j in range(n_pop):
            idxs = [idx for idx in range(n_pop) if idx != j]
            r1, r2, r3 = pop[np.random.choice(idxs, 3, replace=False)]
            mutant = np.clip(r1 + F * (r2 - r3), lb, ub)
            cross_points = np.random.rand(dim) < CR
            if not np.any(cross_points):
                cross_points[np.random.randint(0, dim)] = True
            trial = np.where(cross_points, mutant, pop[j])
            complete_sol_trial = np.concatenate(context_sols[:i] + [trial] + context_sols[i:])
            trial_fitness, _ = calculate_T_total(complete_sol_trial)
            complete_sol_current = np.concatenate(context_sols[:i] + [pop[j]] + context_sols[i:])
            current_fitness, _ = calculate_T_total(complete_sol_current)
            if trial_fitness > current_fitness:
                pop[j] = trial
        temp_fits = []
        for ind in pop:
            complete_sol = np.concatenate(context_sols[:i] + [ind] + context_sols[i:])
            fit, _ = calculate_T_total(complete_sol)
            temp_fits.append(fit)
        best_idx_sub = np.argmax(temp_fits)
        bsf_sols[i] = pop[best_idx_sub]
    current_gbest_sol = np.concatenate(bsf_sols)
    current_gbest_fit, _ = calculate_T_total(current_gbest_sol)
    if current_gbest_fit > gbest_fit:
        gbest_fit = current_gbest_fit
        gbest_sol = current_gbest_sol
    print(f'迭代 {gen + 1}/{max_gen}: 最高得分 (时长总和) = {gbest_fit:.4f}')
end_time = time.time()
print('\nCCDE 优化完成！')
final_score, final_missile_times = calculate_T_total(gbest_sol)
print(f'总耗时: {end_time - start_time:.2f} 秒')
print(f'找到的最高得分为 (各导弹遮蔽时长之和): {final_score:.4f}')
print('各导弹被遮蔽总时长(并集):')
for i in range(3):
    print(f'  - {MISSILE_NAMES[i]}: {final_missile_times[i]:.4f} 秒')
print('-' * 50)
all_uav_params = gbest_sol.reshape(5, 8)
results_data = []
active_projectiles = []
for i in range(5):
    v_f, theta, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = all_uav_params[i]
    if t_d1 >= T_IMPACT_MIN:
        continue
    t_drops = [t_d1]
    if t_d1 + dt_d2 < T_IMPACT_MIN:
        t_drops.append(t_d1 + dt_d2)
    if t_d1 + dt_d2 + dt_d3 < T_IMPACT_MIN:
        t_drops.append(t_d1 + dt_d2 + dt_d3)
    dt_dets, theta_rad = ([dt_det1, dt_det2, dt_det3], np.deg2rad(theta))
    v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    for j in range(len(t_drops)):
        t_det = t_drops[j] + dt_dets[j]
        p_drop = P_Fs_0[i] + v_f_vec * t_drops[j]
        p_det = p_drop + v_f_vec * dt_dets[j] + 0.5 * G * dt_dets[j] ** 2
        active_projectiles.append({'uav_idx': i, 'proj_idx': j, 'p_drop': p_drop, 'p_det': p_det, 't_drop': t_drops[j], 't_det': t_det, 'v_f_vec': v_f_vec, 'v_f': v_f, 'theta': theta})
output_dir = 'Problem5_Analysis_3'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
dt_plot = 0.1
time_axis = np.arange(0, T_IMPACT_MIN, dt_plot)
missile_timelines = [np.full(len(time_axis), False) for _ in range(3)]
uav_contributions = np.zeros(5)
for t_idx, t in enumerate(time_axis):
    for m_idx in range(3):
        p_m = P_Ms_0[m_idx] + V_Ms[m_idx] * t
        for proj in active_projectiles:
            if t >= proj['t_det'] and t < proj['t_det'] + 20:
                p_c = proj['p_det'] + V_C * (t - proj['t_det'])
                vec_mt, vec_mc = (P_T - p_m, p_c - p_m)
                norm_vec_mt = np.linalg.norm(vec_mt)
                if norm_vec_mt < 1e-06:
                    continue
                k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
                if k < 0:
                    d = np.linalg.norm(vec_mc)
                elif k > 1:
                    d = np.linalg.norm(P_T - p_c)
                else:
                    d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
                if d <= R_C:
                    if not missile_timelines[m_idx][t_idx]:
                        missile_timelines[m_idx][t_idx] = True
                        contributors = []
                        for p_inner in active_projectiles:
                            if t >= p_inner['t_det'] and t < p_inner['t_det'] + 20:
                                if p_inner['uav_idx'] not in contributors:
                                    contributors.append(p_inner['uav_idx'])
                        if contributors:
                            for uav_idx in contributors:
                                uav_contributions[uav_idx] += dt_plot / len(contributors)
                    break
colors = plt.cm.jet(np.linspace(0, 1, 5))
fig1, ax1 = plt.subplots(figsize=(8, 6))
bars = ax1.bar(MISSILE_NAMES, final_missile_times, color=['#1f77b4', '#ff7f0e', '#2ca02c'])
ax1.set_ylabel('有效遮蔽时长 (秒)')
ax1.set_title('图1: 各导弹有效遮蔽时间分布')
for bar in bars:
    yval = bar.get_height()
    ax1.text(bar.get_x() + bar.get_width() / 2.0, yval, f'{yval:.2f}', va='bottom', ha='center')
avg_time = np.mean(final_missile_times)
ax1.axhline(avg_time, color='red', linestyle='--', label=f'平均遮蔽时长: {avg_time:.2f}s')
ax1.legend()
plt.savefig(os.path.join(output_dir, 'missile_concealment_distribution.png'))
plt.close(fig1)
print(f'图1已保存至 {output_dir}/missile_concealment_distribution.png')
fig2, ax2 = plt.subplots(figsize=(10, 6))
bars2 = ax2.bar(UAV_NAMES, uav_contributions, color='skyblue')
ax2.set_ylabel('贡献总时长 (秒)')
ax2.set_title('图2: 各无人机对总有效遮蔽时间的贡献')
for bar in bars2:
    yval = bar.get_height()
    ax2.text(bar.get_x() + bar.get_width() / 2.0, yval, f'{yval:.2f}', va='bottom', ha='center')
plt.savefig(os.path.join(output_dir, 'uav_contribution.png'))
plt.close(fig2)
print(f'图2已保存至 {output_dir}/uav_contribution.png')
fig3d = plt.figure(figsize=(14, 10))
ax3d = fig3d.add_subplot(111, projection='3d')
for i in range(3):
    ax3d.plot(P_Ms_0[i][0] + V_Ms[i][0] * time_axis, P_Ms_0[i][1] + V_Ms[i][1] * time_axis, P_Ms_0[i][2] + V_Ms[i][2] * time_axis, color='red', ls='--', label=f'导弹{MISSILE_NAMES[i]}轨迹' if i == 0 else '')
for proj in active_projectiles:
    uav_color = colors[proj['uav_idx']]
    drop_label = f"FY{proj['uav_idx'] + 1} 投放" if proj['proj_idx'] == 0 else None
    det_label = f"FY{proj['uav_idx'] + 1} 起爆" if proj['proj_idx'] == 0 else None
    ax3d.scatter(*proj['p_drop'], color=uav_color, marker='o', s=40, label=drop_label)
    ax3d.scatter(*proj['p_det'], color=uav_color, marker='*', s=60, label=det_label)
ax3d.scatter(*P_T, color='cyan', s=200, marker='s', label='真目标')
ax3d.scatter(*P_FT, color='black', s=200, marker='x', label='假目标')
ax3d.set_xlabel('X (m)')
ax3d.set_ylabel('Y (m)')
ax3d.set_zlabel('Z (m)')
ax3d.set_title('图3: 最优策略三维轨迹可视化')
handles, labels = ax3d.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax3d.legend(by_label.values(), by_label.keys())
plt.savefig(os.path.join(output_dir, '3d_trajectory_visualization.png'))
plt.close(fig3d)
print(f'图3已保存至 {output_dir}/3d_trajectory_visualization.png')
fig4, ax4 = plt.subplots(figsize=(15, 8))
y_labels = MISSILE_NAMES + UAV_NAMES
y_pos = np.arange(len(y_labels))
ax4.set_yticks(y_pos)
ax4.set_yticklabels(y_labels)
ax4.set_xlabel('时间 (秒)')
ax4.set_title('图4: 投放时序、烟幕有效期与导弹遮蔽区间')
for m_idx in range(3):
    intervals = []
    in_conceal = False
    for t_idx, is_c in enumerate(missile_timelines[m_idx]):
        if is_c and (not in_conceal):
            start = time_axis[t_idx]
            in_conceal = True
        elif not is_c and in_conceal:
            end = time_axis[t_idx - 1]
            intervals.append((start, end - start))
            in_conceal = False
    if in_conceal:
        intervals.append((start, time_axis[-1] - start))
    if intervals:
        ax4.broken_barh(intervals, (m_idx - 0.4, 0.8), facecolors=f'C{m_idx + 1}')
smoke_duration_intervals = [[] for _ in range(5)]
for proj in active_projectiles:
    start_time = proj['t_det']
    duration = min(20.0, T_IMPACT_MIN - start_time)
    if duration > 0:
        smoke_duration_intervals[proj['uav_idx']].append((start_time, duration))
for i in range(5):
    if smoke_duration_intervals[i]:
        ax4.broken_barh(smoke_duration_intervals[i], (3 + i - 0.3, 0.6), facecolors=colors[i], alpha=0.3)
for proj in active_projectiles:
    uav_y_pos = 3 + proj['uav_idx']
    drop_label = f"FY{proj['uav_idx'] + 1} 投放" if proj['proj_idx'] == 0 else None
    det_label = f"FY{proj['uav_idx'] + 1} 起爆" if proj['proj_idx'] == 0 else None
    ax4.plot(proj['t_drop'], uav_y_pos, 'o', color=colors[proj['uav_idx']], markersize=8, label=drop_label)
    ax4.plot(proj['t_det'], uav_y_pos, '*', color=colors[proj['uav_idx']], markersize=10, label=det_label)
ax4.grid(True, axis='x')
from matplotlib.patches import Patch
handles, labels = ax4.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
legend_elements = list(by_label.values())
legend_elements.insert(0, Patch(facecolor='gray', alpha=0.3, label='烟幕弹有效期 (20s)'))
for i in range(3):
    legend_elements.insert(0, Patch(facecolor=f'C{i + 1}', label=f'导弹{MISSILE_NAMES[i]}被遮蔽'))
ax4.legend(handles=legend_elements, loc='upper right')
plt.savefig(os.path.join(output_dir, 'gantt_chart_timeline.png'))
plt.close(fig4)
print(f'图4已保存至 {output_dir}/gantt_chart_timeline.png')
try:
    workbook = openpyxl.load_workbook('result3.xlsx')
    sheet = workbook.active
    for row in sheet.iter_rows(min_row=2, max_row=sheet.max_row):
        for cell in row:
            cell.value = None
    for row_idx, data_row in enumerate(results_data):
        row_to_write = row_idx + 2
        sheet.cell(row=row_to_write, column=1, value=data_row['无人机编号'])
        sheet.cell(row=row_to_write, column=2, value=data_row['无人机运动方向'])
        sheet.cell(row=row_to_write, column=3, value=data_row['无人机运动速度 (m/s)'])
        sheet.cell(row=row_to_write, column=4, value=data_row['烟幕干扰弹编号'])
        sheet.cell(row=row_to_write, column=5, value=data_row['烟幕干扰弹投放点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=6, value=data_row['烟幕干扰弹投放点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=7, value=data_row['烟幕干扰弹投放点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=8, value=data_row['烟幕干扰弹起爆点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=9, value=data_row['烟幕干扰弹起爆点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=10, value=data_row['烟幕干扰弹起爆点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=11, value=data_row['有效干扰时长 (s)'])
        sheet.cell(row=row_to_write, column=12, value=data_row['干扰的导弹编号'])
    output_filename = 'result3_3.xlsx'
    workbook.save(output_filename)
    print(f'\n结果已成功写入到 {output_filename} 文件中。')
except FileNotFoundError:
    print('\n错误：未在程序同目录下找到 result3.xlsx 文件。')
except Exception as e:
    print(f'\n写入Excel时发生错误: {e}')
import numpy as np
import time
import math
import openpyxl
import pandas as pd
import random
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_Ms_0 = [np.array([20000.0, 0.0, 2000.0]), np.array([19000.0, 600.0, 2100.0]), np.array([18000.0, -600.0, 1900.0])]
P_Fs_0 = [np.array([17800.0, 0.0, 1800.0]), np.array([12000.0, 1400.0, 1400.0]), np.array([6000.0, -3000.0, 700.0]), np.array([11000.0, 2000.0, 1800.0]), np.array([13000.0, -2000.0, 1300.0])]
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
UAV_NAMES = ['FY1', 'FY2', 'FY3', 'FY4', 'FY5']
MISSILE_NAMES = ['M1', 'M2', 'M3']
V_Ms = [300.0 * ((P_FT - p) / np.linalg.norm(P_FT - p)) for p in P_Ms_0]
T_IMPACTS = [np.linalg.norm(p - P_FT) / 300.0 for p in P_Ms_0]
T_IMPACT_MIN = min(T_IMPACTS)
DT_DET_MAXS = [math.sqrt(2 * (p[2] + R_C) / -G[2]) for p in P_Fs_0]
np.set_printoptions(precision=4, suppress=True)
def calculate_T_total(full_40d_sol):
    all_uav_params = full_40d_sol.reshape(5, 8)
    dt = 0.1
    total_time_steps = math.ceil(T_IMPACT_MIN / dt)
    active_clouds = []
    for i in range(5):
        v_f, theta, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = all_uav_params[i]
        if t_d1 >= T_IMPACT_MIN:
            continue
        t_drops = [t_d1]
        if t_d1 + dt_d2 < T_IMPACT_MIN:
            t_drops.append(t_d1 + dt_d2)
        if t_d1 + dt_d2 + dt_d3 < T_IMPACT_MIN:
            t_drops.append(t_d1 + dt_d2 + dt_d3)
        dt_dets = [dt_det1, dt_det2, dt_det3]
        theta_rad = np.deg2rad(theta)
        v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
        for j in range(len(t_drops)):
            t_det = t_drops[j] + dt_dets[j]
            if t_det < T_IMPACT_MIN:
                p_drop = P_Fs_0[i] + v_f_vec * t_drops[j]
                p_det = p_drop + v_f_vec * dt_dets[j] + 0.5 * G * dt_dets[j] ** 2
                active_clouds.append({'p_det': p_det, 't_det': t_det})
    if not active_clouds:
        return (0.0, [0.0, 0.0, 0.0])
    timelines = [np.full(total_time_steps, False) for _ in range(3)]
    for cloud in active_clouds:
        t_start, t_end = (cloud['t_det'], cloud['t_det'] + 20.0)
        start_idx, end_idx = (math.floor(t_start / dt), math.ceil(t_end / dt))
        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            for m_idx in range(3):
                if timelines[m_idx][idx]:
                    continue
                p_m = P_Ms_0[m_idx] + V_Ms[m_idx] * current_time
                dt_prime = current_time - cloud['t_det']
                p_c = cloud['p_det'] + V_C * dt_prime
                vec_mt = P_T - p_m
                norm_vec_mt = np.linalg.norm(vec_mt)
                if norm_vec_mt < 1e-06:
                    continue
                vec_mc = p_c - p_m
                k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
                if k < 0:
                    d = np.linalg.norm(vec_mc)
                elif k > 1:
                    d = np.linalg.norm(P_T - p_c)
                else:
                    d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
                if d <= R_C:
                    timelines[m_idx][idx] = True
    missile_conceal_times = [np.sum(tl) * dt for tl in timelines]
    total_score = sum(missile_conceal_times)
    return (total_score, missile_conceal_times)
n_pop = 50
max_gen = 250
F, CR = (0.7, 0.9)
bounds_list = []
for i in range(5):
    bounds_list.append([(70, 140), (0, 360), (0, T_IMPACT_MIN + 1), (1, T_IMPACT_MIN), (1, T_IMPACT_MIN), (0, DT_DET_MAXS[i]), (0, DT_DET_MAXS[i]), (0, DT_DET_MAXS[i])])
lbs, ubs, dim = ([np.array([b[0] for b in bounds]) for bounds in bounds_list], [np.array([b[1] for b in bounds]) for bounds in bounds_list], 8)
populations = [np.random.rand(n_pop, dim) * (ubs[i] - lbs[i]) + lbs[i] for i in range(5)]
bsf_sols = [pop[0] for pop in populations]
gbest_sol = np.concatenate(bsf_sols)
gbest_fit, _ = calculate_T_total(gbest_sol)
start_time = time.time()
print('CCDE 优化开始 (问题5)...')
for gen in range(max_gen):
    for i in range(5):
        pop = populations[i]
        lb, ub = (lbs[i], ubs[i])
        context_sols = bsf_sols[:i] + bsf_sols[i + 1:]
        for j in range(n_pop):
            idxs = [idx for idx in range(n_pop) if idx != j]
            r1, r2, r3 = pop[np.random.choice(idxs, 3, replace=False)]
            mutant = np.clip(r1 + F * (r2 - r3), lb, ub)
            cross_points = np.random.rand(dim) < CR
            if not np.any(cross_points):
                cross_points[np.random.randint(0, dim)] = True
            trial = np.where(cross_points, mutant, pop[j])
            complete_sol_trial = np.concatenate(context_sols[:i] + [trial] + context_sols[i:])
            trial_fitness, _ = calculate_T_total(complete_sol_trial)
            complete_sol_current = np.concatenate(context_sols[:i] + [pop[j]] + context_sols[i:])
            current_fitness, _ = calculate_T_total(complete_sol_current)
            if trial_fitness > current_fitness:
                pop[j] = trial
        temp_fits = []
        for ind in pop:
            complete_sol = np.concatenate(context_sols[:i] + [ind] + context_sols[i:])
            fit, _ = calculate_T_total(complete_sol)
            temp_fits.append(fit)
        best_idx_sub = np.argmax(temp_fits)
        bsf_sols[i] = pop[best_idx_sub]
    current_gbest_sol = np.concatenate(bsf_sols)
    current_gbest_fit, _ = calculate_T_total(current_gbest_sol)
    if current_gbest_fit > gbest_fit:
        gbest_fit = current_gbest_fit
        gbest_sol = current_gbest_sol
    print(f'迭代 {gen + 1}/{max_gen}: 最高得分 (时长总和) = {gbest_fit:.4f}')
end_time = time.time()
print('\nCCDE 优化完成！')
final_score, final_missile_times = calculate_T_total(gbest_sol)
print(f'总耗时: {end_time - start_time:.2f} 秒')
print(f'找到的最高得分为 (各导弹遮蔽时长之和): {final_score:.4f}')
print('各导弹被遮蔽总时长(并集):')
for i in range(3):
    print(f'  - {MISSILE_NAMES[i]}: {final_missile_times[i]:.4f} 秒')
print('-' * 50)
all_uav_params = gbest_sol.reshape(5, 8)
results_data = []
active_projectiles = []
for i in range(5):
    v_f, theta, t_d1, dt_d2, dt_d3, dt_det1, dt_det2, dt_det3 = all_uav_params[i]
    if t_d1 >= T_IMPACT_MIN:
        continue
    t_drops = [t_d1]
    if t_d1 + dt_d2 < T_IMPACT_MIN:
        t_drops.append(t_d1 + dt_d2)
    if t_d1 + dt_d2 + dt_d3 < T_IMPACT_MIN:
        t_drops.append(t_d1 + dt_d2 + dt_d3)
    dt_dets, theta_rad = ([dt_det1, dt_det2, dt_det3], np.deg2rad(theta))
    v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    for j in range(len(t_drops)):
        t_det = t_drops[j] + dt_dets[j]
        p_drop = P_Fs_0[i] + v_f_vec * t_drops[j]
        p_det = p_drop + v_f_vec * dt_dets[j] + 0.5 * G * dt_dets[j] ** 2
        active_projectiles.append({'uav_idx': i, 'proj_idx': j, 'p_drop': p_drop, 'p_det': p_det, 't_drop': t_drops[j], 't_det': t_det, 'v_f_vec': v_f_vec, 'v_f': v_f, 'theta': theta})
output_dir = 'Problem5_Analysis_3'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
dt_plot = 0.1
time_axis = np.arange(0, T_IMPACT_MIN, dt_plot)
missile_timelines = [np.full(len(time_axis), False) for _ in range(3)]
uav_contributions = np.zeros(5)
for t_idx, t in enumerate(time_axis):
    for m_idx in range(3):
        p_m = P_Ms_0[m_idx] + V_Ms[m_idx] * t
        for proj in active_projectiles:
            if t >= proj['t_det'] and t < proj['t_det'] + 20:
                p_c = proj['p_det'] + V_C * (t - proj['t_det'])
                vec_mt, vec_mc = (P_T - p_m, p_c - p_m)
                norm_vec_mt = np.linalg.norm(vec_mt)
                if norm_vec_mt < 1e-06:
                    continue
                k = np.dot(vec_mc, vec_mt) / norm_vec_mt ** 2
                if k < 0:
                    d = np.linalg.norm(vec_mc)
                elif k > 1:
                    d = np.linalg.norm(P_T - p_c)
                else:
                    d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
                if d <= R_C:
                    if not missile_timelines[m_idx][t_idx]:
                        missile_timelines[m_idx][t_idx] = True
                        contributors = []
                        for p_inner in active_projectiles:
                            if t >= p_inner['t_det'] and t < p_inner['t_det'] + 20:
                                if p_inner['uav_idx'] not in contributors:
                                    contributors.append(p_inner['uav_idx'])
                        if contributors:
                            for uav_idx in contributors:
                                uav_contributions[uav_idx] += dt_plot / len(contributors)
                    break
colors = plt.cm.jet(np.linspace(0, 1, 5))
fig1, ax1 = plt.subplots(figsize=(8, 6))
bars = ax1.bar(MISSILE_NAMES, final_missile_times, color=['#1f77b4', '#ff7f0e', '#2ca02c'])
ax1.set_ylabel('有效遮蔽时长 (秒)')
ax1.set_title('图1: 各导弹有效遮蔽时间分布')
for bar in bars:
    yval = bar.get_height()
    ax1.text(bar.get_x() + bar.get_width() / 2.0, yval, f'{yval:.2f}', va='bottom', ha='center')
avg_time = np.mean(final_missile_times)
ax1.axhline(avg_time, color='red', linestyle='--', label=f'平均遮蔽时长: {avg_time:.2f}s')
ax1.legend()
plt.savefig(os.path.join(output_dir, 'missile_concealment_distribution.png'))
plt.close(fig1)
print(f'图1已保存至 {output_dir}/missile_concealment_distribution.png')
fig2, ax2 = plt.subplots(figsize=(10, 6))
bars2 = ax2.bar(UAV_NAMES, uav_contributions, color='skyblue')
ax2.set_ylabel('贡献总时长 (秒)')
ax2.set_title('图2: 各无人机对总有效遮蔽时间的贡献')
for bar in bars2:
    yval = bar.get_height()
    ax2.text(bar.get_x() + bar.get_width() / 2.0, yval, f'{yval:.2f}', va='bottom', ha='center')
plt.savefig(os.path.join(output_dir, 'uav_contribution.png'))
plt.close(fig2)
print(f'图2已保存至 {output_dir}/uav_contribution.png')
fig3d = plt.figure(figsize=(14, 10))
ax3d = fig3d.add_subplot(111, projection='3d')
for i in range(3):
    ax3d.plot(P_Ms_0[i][0] + V_Ms[i][0] * time_axis, P_Ms_0[i][1] + V_Ms[i][1] * time_axis, P_Ms_0[i][2] + V_Ms[i][2] * time_axis, color='red', ls='--', label=f'导弹{MISSILE_NAMES[i]}轨迹' if i == 0 else '')
for proj in active_projectiles:
    uav_color = colors[proj['uav_idx']]
    drop_label = f"FY{proj['uav_idx'] + 1} 投放" if proj['proj_idx'] == 0 else None
    det_label = f"FY{proj['uav_idx'] + 1} 起爆" if proj['proj_idx'] == 0 else None
    ax3d.scatter(*proj['p_drop'], color=uav_color, marker='o', s=40, label=drop_label)
    ax3d.scatter(*proj['p_det'], color=uav_color, marker='*', s=60, label=det_label)
ax3d.scatter(*P_T, color='cyan', s=200, marker='s', label='真目标')
ax3d.scatter(*P_FT, color='black', s=200, marker='x', label='假目标')
ax3d.set_xlabel('X (m)')
ax3d.set_ylabel('Y (m)')
ax3d.set_zlabel('Z (m)')
ax3d.set_title('图3: 最优策略三维轨迹可视化')
handles, labels = ax3d.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax3d.legend(by_label.values(), by_label.keys())
plt.savefig(os.path.join(output_dir, '3d_trajectory_visualization.png'))
plt.close(fig3d)
print(f'图3已保存至 {output_dir}/3d_trajectory_visualization.png')
fig4, ax4 = plt.subplots(figsize=(15, 8))
y_labels = MISSILE_NAMES + UAV_NAMES
y_pos = np.arange(len(y_labels))
ax4.set_yticks(y_pos)
ax4.set_yticklabels(y_labels)
ax4.set_xlabel('时间 (秒)')
ax4.set_title('图4: 投放时序、烟幕有效期与导弹遮蔽区间')
for m_idx in range(3):
    intervals = []
    in_conceal = False
    for t_idx, is_c in enumerate(missile_timelines[m_idx]):
        if is_c and (not in_conceal):
            start = time_axis[t_idx]
            in_conceal = True
        elif not is_c and in_conceal:
            end = time_axis[t_idx - 1]
            intervals.append((start, end - start))
            in_conceal = False
    if in_conceal:
        intervals.append((start, time_axis[-1] - start))
    if intervals:
        ax4.broken_barh(intervals, (m_idx - 0.4, 0.8), facecolors=f'C{m_idx + 1}')
smoke_duration_intervals = [[] for _ in range(5)]
for proj in active_projectiles:
    start_time = proj['t_det']
    duration = min(20.0, T_IMPACT_MIN - start_time)
    if duration > 0:
        smoke_duration_intervals[proj['uav_idx']].append((start_time, duration))
for i in range(5):
    if smoke_duration_intervals[i]:
        ax4.broken_barh(smoke_duration_intervals[i], (3 + i - 0.3, 0.6), facecolors=colors[i], alpha=0.3)
for proj in active_projectiles:
    uav_y_pos = 3 + proj['uav_idx']
    drop_label = f"FY{proj['uav_idx'] + 1} 投放" if proj['proj_idx'] == 0 else None
    det_label = f"FY{proj['uav_idx'] + 1} 起爆" if proj['proj_idx'] == 0 else None
    ax4.plot(proj['t_drop'], uav_y_pos, 'o', color=colors[proj['uav_idx']], markersize=8, label=drop_label)
    ax4.plot(proj['t_det'], uav_y_pos, '*', color=colors[proj['uav_idx']], markersize=10, label=det_label)
ax4.grid(True, axis='x')
from matplotlib.patches import Patch
handles, labels = ax4.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
legend_elements = list(by_label.values())
legend_elements.insert(0, Patch(facecolor='gray', alpha=0.3, label='烟幕弹有效期 (20s)'))
for i in range(3):
    legend_elements.insert(0, Patch(facecolor=f'C{i + 1}', label=f'导弹{MISSILE_NAMES[i]}被遮蔽'))
ax4.legend(handles=legend_elements, loc='upper right')
plt.savefig(os.path.join(output_dir, 'gantt_chart_timeline.png'))
plt.close(fig4)
print(f'图4已保存至 {output_dir}/gantt_chart_timeline.png')
try:
    workbook = openpyxl.load_workbook('result3.xlsx')
    sheet = workbook.active
    for row in sheet.iter_rows(min_row=2, max_row=sheet.max_row):
        for cell in row:
            cell.value = None
    for row_idx, data_row in enumerate(results_data):
        row_to_write = row_idx + 2
        sheet.cell(row=row_to_write, column=1, value=data_row['无人机编号'])
        sheet.cell(row=row_to_write, column=2, value=data_row['无人机运动方向'])
        sheet.cell(row=row_to_write, column=3, value=data_row['无人机运动速度 (m/s)'])
        sheet.cell(row=row_to_write, column=4, value=data_row['烟幕干扰弹编号'])
        sheet.cell(row=row_to_write, column=5, value=data_row['烟幕干扰弹投放点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=6, value=data_row['烟幕干扰弹投放点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=7, value=data_row['烟幕干扰弹投放点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=8, value=data_row['烟幕干扰弹起爆点的x坐标 (m)'])
        sheet.cell(row=row_to_write, column=9, value=data_row['烟幕干扰弹起爆点的y坐标 (m)'])
        sheet.cell(row=row_to_write, column=10, value=data_row['烟幕干扰弹起爆点的z坐标 (m)'])
        sheet.cell(row=row_to_write, column=11, value=data_row['有效干扰时长 (s)'])
        sheet.cell(row=row_to_write, column=12, value=data_row['干扰的导弹编号'])
    output_filename = 'result3_3.xlsx'
    workbook.save(output_filename)
    print(f'\n结果已成功写入到 {output_filename} 文件中。')
except FileNotFoundError:
    print('\n错误：未在程序同目录下找到 result3.xlsx 文件。')
except Exception as e:
    print(f'\n写入Excel时发生错误: {e}')

  ```
)
#appendix(
  "误差分析图生成脚本.py",
  ```py
import numpy as np
import matplotlib.pyplot as plt
import os
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
problems = ['问题1', '问题2', '问题3']
point_model_results = [1.43, 4.82, 6.44]
cylinder_model_results = [1.39, 4.58, 6.41]
error_reduction_rate = [(p - c) / c * 100 for p, c in zip(point_model_results, cylinder_model_results)]
x = np.arange(len(problems))
width = 0.35
fig, ax = plt.subplots(figsize=(10, 7))
rects1 = ax.bar(x - width / 2, point_model_results, width, label='视为质点 (简化模型)')
rects2 = ax.bar(x + width / 2, cylinder_model_results, width, label='视为圆柱 (精确模型)')
ax.set_ylabel('最大有效遮蔽时长 (秒)')
ax.set_title('“真目标”几何模型假设的误差分析')
ax.set_xticks(x)
ax.set_xticklabels(problems)
ax.legend()
for i in range(len(problems)):
    y_pos = max(point_model_results[i], cylinder_model_results[i])
    ax.text(x[i], y_pos + 0.2, f'误差变化率: {error_reduction_rate[i]:.2f}%', ha='center', va='bottom', color='green', fontsize=10, fontweight='bold')
ax.bar_label(rects1, padding=3)
ax.bar_label(rects2, padding=3)
fig.tight_layout()
output_dir = 'Sensitivity_Analysis'
if not os.path.exists(output_dir):
    os.makedirs(output_dir)
output_path = os.path.join(output_dir, 'point_vs_cylinder_comparison.png')
plt.savefig(output_path)
print(f'误差分析图已成功保存至: {output_path}')

  ```
)
