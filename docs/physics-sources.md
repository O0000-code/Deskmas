# 真实雪｜模型与事实核对

核对日期 2026-12-24。下文的「见原文」限于实际读到的正文、图表或摘要，注明载体。公式用统一的数学排版转录，换算、推导和读图近似值另标。未见原文的转引不能当作已复核的原式。

**直径决定系数能否使用。** 融水等效直径 $D_w$、未融粒子外形的等体积直径 $D_e$、最大跨度 $D_{\max}$、投影包围圆直径是不同的测量量。同一粒子可有不同的这几个值。下文的经验式都按所列单位代入数值。

## 1. 雪花粒径谱

### 1.1 两条融水直径谱

两文均用 $N_D=N_0\exp(-\Lambda D)$。$N_D\,\mathrm dD$ 是单位空气体积内该直径区间的粒子数，$N_D$ 的单位为 m⁻³ mm⁻¹。$R$ 是液态水当量降水率（mm h⁻¹），$D$ 是**融化后水滴直径**。原表的斜率按 cm⁻¹ 给出，指数中的直径必须与之匹配。

| 来源与亲见位置 | $N_0$（m⁻³ mm⁻¹） | $\Lambda$（cm⁻¹） | 适用范围 |
|---|---|---|---|
| Gunn & Marshall (1958)，见[原文摘要、表 1–2](https://www.atmos.albany.edu/facstaff/rfovell/ATM562/gunn-marshall-1958.pdf)，[原刊 DOI](https://doi.org/10.1175/1520-0469%281958%29015%3C0452%3ATDWSOA%3E2.0.CO%3B2) | $3.8\times10^3 R^{-0.87}$ | $25.5R^{-0.48}$ | 聚合雪花的平均谱，摘要限 $D_w>1$ mm。表 1 纸面采样的 $R$ 为 0.14–2.8 mm h⁻¹，含湿雪等情况，这是样本范围。 |
| Sekhon & Srivastava (1970)，见[原刊摘要原式](https://journals.ametsoc.org/view/journals/atsc/27/2/1520-0469_1970_027_0299_sssarr_2_0_co_2.xml)，[DOI](https://doi.org/10.1175/1520-0469%281970%29027%3C0299%3ASSSARR%3E2.0.CO%3B2) | $2.50\times10^3 R^{-0.94}$ | $22.9R^{-0.45}$ | 对已有雪谱资料的再分析，讨论有限最大直径截断。摘要未给统一的 $R$ 有效区间，不能沿用上一行的样本范围。 |

**实际参与拟合的降雪率。** Gunn & Marshall §3 从 20 组中取 15 组汇成 4 条平均谱，[p.455 图 5](https://www.atmos.albany.edu/facstaff/rfovell/ATM562/gunn-marshall-1958.pdf#page=4) 标出的 $R$ 为 0.31、0.70、1.1、2.5 mm h⁻¹。表 1 的全距与拟合分组须分开。

**单位换算**　若 $D_w$ 用 mm，以上两条 $\Lambda$ 依次为 $2.55R^{-0.48}$、$2.29R^{-0.45}$ mm⁻¹。$N_0$ 已按每毫米给出，无须再换。

### 1.2 直接对未融粒子最大尺寸拟合的例子

**有。** [Woods, Stoelinga & Locatelli (2008)](https://doi.org/10.1175/2007JAS2243.1)，见[论文 §2、p.195 图 5 两幅图例及表 3](https://journals.ametsoc.org/downloadpdf/view/journals/atsc/65/1/2007jas2243.1.pdf)。作者用机载 2D-C 影像中的最大尺寸 $D$，拟合 $N_s(D)=N_{0s}\exp(-\lambda_s D)$。这里 $D$ 取 m，$N_{0s}$ 为 m⁻⁴，$\lambda_s$ 为 m⁻¹，$T$ 取 °C。图例给的是以 10 为底的对数，预测量为温度和晶型。

| 图 5 线性回归 | $\log_{10}N_{0s}$ | $\log_{10}\lambda_s$ |
|---|---|---|
| 全样本 | $-0.0207T+7.53$ | $-0.0135T+3.36$ |
| 不含柱、针 | $-0.0475T+7.02$ | $-0.0210T+3.22$ |
| 含柱或针 | $-0.0083T+7.75$ | $-0.0010T+3.45$ |

美国太平洋西北部冬季锋面及地形降水，检验谱的粒径区间约 50–5000 μm，图 5 和表 3 选用 61 个航段，限冰水含量 0.03–0.30 g m⁻³，图上气温约 −30 至 −1 °C，各晶型覆盖不同。全样本线性回归的 $r^2$ 分别只有 0.25、0.48。它给出空中粒径谱，不能称为地面 $R$ 的回归。

[Brandes et al. (2007)](https://doi.org/10.1175/JAM2489.1) 的[正文式 (1)–(3)](https://journals.ametsoc.org/downloadpdf/view/journals/apme/46/5/jam2489.1.pdf) 也已见。科罗拉多地面二维视频雨滴谱仪测的是未融粒子外形的**等体积直径** $D$（mm）。指数谱如上，另有 $N(D)=N_0D^\mu\exp(-\Lambda D)$，$\mu$ 无量纲，$\Lambda$ 为 mm⁻¹，伽马谱 $N_0$ 为 $\mathrm{m}^{-3}\mathrm{mm}^{-\mu-1}$。文中以观测矩估计参数。积分上限 $D_{\max}$ 是样本的上限，不能据此把横轴当成单片雪花的最大跨度。

## 2. 下落速度

### 2.1 Locatelli & Hobbs (1974)

见[原文扫描页 p.2188，表 1、表注及下方两栏](https://www.atmos.albany.edu/facstaff/rfovell/ATM562/locatelli-hobbs-1974.pdf#page=4)，[DOI 10.1029/JC079i015p02185](https://doi.org/10.1029/JC079i015p02185)。以下逐行抄录速度列，$D$ 用 mm，$V$ 用 m s⁻¹，$a$ 对应 m s⁻¹ mm⁻ᵇ，$b$ 无量纲。测站海拔 750–1500 m，原样报告实测速度。聚合体的 $D$ 为照片上能包住整团的最小圆直径，锥形霰用钝端直径，六角霰等分枝粒子按文中平均枝长定义。

| 表 1 粒子类别 | $V=aD^b$ | $D$ 范围（mm） | 速度回归样本数，$r$ |
|---|---|---|---|
| 未凇附的放射状枝晶集合体或枝晶的聚合体 | $0.8D^{0.16}$ | 2.0–10.0 | 28，0.20 |
| 同类聚合体，强凇附 | $0.79D^{0.27}$ | 2.0–12.0 | 27，0.55 |
| 未凇附的放射状板晶组合、侧面晶、子弹晶和柱晶的聚合体 | $0.69D^{0.41}$ | 0.2–3.0（速度列） | 31，0.91 |
| 未凇附侧面晶的聚合体 | $0.82D^{0.12}$ | 0.5–4.0 | 23，0.29 |
| 强凇附放射状枝晶集合体，非上述聚合体 | $1.1D^{0.12}$ | 0.8–2.8 | 14，0.23 |
| 团块霰，密度 0.05–0.1 Mg m⁻³ | $1.16D^{0.46}$ | 0.5–2.0 | 35，0.55 |
| 团块霰，密度 >0.1 至 0.20 Mg m⁻³ | $1.3D^{0.66}$ | 0.5–3.0 | 58，0.77 |
| 团块霰，密度 >0.2 至 0.45 Mg m⁻³ | $1.5D^{0.37}$ | 0.5–1.0 | 17，0.58 |
| 锥形霰 | $1.2D^{0.65}$ | 0.8–3.0 | 30，0.70 |
| 六角霰 | $1.1D^{0.57}$ | 0.8–3.2 | 33，0.77 |

表中未凇附枝晶与放射状枝晶聚合体**共用第一行回归**，作者脚注标明这一行速度与尺寸相关的偶然概率大于 0.1。不能拆成两条独立定律，也不能把 $0.69D^{0.41}$ 移给枝晶。霰密度单位 1 Mg m⁻³ = 1000 kg m⁻³，指单颗粒。

### 2.2 Brandes 等的两篇实测

以下 $D$ 都是 $D_e$（mm），$v_t$ 为 m s⁻¹。

- **2007**　已见[原文 p.643 图 8 图例、§4c、式 (9)](https://doi.org/10.1175/JAM2489.1)。2004-03-05 的实线 $v_t=0.784D^{0.141}$ 对应 01:45–02:00 UTC 的枝晶、板晶、星晶及聚合体，文中举例 1–11 mm 约 0.8–1.1 m s⁻¹。虚线 $v_t=0.998D^{0.157}$ 对应 02:20–02:35 UTC 的不规则冰粒与团块霰，图上画至约 8 mm。两条是个例拟合，图线终点不等同于正式有效上限。式 (9) 另列球形近似 $v_t=(4g\rho_sD/(3C_D\rho_a))^{0.5}$，此式须用一致单位（SI 下 $D$ 用 m，$g$ 用 m s⁻²，粒子与空气密度用 kg m⁻³，阻力系数无量纲）。
- **2008**　已见[原文 §2、§4b、图 3 及式 (2)–(4)](https://journals.ametsoc.org/view/journals/apme/47/10/2008jamc1869.1.xml)，[DOI](https://doi.org/10.1175/2008JAMC1869.1)。聚合体为主，地形及层状降雪，环境风速 <4 m s⁻¹，按 1 mm 分箱均速拟合。摘要给总范围 0.5–20 mm，各组不保证覆盖整个区间。速度已按 $v_{t,1000}=v_{t,\mathrm{obs}}(P_\mathrm{obs}/P_{1000})^{0.5}$ 订正到 1000 hPa。

| 2008 式号 | 温度组与实际窗口（°C） | 原式 |
|---|---|---|
| (2) | −10，−11 < T < −9 | $v_t=0.55D^{0.23}$ |
| (3) | −5，−7 < T < −3 | $v_t=0.67D^{0.25}$ |
| (4) | −1，−2 < T < 0 | $v_t=0.87D^{0.23}$ |

**转引差异**　2008 表 1 把 1974 未凇附聚合体写成 $0.81D^{0.16}$，1974 表 1 实印 $0.8D^{0.16}$。引用 1974 表时以上面的原表为准。

## 3. 湍流、横向摆动与翻滚

- **Garrett & Yuter (2014, GRL)**　见[原文摘要、表 2、图 3 与讨论](https://www.environmentanalytics.com/pdfs/GarrettYuter_GRL_2014_fallspeedofgraupel.pdf)，[DOI](https://doi.org/10.1002/2014GL061016)。犹他州 Wasatch 山区多角度雪花相机观测中，凇附较重的粒子较紧实、较快。弱湍流中霰的速度分布众数约 1 m s⁻¹，有尺寸依赖。强湍流使分布向快、慢两侧展宽，低于 0.5 m s⁻¹ 的慢速峰更明显。强湍流组及低温组的对数速度与对数尺寸几乎不相关（$r=-0.05$、$0.06$）。当地湍流指标 $E$ 的低、高四分位分界为 0.4、3.4 m² s⁻²，山顶气温分界为 −13、−5 °C。分组结果限该地样本，不能推出固定增速比例。
- **仪器影响的后续检验**　[Fitch et al. (2021)，原文摘要与引言](https://doi.org/10.5194/amt-14-1127-2021) 直接讨论上述解释。北极观测中，相机有双层防风装置且风速 ≤5 m s⁻¹ 时，测得的速度才与雷达均值较吻合。无防风装置的模拟中，风速 5、10 m s⁻¹ 时，仪器上方上升气流分别使平均落速降低 55%、74%。该结果提示慢速峰可能混入仪器效应，不能直接拿这两个百分数校正犹他数据。
- **Nemes et al. (2017, JFM)**　见[原刊摘要](https://doi.org/10.1017/jfm.2017.13)。近地层实测雪粒下落快于由粒子响应时间推算的静空气终速，作者解释为湍流增强沉降。响应时间从加速度分布与数值结果的比较推断。这里 $St=0.1$–$0.4$ 是以 Kolmogorov 时间尺度定义的 **Stokes 数**，无量纲。未给出由该数直接确定的摆频。
- **Zeugin et al. (2020, GRL)**　见[原文摘要和正文](https://doi.org/10.1029/2020GL087832)。真实形状的阻力矩阵计算显示静空气 Stokes 流中会有偏移或螺旋沉降、偏好取向。严格适用到约 100 μm，作者讨论外推到约 1 mm。没有据此确认毫米级大气雪花的固定翻滚频率。

**直接给出频率的来源**　Li, Guala & Hong (2024)，[JFM 正文及表 4](https://doi.org/10.1017/jfm.2024.601)。数值及公式亲见[刊版 PDF 表 2–4 及相邻正文](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/633463778F8CAB2E60EFB3D8AA33B1A5/S0022112024006013a.pdf/field-investigation-of-3-d-snow-settling-dynamics-under-weak-atmospheric-turbulence.pdf)，频率及 Strouhal 数与[作者预印本表 IV](https://arxiv.org/pdf/2406.08737) 一致。弱湍流野外三维轨迹，测量量为加速度波动，$St=\overline{f_{\mathrm{horz}}}\,\overline{D_p}/\overline{W_s}$ 为 **Strouhal 数**。$D_p$ 以 m 计，聚合体和霰用等投影面积圆直径，枝晶和针晶用长轴，$W_s$ 为沉降速度（m s⁻¹）。

下表按各观测时段的优势粒型分组。表 2 给出的优势粒型占比依次为 55.8%、93.3%、55.4%、57.2%，每组均混有其他粒型。$D_p$ 和 $W_s$ 列保留表 2、3 的均值，表 4 的无量纲数照录。

| 优势粒型 | 平均 $D_p$（mm） | 平均 $W_s$（m s⁻¹） | 平均水平频率（Hz） | 平均竖直频率（Hz） | Strouhal 数（无量纲，原表） |
|---|---:|---:|---:|---:|---:|
| 聚合体 | 0.96 | 1.37 | 2.6 | 3.8 | $2\times10^{-3}$ |
| 霰 | 0.75 | 1.06 | 5.6 | 6.6 | $4\times10^{-3}$ |
| 枝晶 | 0.93 | 1.14 | 2.0 | 3.3 | $2\times10^{-3}$ |
| 针晶 | 0.74 | 1.45 | 2.5 | 4.1 | $1\times10^{-3}$ |

横向蜿蜒、竖向加速度变化与整片绕轴转一周是三个不同事件。论文讨论了姿态与阻力变化，不能把上表的 Hz 直接标成翻滚转数。

## 4. 新雪堆积与沉降

### 4.1 堆积密度

- Judson & Doesken (2000)，见[原文摘要](https://climate.colostate.edu/pdfs/Judson_Doesken_DensityFreshFallenSnow_BAMS.pdf)，[原刊](https://journals.ametsoc.org/view/journals/bams/81/7/1520-0477_2000_081_1577_doffsi_2_3_co_2.xml)。科罗拉多、怀俄明山地 6 个林中避风站，按日测雪板厚度与水当量。全样本 **10–257 kg m⁻³**，72% 在 **50–100 kg m⁻³**，各站四年均值 72–103 kg m⁻³。一天内已可能发生沉降。
- Helfricht et al. (2018)，见[原文 §2、§4](https://doi.org/10.5194/hess-22-2655-2018)。阿尔卑斯山区四站，按小时增量估计并作沉降修正，跨站和时段的平均值 68 kg m⁻³，标准差 9 kg m⁻³。筛选条件包括小时新雪厚度 >2 cm、水当量 >1.5 mm、湿球温度 <0 °C、风速 <5 m s⁻¹。这个标准差不能用作全球单次新雪的离散度。

### 4.2 休止角

**新落雪样品有实测约 62° 的个例。** Eidevåg et al. (2022)，见[原文表 1、图 7 橙色星点及重复试验说明](https://research.chalmers.se/publication/528014/file/528014_Fulltext.pdf#page=6)，[DOI](https://doi.org/10.1016/j.coldregions.2021.103470)。PP 1 是室外表层新落的降水粒子，试验温度表列 −12 °C，落高 0.1 m，底座直径 50 mm。**约 62° 是按图读出的均值**，只适用于该样品和装置。同一试样在 −12 °C 放置 16 h 后，角度平均小 4°。这是小堆相对水平面的坡角，不能代替山坡雪崩临界坡度。另见 [Willibald et al. (2020) §2](https://doi.org/10.1017/jog.2020.36)，其实验中枝状新雪经变质处理才制成圆粒和棱面晶，玻璃珠或冰球的角度不能转引为新落枝晶的角度。

### 4.3 悬伸、雪檐和跨缝架桥

| 原始观测 | 亲见的定量依据 | 可解释的范围 |
|---|---|---|
| Tsutsumi 等 (2006)，[日本雪工学会原刊摘要](https://doi.org/10.4106/jsse.22.3) | 旭川平屋顶，背风积雪超过女儿墙高度后形成雪檐。形成期报告降雪 10 cm d⁻¹、平均风速超过 3 m s⁻¹。悬伸后受自重下弯，再积风吹雪。 | 形成条件的观测个例，未给固定悬伸比例。 |
| Chiba 等 (2021)，[原刊摘要](https://doi.org/10.5331/seppyo.83.3_249) | 天然雪风洞，木制平屋顶带女儿墙，风速 3 m s⁻¹ 时屋檐外悬约 **0.15 m**。 | 风吹积雪埋过女儿墙的试件。 |
| Chiba & Otsuki (2023)，[原文 §2、图 1、图 5 旁的 Ex I (2019) 说明](https://www.jstage.jst.go.jp/article/aijs/88/808/88_898/_pdf)，[DOI](https://doi.org/10.3130/aijs.88.898) | −5 °C 天然新雪风洞，每次 3.0 min。风速 3.0 m s⁻¹ 时外伸约 **40 mm**，3.5 m s⁻¹ 时约 **30 mm**、雪檐厚度 ≤10 mm。 | 1.0 × 0.9 m 木制平屋顶，预铺雪深 0.2 m，高出女儿墙 0.1 m。40 mm 是水平伸出量。文中的檐侧新增积雪约 10 mm，不能当成整个承载雪层厚度。 |
| Hancock 等 (2020)，[斯瓦尔巴陆基激光扫描原文，表 2 与 PB2 剖面](https://doi.org/10.5194/nhess-20-603-2020) | 2017 年 1 月 12–21 日，Platåberget 的 PB2 水平扩展 >3.5 m，区间平均增长率 17 mm h⁻¹。多次风暴期超过 10 mm h⁻¹。 | 风输雪山脊雪檐，数值为两次扫描间的水平增长，不代表失稳前的极限跨度。 |

**小尺度边缘与跨缝**　上述两项风洞实验在相同名义风速下也给出不同悬伸量。未见原文给出能从新雪厚度唯一推出无支撑悬伸量或最大跨缝宽度的通式，未找到可核的通用倍数。Helfricht 等 [§2](https://doi.org/10.5194/hess-22-2655-2018) 提到致密层或硬壳会跨过雪枕承载新雪，从而使水当量读数偏低，属测量误差讨论，未测新雪架桥的极限宽度。

### 4.4 新雪沉降速率

Schleef, Löwe & Schneebeli (2014)，见[原文 §3.3–3.3.1、图 5](https://doi.org/10.5194/tc-8-1825-2014)。表 1 中编号为 snow 14 的新雪的初始冰体积分数约 0.06–0.09，在平均 −3.1、−8.3、−13.4 °C 的等温试验中，无附加载荷时首日几乎没有压密，133 Pa 附加应力时首个 24 h 的相对密度增幅为 **27–48% d⁻¹**。这是压密率。

若单位面积雪质量保持不变，令 $q=\Delta\rho/\rho_0$，则 $H_1/H_0=1/(1+q)$。**按质量守恒换算**，上面的 27–48% 增密相当于一天厚度减少约 **21.3–32.4%**。这是换算值，原文没有这一厚度公式或百分数。不能把首日速率逐日线性外推。[Schleef & Löwe (2013)，图 6 前后正文](https://doi.org/10.3189/2013JoG12J076) 另见 −20 °C、初始 102–109 kg m⁻³、0/133/215/318 Pa 试验，前 20 h 的增密速率已明显减慢。

## 5. 二维雪晶生长

两套模型都把空间和时间离散化。下列质量、阈值、比例、时间步均用模型自身的归一化单位，不能直接解释成 °C、相对湿度百分数、kg m⁻³ 或实验测得的扩散系数。两个模型里的同名希腊字母含义不同。

### 5.1 Reiter (2005)

[A Local Cellular Model for Snow Crystal Growth，DOI](https://doi.org/10.1016/j.chaos.2004.06.071)。已见[作者预印本](https://webbox.lafayette.edu/~reiterc/mvp/sfn/sfn_pp.pdf) 的 *Model and Parameter Diagram*、*Variation on Diffusion*、图 2–5。**扩散公式原文有，下面合并整个更新的记号是依正文所写。**

1. 六角格，每格六邻。初始中心 $s=1$，其余为背景 $\beta$。距中心固定欧氏距离的外边界保持 $\beta$。$s\ge1$ 为冰。按本步开始的状态，冰格或与冰紧邻的格均为可接收格，记其指示量为 $I$。
2. 分出可扩散场 $u=(1-I)s$，可接收格在这个场中置零，零值参加平均。另一路保留 $Is$，每个可接收格加 $\gamma$，表示从平面外补充的水量。
3. 原文扩散近似为 $u(t+1,P)\approx u(t,P)+\frac{\alpha}{12}[-6u(t,P)+\sum_{N\in nn(P)}u(t,N)]$。$\alpha=8a$ 是重标度的扩散参数，基本模型 $\alpha=1$ 时中心权重 $1/2$，每邻 $1/12$。把这一步的结果与上一步保留的量相加，即 $s'=I(s+\gamma)+(1-\alpha/2)u+(\alpha/12)\sum_{N\in nn(P)}u_N$。

**原图参数与范围。** 图 3 在 $\alpha=1$ 下抽样 $0\le\beta\le0.95$、$0\le\gamma\le1$，约 400 × 400 格，接近圆边界或达到 10,000 步为止。正文说 $\beta=\gamma=0$ 不长，$\beta=0,\gamma>0$ 成板。低 $\gamma$ 时从较低到较高 $\beta$ 可见枝晶到星形，高 $\gamma$ 时出现板、扇区或宽星形。这是样本趋势，原文没有连续的精确相界。

| 亲见的图例 | $\alpha$ | $\beta$ | $\gamma$ | 对应外观 |
|---|---:|---:|---:|---|
| 图 4 左上 | 1 | 0.3 | 0.0001 | 细枝晶 |
| 图 4 右上 | 1 | 0.35 | 0.001 | 粗枝晶 |
| 图 4 左下 | 1 | 0.6 | 0.01 | 分枝互相填合的星形 |
| 图 4 右下 | 1 | 0.9 | 0.05 | 扇区形，内部有小空隙 |
| 图 3 首行与正文 | 1 | 0 | 0.0001、0.001、0.0035、0.01、0.05、1.0 | 板状，生长速率不同 |
| 图 3 最右列，按图读 | 1 | 0、0.1、…、0.9、0.95 | 1.0 | 实心六角板 |

图 5 另见 $\beta=0.4,\ \gamma=0.0001$ 时 $\alpha=0.500,0.501,0.502$ 都长出枝晶，细节差别明显。

### 5.2 Gravner & Griffeath (2008)

[Modeling snow crystal growth II: A mesoscopic lattice map with plausible dynamics](https://doi.org/10.1016/j.physd.2007.09.008)，*Physica D* 237, 385–404。**已见[作者 2007 年 9 月修订稿](https://www.math.ucdavis.edu/~gravner/papers/h2l.pdf) §5 式 (1)–(5)、§6 和 §8 参数附录原表。** 以下按该版本的图号、式号，未假定期刊排版页码相同。研究对象是水汽沉积生长的薄平面雪晶。每格约 5 μm、一步约百分之几秒是作者的量级解释，未标定为固定物理换算。

**初态与符号。** 三角点阵每点六邻，$\mathcal N_x$ 含自身及六邻。状态 $(a,b,c,d)$ 依次是已附着标志、边界准液态质量、晶体质量、可扩散水汽质量。中心 $(1,0,1,0)$，其余 $(0,0,0,\rho)$。$A$ 是已附着点集，$\partial A$ 是紧邻 $A$ 的未附着点集。未附着格可以已有 $c>0$。原模型在无限格上，作者有限格计算用周期外边界，晶面本身用反射条件。

| 参数 | 归一化含义 |
|---|---|
| $\rho$ | 初始环境的可扩散质量密度 |
| $\beta$ | 只有一或两个已附着邻居时的边界质量阈值，文中通常约 1.05–3 |
| $\alpha,\theta$ | 三邻凹处的较低边界质量阈值及启用该阈值所需的邻域水汽总量上限 |
| $\kappa$ | 边界水汽直接结晶的比例 |
| $\mu,\gamma$ | 边界准液态质量、尚未附着的晶体质量各自回到水汽的比例 |
| $\sigma$ | 独立乘性噪声幅度，0 表示省略噪声步。附录上标 b 有特殊含义，见下。 |

**一次完整更新。** 每一小步按该小步开始时的值同时更新，再传给下一步。以下省去原式时间下标，右侧为步前值，撇号为步后值，未列的量保持。已附着点永久不再变化。

1. **扩散，式 (1)**　所有未附着点取 $d'(x)=\frac17\sum_{y\in\mathcal N_x}d(y)$。若 $y\in A$，将这一项换成 $d(x)$，有几个已附着邻居就替换几项，分母仍为 7。
2. **冻结，式 (2)**　在 $\partial A$ 上，$b'=b+(1-\kappa)d,\quad c'=c+\kappa d,\quad d'=0$。
3. **附着，式 (3a)–(3d)**　取冻结后的场，令 $n$ 为当前已附着邻居数，$S=\sum_{y\in\mathcal N_x}d(y)$。对所有边界点同时判定。满足下表条件者设 $a'=1,\ c'=b+c,\ b'=0$。式 (3d) 修订稿末项印成步前的 $b^\circ=0$，此处按紧邻文字「边界质量转成晶体质量」解释为转移后清零。

   | $n$ | 本步加入晶体的条件 |
   |---|---|
   | 1 或 2 | $b\ge\beta$ |
   | 3 | $b\ge1$，或同时满足 $S<\theta$ 与 $b\ge\alpha$ |
   | ≥4 | 无条件。式 (3b) 印为 $n\ge3$，合并 (3c) 后等价于本表。 |

4. **融化，式 (4)**　在仍未附着的边界上，$b'=(1-\mu)b,\quad c'=(1-\gamma)c,\quad d'=d+\mu b+\gamma c$。同一步的两项回流均按转移前质量算，永久附着部分不融化。
5. **噪声，式 (5)**　可选。逐点独立取 $d'=(1+\sigma)d$ 或 $d'=(1-\sigma)d$，各概率 $1/2$。完成后推进一个时间步。该步只在期望上保持质量。

**逐图对应的参数。** 亲见[附录 §8，稿内 p.36](https://www.math.ucdavis.edu/~gravner/papers/h2l.pdf#page=37) 及图 2、[图 9](https://www.math.ucdavis.edu/~gravner/papers/h2l.pdf#page=22)、图 12、图 16 的图例或相邻描述。图 9 和图 12 在附录留空的扫描变量分别由图上标签和正文补齐。下表保留原来小数位，省略小数点前的零。

| 图位与形态 | ρ | β | α | θ | κ | μ | γ | σ 或附录末栏 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 右下，星状枝晶 | .64 | 1.6 | .21 | .0205 | .07 | .015 | .00005 | 0 |
| 9 上中，扇区板形，按图读 | .41 | 1.3 | .08 | .025 | .003 | .07 | .00005 | 0 |
| 9 右下，六臂枝晶，按图读 | .50 | 1.3 | .08 | .025 | .003 | .07 | .00005 | 0 |
| 12 首幅，纤细星状枝晶 | .5 | 1.4 | .1 | .005 | .001 | .04 | .001 | 0 |
| 16 左，带噪声星状枝晶 | .66 | 1.6 | .4 | .025 | .075 | .015 | .00005 | .000006 |
| 16 右，带噪声的扇区分枝 | .8 | 2.6 | .006 | .005 | .05 | .015 | .0001 | .00005 |
| 2 右上，扇区板 | .8 | 2.9 | .006 | .004 | .05 | .015 | .0001 | .00002ᵇ |

**附录脚注 b**　图 2 右上的 .00002 是每步可扩散质量的确定性增加比例，即乘 $1.00002$，不作随机正负扰动。图 16 右的末栏才是该行的随机噪声。参数对应论文所示个例，未运行模型复现，也未把图样归为自然界的发生概率。

## 6. Nakaya / Libbrecht 雪晶形态图

Nakaya 在 [1955 年《Snow Crystals and Aerosols》摘要及开篇](https://hdl.handle.net/2115/34224) 回顾了以生长温度和过饱和度划分晶型的实验，并指出原图仍有局限。下表直接依据 [Libbrecht (2005) p.860 图 2 及图注](https://www.its.caltech.edu/%7Eatomic/publist/rpp5_4_R03.pdf#page=6)（[DOI](https://doi.org/10.1088/0034-4885/68/4/R03)），图注注明改绘自 Furukawa。**已见图，以下为按图中示意晶体位置读出的约数，只表示晶型示例所在位置。**

| 生长处气温（约 °C） | 较低过饱和度（g m⁻³） | 较高过饱和度（g m⁻³） |
|---|---|---|
| −2 | 0.02–0.07，板晶 | 0.15，枝晶 |
| −5 至 −9 | 0.02–0.06，实心棱柱 | 0.11，空心柱，约 0.16–0.20 可见针晶 |
| −13 至 −17 | 0.04，实心板，约 0.10 为薄板 | 0.17，扇区板，约 0.26 为星状枝晶 |
| −24 至 −30 | 0.02–0.06，板晶 | 约 0.12–0.14，可见柱晶，低温区两大类均可见 |

图示常压空气中单晶从水汽生长的形态。纵轴是相对于冰饱和的**水汽质量浓度超额**，单位为 g m⁻³，不能当成相对湿度或百分过饱和度。水饱和曲线指相对于过冷液水恰饱和的条件。温度主要改变板状与柱状的生长偏好，同一温区内较高过饱和度常伴随更复杂的分枝。这里的温度是晶体生长时当地的温度，成品飘到地面时可能已跨过多个温区。

## 7. 雪的可见光学

**反照率。** Grenfell, Warren & Mullen (1994)，见[原刊摘要](https://doi.org/10.1029/94JD01484)。南极点站与 Vostok 站的光谱观测，紫外和可见光区反照率约 **0.96–0.98**（无量纲）。此处指洁净南极雪面对应波段的反射通量比。原文还报告近红外强吸收带反照率可低于 0.15，故不能把 0.96–0.98 当成太阳短波全波段平均值或任意城市积雪的反照率。

**两种蓝色要分开。** 晴天投影区失去直射日光后，主要由偏蓝的天空散射光照亮，周围亮雪的颜色也会影响感知。见 [Churma (1994) 原刊摘要](https://doi.org/10.1364/AO.33.004719)。雪洞、厚雪内部的蓝色则来自冰对长波可见光较强的吸收。冰粒的多次散射延长了传播路径，红光损失更多。见 [Bohren (1983) 原刊摘要](https://doi.org/10.1364/JOSA.73.001646)。仅凭「暗」不能推出蓝色有多深。

| 量及适用介质 | 原文数值与单位 | 亲见位置与限制 |
|---|---|---|
| 冰的吸收，蓝紫端 | 390 nm 附近吸收长度至少 700 m，取倒数得 $\lesssim1.43\times10^{-3}$ m⁻¹ | [Warren, Brandt & Grenfell (2006) 原文摘要](https://atmos.uw.edu/~sgw/PAPERS/2006_icemcx.pdf)，[DOI](https://doi.org/10.1364/AO.45.005320)。由洁净南极雪内太阳光衰减反演，倒数是换算值。 |
| 冰的吸收，另一组反演 | 440 nm 最低点附近约 $2\times10^{-2}$ m⁻¹ | [Picard, Libois & Arnaud (2016) 原文摘要与方法](https://doi.org/10.5194/tc-10-2655-2016)。作者用更多雪中辐亮度剖面得出较高估计，讨论了探头和杂质的影响。两篇对蓝端吸收的估计有明显分歧。 |
| 冰的红光吸收参考值 | 650 nm，$\sigma_{\mathrm{abs,ice,ref}}=2.6\times10^{-1}$ m⁻¹ | [Allgaier & Smith (2022) 作者稿 §6](https://arxiv.org/html/2204.08432v2#S6)，[DOI](https://doi.org/10.1364/AO.457976)。这是该文的反演输入。回查其文献 [30] 的[冰川实测原文图 7 及结论](https://doi.org/10.1017/jog.2022.34)，激光波长为 405、520、640 nm，且作者提示 640 nm 受时间分辨率限制。未见原文直接报告 650 nm 的这项独立实测值，二手来源为 Allgaier & Smith §6。 |
| 雪层的有效各向同性散射 | $\sigma_{\mathrm{sca}}=2.13(\pm0.16)\times10^2$ m⁻¹，散射长度 $4.7(\pm0.4)$ mm | 同文 §6、式 (12) 后的实测结果。俄勒冈 Cascades 地区降雪两天后，密度 125.9 kg m⁻³，轻凇附星晶及碎片，650/405 nm 双波长测量，23 次中 10 次可用。原文另以 $g=0.89$ 讨论前向散射，不能混用不同散射长度定义。 |

**同一来源内的红蓝对照。** [Warren (2019) 综述 §4](https://doi.org/10.1098/rsta.2018.0161) 直接给出冰的近似吸收长度，700 nm 约 2 m，400 nm 约 200 m。按倒数换算，吸收系数分别约 0.5、0.005 m⁻¹。这是综述的量级示例，蓝端不确定性见上表。

表内冰的吸收和含气孔雪层的散射来自不同介质及样本，不能直接相除当作同一雪层的单次散射反照率。

## 8. 2026 年平安夜满月与近地点

**是满月，也在当天经过近地点。** 时间均按世界时日期比较，距离取地心至月心，不能把满月瞬间距离写成近地点距离。

| 事件 | 2026-12-24 UTC | 地月中心距 | 亲见依据 |
|---|---|---:|---|
| 满月瞬间 | **01:28** | 约 **356,740 km** | [USNO 月相表](https://aa.usno.navy.mil/api/moon/phases/date?date=2026-12-24&nump=8)、[timeanddate 月相](https://www.timeanddate.com/news/astronomy/moon-december-2026)，距离见 [Espenak 满月近地点专表](https://astropixels.com/ephemeris/moon/fullperigee2001.html) 2026 行。 |
| 近地点 | **08:31** | 约 **356,650 km** | [timeanddate，地点选 UTC](https://www.timeanddate.com/astronomy/moon/distance.html?year=2026&n=1440) 的 12 月 24 日行。另见 [Espenak 近地点表](https://astropixels.com/ephemeris/moon/moonperap2001.html)，列 08:30 GMT，同为 356,650 km。 |

[日本国立天文台](https://www.nao.ac.jp/astro/sky/2026/12-topics04.html) 也给出日本时间 10:28 满月、17:31 过近地点，减去 9 小时与上表一致。按 timeanddate 两项时刻相减，满月早约 **7 小时 03 分**。近地点的两表相差 1 分钟，保留各表精度，不推断秒数。

**1990–2060 年，含首尾。** 逐年从 NASA GSFC 的 [1901–2000](https://eclipse.gsfc.nasa.gov/phase/phases1901.html) 与 [2001–2100](https://eclipse.gsfc.nasa.gov/phase/phases2001.html) 两张 UT 表中只取 Full Moon 列，71 个年份共查到 74 个 12 月满月。筛出 7 个日期，再逐项核对下表链接的 USNO 月相记录，分钟一致。12 月 24 日共 4 次，25 日共 3 次。

| 日期与时刻（UTC，分钟） | USNO 原始记录 |
|---|---|
| 1996-12-24 20:41 | [1996 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=1996-12-24&nump=2) |
| 2007-12-24 01:16 | [2007 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2007-12-24&nump=2) |
| 2015-12-25 11:11 | [2015 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2015-12-24&nump=2) |
| 2026-12-24 01:28 | [2026 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2026-12-24&nump=2) |
| 2034-12-25 08:54 | [2034 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2034-12-24&nump=2) |
| 2045-12-24 00:49 | [2045 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2045-12-24&nump=2) |
| 2053-12-25 09:23 | [2053 年 12 月](https://aa.usno.navy.mil/api/moon/phases/date?date=2053-12-24&nump=2) |

## 9. 纸与圣诞的文化史

以下逐条核读馆藏、档案机构或地方机构页面。馆藏记录直接说明实物及馆方断代，回顾文章中的传说和起源推测另标。19 世纪学校记录未见原文，二手来源为下列 Moravian Archives 史料简报及 Niesky 堂区说明。

### (a) Herrnhuter Stern / Moravian star

**学校和几何手工的联系成立，首创过程仍有传说成分。** [Niesky 弟兄会堂区](https://niesky.ebu.de/aktuelles/stern) 把早期制作追到当地的摩拉维亚弟兄会寄宿学校，并明确称由数学教师发起的细节来自口述传统。[Moravian Archives 第 49 期，2009 年 12 月](https://moravianchurcharchives.org/thismonth/09%20dec%20star.pdf) 记载了用纸做几何棱锥的教学背景。1821 年学校周年庆有一颗 110 尖发光星，档案馆所列第一条明确为圣诞节制作纸星的记述在 1867 年。两个年份指不同事件，地点是德国 Niesky。

### (b) 丹麦编织纸心 julehjerter

**安徒生作品有实物依据，年代有分歧，发明权未定。** [Museum Odense 藏品 HCA/A-1116-Q](https://samlinger.museumodense.dk/hca/a-1116-q) 是安徒生用黄、绿纸编成的心。馆方称其为已知最早的一枚，推测作于 H. C. Ørsted 去世之前，约 **1850 年**，同时说明不知是否由安徒生发明。

[Frederikssund Museum 的节俗介绍](https://frederikssundmuseum.dk/10-december-det-flettede-julehjerte/) 则称为 **1860 年代** 赠给 Mathilde Ørsted 的无提环礼物，对原本是否作为树饰也持不同意见。精确制作年未定。若引用实物的断代，应保留「欧登塞博物馆估为约 1850 年」这一出处限定。

### (c) 德国 Fröbelstern

**纸星和德国圣诞习俗的联系成立，以福禄贝尔命名，发明归属无确证。** [图林根州旅游机构的传统手工介绍](https://www.thueringen-entdecken.de/w/froebelstern) 说明其作为降临期及圣诞树装饰的用途、名称与教育家 Friedrich Fröbel 的关系，也指出起源尚未完全厘清。[Fröbelhaus 的实作说明](https://www.das-froebelhaus.de/friedrich-froebel/froebelstern) 展示用四条纸交织折出 16 个尖角，其中 8 个平面、8 个立体。未见支持「由 Fröbel 本人首创」的原始记录。

### (d) Scherenschnitte

**有圣诞题材实物，这个词的范围比人像剪影广。** [瑞士国家博物馆《Paper cuts》展览](https://www.landesmuseum.ch/en/exhibition/archive/scherenschnitte-5403) 展示用剪刀或小刀制成的剪纸作品。[伯尔尼州传统名录](https://www.lt.bkd.be.ch/de/start/traditionen/scherenschnitt.html) 记述其在中欧传播及瑞士地区风格。德国 [Museum des Heimatvereins Hörde 馆藏《Weihnachtskrippe》](https://nat.museum-digital.de/object/1989170) 明列 1946 年的圣诞马槽剪纸。该实物支持圣诞用途，不能据此把整个技法的起源限定在圣诞节。

### (e) Putz houses

**树下微缩村落与纸板屋均有据，时间层次要分开。** [Mahoning Valley Historical Society / Arms Family Museum](https://mahoninghistory.org/2012/12/04/memories-of-christmas-past-putz-houses/) 追述宾夕法尼亚德裔、摩拉维亚家庭树下的耶稣诞生场景，后来扩展到农场、村庄等，并记载战后日本量产纸板房屋。[Glencairn Museum 展品说明](https://www.glencairnmuseum.org/newsletter/december-2011-memories-of-christmas-past-tree-with-vintage-g.html) 具体记载日本制造、带玻璃纸窗的二战前纸板建筑。早期 putz 指整套布景，材质不限于纸板。

## 10. 名称查重结果（2026-12-24）

| 名称 | GitHub 公开项目 | Mac App Store（美国、中国大陆） | Product Hunt（产品前 3 页及发布页） |
|---|---|---|---|
| Papersnow | [未检出同名 Mac 软件或知名项目](https://github.com/search?q=papersnow+in%3Aname&type=repositories) | [美区](https://itunes.apple.com/search?term=Papersnow&country=us&entity=macSoftware&limit=200)、[中区](https://itunes.apple.com/search?term=Papersnow&country=cn&entity=macSoftware&limit=200) 均未检出同名 Mac 软件 | [产品](https://www.producthunt.com/search?q=papersnow)、[发布](https://www.producthunt.com/search/launches?q=papersnow) 均未检出同名 Mac 软件或知名项目 |
| Paper Snow | 有同名浏览器游戏 [StarKnightt/paper-snow](https://github.com/StarKnightt/paper-snow) 和 [k2s1/paper-snow](https://github.com/k2s1/paper-snow)，另有网页组件 [efpont/paper-snow](https://github.com/efpont/paper-snow)。未见同名 Mac 软件或知名项目。 | [美区](https://itunes.apple.com/search?term=Paper+Snow&country=us&entity=macSoftware&limit=200)、[中区](https://itunes.apple.com/search?term=Paper+Snow&country=cn&entity=macSoftware&limit=200) 均未检出同名 Mac 软件 | [产品](https://www.producthunt.com/search?q=paper+snow)、[发布](https://www.producthunt.com/search/launches?q=paper+snow) 均未检出同名 Mac 软件或知名项目 |
| Papernight | [未检出同名 Mac 软件或知名项目](https://github.com/search?q=papernight+in%3Aname&type=repositories) | [美区](https://itunes.apple.com/search?term=Papernight&country=us&entity=macSoftware&limit=200)、[中区](https://itunes.apple.com/search?term=Papernight&country=cn&entity=macSoftware&limit=200) 均未检出同名 Mac 软件 | [产品](https://www.producthunt.com/search?q=papernight)、[发布](https://www.producthunt.com/search/launches?q=papernight) 均未检出同名 Mac 软件或知名项目 |
