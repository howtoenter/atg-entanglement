# 从算术张量几何到量子纠缠提取

[English](README.md) · [论文与排版源文件](paper/README.md) · [Lean 证明](formal/README.md) · [测试报告](verification/report.json)

[研究价值和边界](paper/impact.zh-CN.md) · [逐项文献对照](paper/priority.md) · [实验操作说明](circuits/README.md)

本仓库包含十四篇由 AI 生成的研究稿，更新于 2026 年 12 月 22 日。尚未经过独立同行评审，未确认首创性。实验部分提供精确计算、理想模拟和指定误差模型下的预测，部分方案还对照了历史校准数据，没有运行真实量子硬件。

## 限定广播次数，误差能做到多小？

[有截止期限的纯态转换](paper/accuracy.pdf)研究固定的三方纯态，每方维数为 12。每次运行都要在第 $r$ 次广播前或当次交付，最小平方保真度损失为 $\Theta(2^{-r}/(r+1))$。设 $b=\log_2(1/\epsilon)$，要把损失控制在 $\epsilon$ 以内，最少广播次数为 $b-\log_2 b+O(1)$。

新协议把小误差分摊到多次提前退出的分支，留到最后的分支可以精确完成。17 次广播时，模拟损失为 $2.293\times10^{-8}$，比[原协议](paper/infinite.pdf)在连续 16 次未退出时直接交付当前状态的小约 **49 倍**。这个倍数只比较两种具体做法，最优常数仍然未知。

![四个出口的误差上界贡献相等，两种方案在不同期限下的误差比值](paper/figures/accuracy.svg)

[精确检查](verification/deadline_exact.py)只用 Python 标准库。[回放与导出](deadline.py)需要 NumPy。文件格式见论文 S10。

```sh
python verification/deadline_exact.py --full
python deadline.py --pairs 8 --verify
python deadline.py --pairs 8 --export deadline-17.npz
```

## 能任意逼近，是否总能找到一个不断延续的协议？

[纯态转换与 LOCC 的边界](paper/limits.pdf)给出一个三方反例的证明。输入和目标是两个固定的纯态，各方都满秩。给定任何正误差，都能设计一个有限协议达到要求。但如果必须沿着同一棵协议树继续操作，哪怕允许无限轮，输出也无法收敛到目标。这里采用 [Chitambar 等人对可逐轮衔接的量子操作的定义](https://arxiv.org/abs/1210.4583)。

要求每次都交付，允许平方保真度损失 $\epsilon$，最少的平均广播次数和最坏广播次数都按 $\log(1/\epsilon)$ 增长。如果给定的期限随精度提高趋向无穷，但比这个对数增长得慢，最优的未完成比例趋于 **9/16，也就是 56.25%**。这个结论描述误差趋于零的极限，没有给出具体实验精度下的超时比例。

![每两步参数减半，仍在主路径上的概率趋于 9/16](paper/figures/limits-mass.svg)

[生成器](limits.py)用稀疏数据给出两种态，每方维数为 363,588。文件格式见附录 S4 和 S10。最后一个命令需要 NumPy，只回放相同编码方法的两个小例子。

```sh
python limits.py --export limits.json.gz
python verification/limit_game.py --full
python verification/limit_net.py --full
python verification/limit_physical.py
```

## 固定两个纯态做转换，为什么可能无法规定最后一轮？

[十二维 GHZ 转换](paper/infinite.pdf)给出一个三方例子。每方的输入和输出都满局部秩。协议以概率一结束，**最少平均广播 3 次，但没有任何固定轮数能保证精确完成**。若 $R$ 为广播次数，任意保证最终精确完成的协议都满足 $\Pr(R>r)\ge 2^{1-r}$，其中 $r$ 是正整数。同一方案在所有期限上同时取等。举例说，发完第八条消息时，至少还有 1/128 的运行需要继续。

![六个三维块、四个出口的循环和逐轮最优概率](paper/figures/infinite-cycle.svg)

两方交替广播公平二值结果，到达出口后再发一个三进制数。连续四次未退出就精确回到输入。能够精确完成转换的可分离通道唯一，Kraus 秩为 12。若允许平均平方保真度损失 $\epsilon$，最少的最坏广播次数按 $\log(1/\epsilon)$ 增长。文中的概率下界针对必须最终完成的协议，允许每个消息使用任意有限字母表。

```sh
python infinite.py --rounds 8
python verification/cycle_exact.py
python infinite.py --verify
python infinite.py --export cycle.npz
```

最后两行需要 NumPy。程序逐条回放所有测量结果，并可导出一轮循环的全部测量矩阵和两个态矢量。文件布局见[附录 S4](paper/infinite.pdf)。

这篇稿件和下面的极限通道稿分别针对 [Hebenstreit 等人论文图 1 和第 V 节](https://arxiv.org/abs/1911.00004)的两个问题。一篇解释无限轮能比有限轮多做什么，另一篇约束它仍然做不到什么。上面的[边界稿](paper/limits.pdf)进一步讨论了任意逼近和沿同一棵协议树收敛之间的区别。

## 局部操作和经典通信究竟能做到什么？

**有没有必须保留的零概率结果？** [极限通道论文](paper/closure.pdf)针对 [Hebenstreit 等人第 V 节的公开问题](https://arxiv.org/abs/1911.00004)给出一个证明。各方输入和输出维数分别相同，输入是纯态，目标纯态在每一方的局部密度矩阵都满秩。如果局部操作和经典通信（LOCC）的极限通道能精确完成转换，那么整个通道都能用有限多个局部可逆算子的张量积表示。关键是让同一协议分别处理给定输入和最大混合态，比较两边观察到各种记录的概率。一般可分离操作并不满足这个结论。

**精确转换要广播几轮？** [通信轮数论文](paper/rounds.pdf)构造了三方纯态到固定纯态的例子。每方持有 $m$ 个三能级粒子。少于 $m$ 轮时，即使每次可发任意长的有限消息，也不能把平方保真度任意逼近一。最优协议由 A、B 交替各发一个三进制数，总共正好 $m$ 轮。它也达到通信记录的最小熵。

![相邻三进制标签及其和如何迫使 A 和 B 交替广播](paper/figures/alternating-trits.svg)

```sh
python rounds.py --chain 4
python rounds.py --input examples/ternary-rounds.json
python rounds.py --qutrit
```

前两个例子分别返回 A、B、A、B 和 A、B、A。最后一个例子判定一种三方三能级转换无法任意逼近。[程序](rounds.py)也接受其他有限阿贝尔作用的特征标数据。使用前要按正文核对完整对称群、目标滤波器和归一化条件。程序不从任意态矢量自动求出这些信息。

**通信轮数没有上限时，能达到可分离操作的最优值吗？** [八比特分离论文](paper/separation.pdf)给出了一个不能达到的例子。在下文的三对贝尔态交付任务中，完整可分离通道最优平方保真度为 $(1+3\sqrt{(7\sqrt{105}-69)/384})/2$，约 **0.626444514**。局部协议至少达到 0.598076，即使取极限也严格低于前者。两者的实际差值还未算出。这里 D 方要减少局部维数，需要另一套证明。

## 输入和目标都是稳定子态，用几个 T 门才会有帮助？

[五个 T 门的临界值](paper/gap.pdf)研究如下问题。四个实验室拿到一份四比特簇态和两对贝尔对，共八个输入比特。希望 A、B 之间交付两对，C、D 之间交付一对。双方都只需要稳定子态，但允许少量非稳定子资源就能提升交付质量。

![八个输入比特、三对目标及五个 T 门带来的增益与成功概率的关系](paper/figures/five-gain.svg)

| 这个实例的处理方案 | 交付结果的平方保真度 | 交付概率 |
| --- | ---: | ---: |
| 稳定子操作 | 0.500000 | 1 |
| 五个 T 门，按记录选择 | 0.660189 | 此时至多 0.323223，电路恰好达到 |
| 五个 T 门，[多保留四分之一的尝试](circuits/five_reuse.qasm) | 0.590326 | 0.573223 |
| 五个 T 门，[再测一次奇偶性](circuits/five_split.qasm) | 0.537469 | 0.893306 |
| 五个 T 门，[每轮交付](circuits/five_all.qasm) | 0.506797 | 1 |
| 可连续旋转，三阶段处理 | 0.598076 | 1 |
| 任意局部滤波 | 上确界 0.750000 | 给出的逼近方案交付概率趋于零 |

**这个八比特任务已经得到五个 T 门下的完整最优曲线。** 以交付概率 $p$ 为横轴，以 $pF$ 为纵轴，把原点与表中五个 T 门的四个点依次连接。给定 $p>0$，将纵轴数值除以 $p$ 就得到最优条件平方保真度。每次都交付时恰好达到 $19(2+\sqrt{2})/128$。[计算器](five_frontier.py)可以反向求解。例如要求 $F\ge 0.60$，最大交付概率是 $5(\sqrt{2}-1)/4\approx 51.78\%$，它也会给出尝试开始前各选哪种电路的概率。

**前两行之间的门槛适用于任意规模的纯量子比特稳定子态转换。** 基准操作允许局部 Clifford 门、稳定子辅助态、泡利测量和自适应经典通信。额外提供至多四个任意状态的局部资源比特，即使保留最有利的记录也不能改善最优值。资源在同一实验室内部可以纠缠，不允许额外的跨实验室量子资源。用五份标准 T 态时，条件平方保真度相对基准的倍数至多为 $(5+3\sqrt{2})/7$，达到该倍数时成功概率至多为 $(4-\sqrt{2})/8$。上例同时达到两者。

另外，在任意素数维的纯稳定子态转换中，即使两个实验室都能做任意局部操作，其余仍用稳定子操作，最优值也不会改善。上例要超过 1/2，必须在同一条细分记录中让 A、B、D 三处都使用非稳定子映射。

```sh
python stabilizer_gap.py 1 1 1 2 1
python five_frontier.py --acceptance 3/4
python five_frontier.py --fidelity 0.60
python eight.py --design --grid --trials 1800 --attempts 6000 --margin .01
python eight_noise.py --grid --model .0002 .003 .005 --trials 1800 --attempts 6000 --margin .01
```

[十比特方格电路](circuits/five_grid.qasm)使用八个输入比特、两个辅助比特和 14 个最近邻双比特门，已计入制备。后两条命令用五个 T 门的电路检验**四个额外资源比特的上界**。最多尝试 6,000 次，前 1,800 次就绪结果中至少 1,265 次通过才拒绝原假设。就绪数不足则不能拒绝。按给定独立误差模型估计检出率约为 91.5%。额外预留的一个百分点需要单独校准，具体见[实验要求](circuits/README.md)。

## 同时处理几份纠缠资源才够？

[《四方贝尔路由中五个源就够了》](paper/blocks.pdf)的正文为四页，后附证明和实验设计。这里每个源是一份独立的傅里叶簇态、贝尔对或共享 GHZ 态。分组大小统计联合处理时涉及的源数。即使每次只用两个比特的门，通过量子存储先后连接起来的多个源仍可能属于同一组。

![两份簇态与三条既有链路供应五对贝尔对](paper/figures/bridge-order.svg)

上图要求 AB 和 CD 各两对，AC 一对。[14 比特电路](circuits/bridge.qasm)在理想条件下可以确定性交付。若每组至多四个源，即使允许根据中间测量记录改分组，长期可靠吞吐量也恰好是十批九单。所有库存与订单中，每组五个源总能达到不限制分组的最优速率。只用簇态时，每组四个源的最坏吞吐量是不限分组时的 15/16。

```sh
python processing.py 2 0 0 --stock BD=1 AD=1 BC=1 --target AB=2 CD=2 AC=1 --limit 4
python processing.py 2 0 0 --stock BD=1 AD=1 BC=1 --target AB=2 CD=2 AC=1 --limit 5
python audit.py 14 --adaptive --private --model .0002 .003 .005 --margin .01
python pair_test.py 14 --model .0002 .003 .005 --margin .01
```

前两条命令分别复算 9/10 与 1。[计算器](processing.py)能求出所有允许库存的精确可靠速率，包括含相干 GHZ 态的库存。每组三个源与四个源的最优速率总是相同。后两条比较统一测量基与各对独立测量基。按给出的逻辑误差参数，在有保密控制、允许改分组和预留一个百分点额外误差的条件下，达到 90% 预测检出率的首个固定轮数从 276 减到 186。详见[实验条件](circuits/README.md)与[历史布局数据](verification/bridge_layouts.json)。

下面两个例子分别复现含四方 GHZ 态的三维订单速率 17/18，以及 28 比特联合检验。两批输入中，受限协议能精确交付十对中的九对，最后一对用乘积态补齐。由此得到的平方保真度 1/2 已是最优，即使允许跨批混合和按记录改分组。

```sh
python processing.py 2 2 1 --limit 3 --dimension 3 --ghz ABCD=1 --target AB=3 CD=2 AC=2 BD=2
python bridge_blocks.py 2 --model .0002 .003 .005 --margin .01 --trials 250
```

## 能否把纠缠送到指定客户手里？

假设 A、B、C、D 四个实验室共享三种不同配对的簇态，各一份。它们可以确定地生成五条不同链路。若把其中一对改送给已经拿到一对的 AB，让 AB 要两对，CD、AC、BD 各要一对，这个新订单仍然通过全部七个二分割检查，总数也没超限，但已经无法完全交付。对量子比特，重复 $N$ 批的最优平方保真度至多为 $2^{-N/2}$，每个偶数批次都能达到这个上限。

[四方网络的精确路由](paper/routing.pdf)给出一般判据。输入可以是同一维数的傅里叶簇态、已有贝尔对，以及任意三方或四方的 GHZ 态。只要至少有一份簇态，96 条线性不等式就能判定单批能否完全交付。没有簇态时，同一判据仍给出完整速率区域，零损失订单做两批一定足够。对量子比特，这覆盖任意多个相互独立、每个至多含四个量子比特的纯稳定子源。

![五份簇态确定地产生八对贝尔对，每条指定链路两对](paper/figures/eight.svg)

```sh
python routing.py 2 2 1 --target AB=2 CD=2 AC=2 BD=2 --qasm my_eight.qasm
python routing_rates.py 1 1 1 --target AB=2 CD=1 AC=1 BD=1
python routing_rates.py 1 1 1 --target AB=2 CD=1 AC=1 BD=1 --catalytic
python routing_rates.py 0 0 0 --stock AC=1 BC=1 --ghz ABD=1 --target AB=1 CD=1 --qasm my_period.qasm
```

三个数字依次表示 AB|CD、AC|BD、AD|BC 三种配对的份数。第一行生成图中的八对方案。第二行返回上例的损失指数 1/2 和两批的实现方案。第三行允许辅助资源的边缘态原样归还，并让它与输出的相关性渐近趋于零，极限平方保真度变成 6/7。如果要求每次归还时严格与输出独立，原来的指数上界仍成立。

最后一行演示已有贝尔对和 GHZ 态的情形，损失指数为 1/3。程序把三批输入编译成一个 23 比特电路，五个目标位置装入完美的贝尔对，余下一个用两个局部零态补位，联合平方保真度为 1/2。导出电路只适用于量子比特，文件名须为新路径。

## 输入态不可信时怎样检验联合处理？

[六比特检验论文](paper/audit.pdf)要排除的解释是 B、C 两个实验室中至多一个把自己的两个端口联合处理。允许任意经典通信，要求端口之外没有额外量子信息。第一种方法用三个保密随机比特控制一层单比特门。论文证明，在分端口可分离、原样保留理想态并保证相同检验上界的条件下，任何保护通道的归一化 Choi 矩阵都至少有八个非零特征值。

第二种方法在交付输入后才随机决定抽查还是处理，不需要保密的量子门。固定输出测量方式时，论文第 6 节给出可分离输入抽查的最优上界。在可复现的整数抽签方案中，500 轮通过 462 轮可把误判概率控制在 1% 以内。时序、测量和读出模型必须满足[实验说明](circuits/README.md)中的条件。

```sh
python audit.py 6 --optimized --line --circuits line_checks
python audit.py 6 --optimized --model .0002 .003 .005
python audit.py 6 --private --circuits private_variants
```

对八份历史设备快照的[离线建模](verification/snapshots.json)中，两种输入抽查方案使用相同的 10,740 个有效布局和相同的 500 轮预算。达到 90% 预计检出率的布局由 1,359 个增加到 3,595 个。多个布局共用物理比特，不能把这些比例解释为现场成功概率。

![八份历史校准快照中，旧方案和新方案分别有多少布局达到模型要求](paper/figures/input-power.svg)

## 三份簇态的原始例子

**三份四比特簇态，可以确定地得到五对完美的贝尔对。** 关键是每份簇态的四个位置如何分给四个实验室。下图中每个输入由两条链路通过受控相位耦合而成，三份输入的配对分别是 AB 与 CD、AC 与 BD、AD 与 BC。联合处理后，除 AD 之外的五条链路各得到一对贝尔对。

![三种配对方式各有一份时，四个实验室确定地得到五对贝尔对](paper/figures/packing.svg)

**如果三份的配对方式完全相同，最多只能保证得到三对。** 这时若在指定的两条链路上各要两对，下面的另一套方案可以在 1/4 的运行中成功。 [12 比特电路](circuits/cluster.qasm)在制备之后只用各实验室内部的门。最后各测一个标志位，四位相加为偶数就保留输出。任意一次运行都无需根据其他实验室的测量结果调整量子门。如果两条链路之间的经典消息只能沿事先指定的单一方向传递，1/4 已经最优。这里允许量子输出固定后再汇总标志位判定成败。

## 先看确定性提取的总数

[联合提取论文](paper/activation.pdf)给出任意份数的精确公式。三种配对方式一共有 $m$ 份，出现次数最多的有 $M$ 份。允许自由选择输出链路时，可保证得到的贝尔对最多为 $2m-M$ 对。即便允许根据测量结果选择接收者，上限仍成立。把三种配对分开处理，最多只能保证 $m$ 对。

[五对贝尔对的电路](circuits/five_pairs.qasm)在制备完成后只需实验室内的量子门、两次测量和经典消息控制的相位校正。全部四种测量结果都成功。以下命令可生成自己的电路或直接计算最优总数，输入为三种配对各自的份数。

```sh
python packing.py 1 1 1 --qasm my_five_pairs.qasm
python packing.py 5 3 2 --summary
```

第二个例子用十份输入得到十五对。下图每列代表一个共同处理的小组。

![五组分别得到五、五、三、一、一对贝尔对](paper/figures/schedule.svg)

论文还证明了一个独立的谱结论。对 $1/2\le\alpha<1$，固定标量指数和文中指定的全部加权共享标签取值后，三种簇态的谱值经过对数坐标变换，所有可能值恰好组成一个实心四面体。总数上限的证明只需要有限维线性代数，谱结论另外用到复插值和谱延拓。

## 用三种测量设置检验联合处理

[实验设计与计分方法](circuits/README.md)对应联合提取论文的第 7 节。假设输入和测量符合文中的要求，实验室可以任意交换经典消息。每轮在量子输出固定后，等概率选择一种测量设置。五条链路都符合相应的奇偶关系才算通过，所有轮次都要计入。

假如每轮至多两个实验室能把不同来源的寄存器放在一起做量子操作，通过率上限为 2/3。一个预先设定的检验方案是做 400 轮，至少通过 289 轮时拒绝这个假设。误判率上界为 0.952%。在每个指定位置独立发生 1% 错误的示例模型下，预计通过率为 76.40%，上述检验的检出率超过 97.6%。这些数字来自计算，没有实际运行量子硬件。

![三种设置下的预计通过率随误差率变化](paper/figures/test.svg)

```sh
python witness.py --noise 1/100
python witness.py --thresholds
python experiment.py --settings three --circuits measurement_files
```

若保留另一批未经测量的量子输出，假设各轮相互独立，后续纠缠纯化操作理想，则在同一个 1% 误差模型中，每三份输入的渐近产量可超过 3.074 对贝尔对。即便输入无噪声，始终把三种配对分开处理的上限也是三对。验证代码另行检查了 625 种本地分组、278 种单处错误和 486 个多项式不等式。

## 另外三个问题

### 1. 成功率、保真度和经典通信如何相互制约？

[论文一](paper/locc.pdf)研究四方态 $\sum_{x,y} C_{xy}|x,x,y,y\rangle$。若 $C=W/d$，其中 $W$ 为 $d$ 阶复哈达玛矩阵，则从 $n$ 份输入同时提取维数为 $p,r$ 的两对最大纠缠态时，成功概率 $P$ 与成功条件下的平方保真度 $F$ 满足

$$
PF\le \frac{d^n}{pr}.
$$

取 $d$ 为对数底数，两条链路的输出速率记为 $a,b$。若容许成功概率按 $d^{-n\gamma+o(n)}$ 衰减，每份输入允许两条链路分别从对面接收 $c_A,c_B$ 个 $d$ 进制符号，则精确输出的非负速率区域为

$$
a,b\le 1,\qquad a+b\le 1+\gamma,\qquad a\le c_A+\gamma,\qquad b\le c_B+\gamma.
$$

![成功指数为 0.4 时，双向、单向及无跨链路通信三种情形下的可行区域](paper/figures/communication.svg)

红点代表两条链路的速率为 0.8 和 0.6。当成功指数为 0.4 时，双向通信能达到这个点。若第一条链路收不到对面的消息，它的速率至多为 0.4。渐近速率允许输出维数的对数损失次线性项。有限份输入时，两边都保留完整维数是另一个问题。

一般矩阵的完整维数保真度衰减率可以通过半正定优化求出。论文给出两个四方态，全部七种二分割的施密特谱相同，但从 $n$ 份输入确定性提取同一目标的最优平方保真度分别为 $(5/9)^n$ 和 $((3+2\sqrt 2)/9)^n$。

### 2. 任意局部线性映射能精确提取多少？

[论文二](paper/extraction.pdf)讨论 [Eto 第 7.6 节](https://hexagonmath.org/pdf/2612.04265v2#page=36)提出的提取率。对每个非零有理参数，答案是 2。允许次指数个直和副本时，速率结论可从[算术张量几何的推论 4.1](https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026)较快推出。

这里进一步给出不依赖额外共享输入的有限构造。对于整数 $s\ge 2$，使用至多 $s^3+7s^2+8s$ 份二元输入即可在两条链路上各得到 $s^3$ 份二元纠缠对。对于任意域上固定的一组共享指标，其非零联合权重也可以用损失 $O(n^{2/3})$ 份输入的代价消去。

仅给三份簇态时，输出维数乘积最大为 **16**。可以实现 $4\times4$，即使允许任意复数局部矩阵也无法实现 $4\times5$ 或 $3\times6$。代数映射本身不控制物理成功概率。

### 3. 若干个张量网络的相干叠加能多接近稳定子态？

[论文三](paper/main.pdf)将算术张量几何中的谱估计扩展到平方保真度，给出双重误差版本和两条候选路由的阈值。对于 [Diao 附录 F.5](https://hexagonmath.org/pdf/2612.01744v1) 的五边形匹配问题，大字母表极限下的可达速率下界从 0.4 提高到约 0.47023，上界趋于 0.49443。精确值仍未知。这部分结论依赖文中注明的近期预印本定理。

## 如何复核

在仓库根目录执行以下命令。主测试只需 Python 3.10 或更高版本的标准库，完整模式会将结果与仓库保存的报告逐项比较。

```sh
python verification/run.py --full --reference
python verification/activation.py
python verification/circuit.py
python verification/cluster.py
```

五对贝尔对的电路用整数模拟器枚举了全部 4,096 个基态坐标和四种测量结果。还可用 `python verification/qiskit_five.py` 独立验证生成器用到的七种非空分组。

四对贝尔对的概率性电路检查使用八次单位根的精确算术，检查 4,096 个基态坐标及 16 种测量记录。八个被接受的记录各有 1/32 的概率。安装 `qiskit[qasm3-import]==2.6.3` 后，可另行运行 `python verification/qiskit_check.py` 对比态矢量。另用 `python verification/qiskit_routing.py` 和 `python verification/qiskit_audit.py` 检查路由与实验电路。安装 SciPy 1.18.1 后，`python verification/scipy_routing.py` 可用 4,400 个线性规划交叉核验精确有理数计算。

[分组验证](verification/processing_check.py)检查了 323 种基本操作及有限反例清单。另有 [Normaliz 独立重建](verification/normaliz_check.py)、[两类权重的穷举](verification/price_tests.py)、[多批估计检查](verification/bridge_moment.py)、[单分支检查](verification/adaptive_bridge.py)和[计分器验证](verification/pair_measurements.py)。可用 `python verification/qiskit_grid.py` 和 `python verification/qiskit_blocks.py` 分别检查两套最近邻网格和联合检验电路。

五个 T 门的定理有两套精确枚举。[泡利算法](verification/magic.py)已纳入主测试。安装 NumPy 后，可用 `python verification/five_basis.py` 从图态本征基复算 31,990,464 种情况。`python verification/gap.py` 检查 32,768 组库存和订单等有限实例。`python verification/eight_density.py` 和 `python verification/qiskit_eight.py` 分别用于检查完整密度矩阵和电路分支。两套算法都来自本项目。

完整曲线的[上界复算](verification/five_optimum.py)分为物理约束枚举、恢复策略递推和第一次测量的另一结果比较。主测试重算枚举、用[已存结果](verification/five_bounds.json)复核各段上界，并以[精确算术](verification/five_exact.py)检验 368 条电路记录。**要重算两项较大的整数计算，需安装 NumPy 并另行运行 `python verification/five_optimum.py`**。另用 `python verification/qiskit_all.py` 独立模拟三份新电路。

另有[数值复核](verification/five_audit.py)，只需 NumPy。运行 `python verification/five_audit.py` 从仿射支撑和二次相位生成 36,720 个四比特稳定子态，复算表中的 150 项恢复上界，并在全部 1,080 个方向上核对比较矩阵，不使用对称性缩减。它有助于发现程序错误，证明仍以整数判定和文中论证为准。

[有限分拆核算](verification/limit_game.py)用有理数检查 32 个尺度的 13,824 次递推。[编码核算](verification/limit_net.py)检查 210 个有效样本、210 个无效样本和三次相位校正的 695,124 个矩阵元素。[数值回放](verification/limit_physical.py)在 106 维小例子中传播完整态矢量，在 319 维例子中比较内积。

[十二维循环检查](verification/cycle_exact.py)用五次单位根的精确算术穷举 64 种标签，核对联合测量矩阵的 20,736 项、证明线性独立的非零子式和最优分布的前 256 项。

[概率检查](verification/likelihood.py)用有理数复算了 48 次滤波的情形以及带零概率记录的变体。[轮数检查](verification/rounds_exact.py)独立枚举子群，对比 20,544 个支撑组合，并在四组三方态上检查 81 个完整测量记录。

**验证不对易情形的可分离上界需要单独运行** `python verification/sep_bound.py --cc clang`。使用 NumPy 和支持有符号 128 位整数的 C11 编译器。[完整检查](verification/sep_bound.py)从两种行列式展开出发，验证 36 组谱排序和 45 个非角点的角度项。标准库测试覆盖[行列式输入](verification/sep_polynomial.py)、[子式和三能级例子](verification/sep_split.py)。

用 NumPy 运行 `python verification/sep_audit.py` 可直接收缩八比特输入态，与小矩阵公式对照。它检查 1,152 个乘积操作，包含两组取等例子在复数基底下的 128 个变体。符号验证程序还用 Python 整数独立复算了 C 内核的测试样例。

46 份 Lean 文件证明了[清单](formal/README.md)中的具体命题，包括有限多项式插值。它们只覆盖部分证明，量子操作的建模、部分矩阵估计、催化极限和实验假设仍需独立复核。

| 命令 | 用途 |
| --- | --- |
| `python tradeoff.py --deterministic 2 3 2 2 --incoming 0 0` | 三份输入、每条链路要求两对贝尔对、没有跨链路消息。确定性最优平方保真度为 1/4。 |
| `python tradeoff.py --rates 4/5 3/5 --success-exponent 2/5 --incoming 1/10 1/5` | 给定通信预算后，最优保真度指数为 3/10。要精确输出，成功指数至少要允许 7/10。 |
| `python locc_bound.py --check examples/phase.cert.json` | 以有理数算术复核保真度衰减底数的上下界。生成新证书需 NumPy。 |
| `python extraction.py --demo` | 逐项验证局部映射的一个小例子。 |
| `python extraction.py --budget 10000 100` | 估算多轮构造所需的输入份数。 |
| `python atg_bound.py --graph examples/pentagon.json` | 五个分支各自重复同一匹配十二次。对十二份五边形图态的平方保真度上界约为 0.00554545。该工具使用双精度浮点数。 |

双向交互的局部操作与经典通信能否超过 1/4，仍是开放问题。若放宽为包含失败分支的完整可分操作，论文把最优概率限制在 $168/361$ 和 $7/15$ 之间。现有可分构造尚无已知的局部通信实现。
