# 积雪、融水和冰柱｜模型与事实核对
核对日期 2026-12-24。范围为积雪的强度、沉降、烧结和失稳，融雪、结冰、水滴及风温与表面霜，共 14 项。
据所见原文转录，标明页码、式号或图表。仅见摘要、据转载文本核对和读图近似值另标。数值按原单位给出，未见原文的部分列在末节。

## 1. 抗拉强度与密度

Jamieson & Johnston (1990)，见 [Journal of Glaciology，pp.104–105，图 3、式 (4)、表 III](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/B8BDBE9DA016C61B0438990281F07917/S002214300000561Xa.pdf/insitu_tensile_tests_of_snowpack_layers.pdf#page=3)。原位拉断雪层试件，以各组重复试验的平均强度对平均密度作图，共 66 组。原式为 $\sigma=A(\rho/\rho_{\mathrm{ice}})^a$，雪密度 $\rho$ 用 kg m⁻³，$\rho_{\mathrm{ice}}=917$ kg m⁻³，$\sigma$、$A$ 用 kN m⁻²，$a$ 无量纲。

| 表 III 的雪层分组 | $A$（kN m⁻²） | $a$ | 试验密度（kg m⁻³） |
|---|---|---|---|
| I　新雪、部分沉降的雪粒、圆粒（均无融化迹象），也含由新雪、部分沉降雪粒或圆粒组成的多层试件 | 79.7 | 2.39 | 100–345 |
| II　棱面晶，或兼有棱面化与圆化且无融化迹象的雪粒 | 58.3 | 2.65 | 190–260 |

**干雪的限定。** p.104 说明，筛选后的 457 次试验中保留了 4 层、21 次在 0 °C 经手捏判为微湿的试验，图 3 也单列微湿圆粒。p.105 还指出，第 II 组有些较弱试件在加载前已断，回归可能偏高。

## 2. 弱雪层剪切强度与密度

Jamieson & Johnston (2001)，见 [pp.66–67，表 8、图 7、式 (9)–(10)](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/4791931D28175E01ED68D28281308453/S0260305500263295a.pdf/evaluation_of_the_shear_frame_test_for_weak_snowpack_layers.pdf#page=8)。式 (9) 为 $\Sigma=A(\rho/\rho_{\mathrm{ice}})^B$。表 8 使用经剪切框尺寸修正、对应任意大试样的 $\Sigma_\infty$（kPa）。$\rho$、$\rho_{\mathrm{ice}}$ 用 kg m⁻³，$\rho_{\mathrm{ice}}=917$ kg m⁻³，$A$ 用 kPa，$B$ 无量纲。

| 表 8 直接拟合幂律的一栏 | 平均强度数据点数 | $\rho$（kg m⁻³） | $A$ | $B$ | $R^2$ |
|---|---|---|---|---|---|
| 降水粒子，不含霰 | 12 | 50–110 | 5.32 | 1.35 | 0.42 |
| 分解、破碎粒子 | 79 | 51–270 | 12.4 | 1.68 | 0.56 |
| 圆粒 | 16 | 105–270 | 8.54 | 1.26 | 0.45 |
| 棱面晶 | 60 | 110–330 | 9.7 | 1.58 | 0.41 |
| I　降水粒子、分解破碎粒子与圆粒 | 107 | 50–270 | 14.5 | 1.73 | 0.63 |
| II　棱面晶与深霜 | 70 | 110–330 | 8.5 | 1.48 | 0.37 |

**图 7 的两条线。** 原文按组分别比较直接回归与式 (10) 的对数回归 $\ln\Sigma=\ln A+B\ln(\rho/\rho_{\mathrm{ice}})$。图中 I 组画的是 $14.5(\rho/\rho_{\mathrm{ice}})^{1.73}$，II 组画的是 $18.5(\rho/\rho_{\mathrm{ice}})^{2.11}$。后者来自对数回归，$R^2=0.54$。

约 17% 的破坏面满足密度采样条件。相邻层厚度超过 35 mm，且其晶粒与破坏面上的晶粒无法区分，作者用这个邻层的密度做回归。表中不含表面霜。I 组排除霰，II 组排除正在圆化的棱面晶及表注 b 所列离群点。p.67 说明剪切框的法向荷载也会影响结果，不能直接把这些强度当作零法向应力下的内聚力。

## 3. 自重沉降

Jordan (1991)，见 [SNTHERM.89 技术报告，符号表 pp.viii–ix、p.10 式 (27)–(30)](https://erdc-library.erdc.dren.mil/server/api/core/bitstreams/81b728f8-8f72-4ef8-e053-411ac80adeb3/content#page=22)。季节性积雪的低应力范围内，初期沉降后由上覆雪重引起的相对厚度变化率为

$\left[\frac{1}{\Delta z}\frac{\partial\Delta z}{\partial t}\right]_{\mathrm{overburden}}=-\frac{P_s}{\eta},\qquad \eta=\eta_0 e^{c_5(273.15-T)}e^{c_6\rho_s}$。

$\Delta z$ 为层厚（m），$t$ 为时间（s），左侧单位 s⁻¹。$P_s$ 为雪荷载压力（N m⁻²），$\eta$ 为黏度系数（N s m⁻²），$T$ 为雪温（K），$\rho_s$ 为含液水在内的雪密度（kg m⁻³）。式 (29) 下列出 Anderson 建议的 $\eta_0=3.6\times10^6$ N s m⁻²、$c_5=0.08$ K⁻¹、$c_6=0.021$ m³ kg⁻¹。$\eta_0$ 对应 $T=273.15$ K、$\rho_s=0$。式 (30) 的总压密率 $CR$ 取相对厚度变化率的负值，另含变质项。

## 4. 新接触的烧结

**两粒冰之间的拉断力。** Gubler (1982)，见 [pp.458–461，式 (1)、表 I、图 2–3](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/24E249C0704F2A644EB289F7CF4C65DB/S0022143000005050a.pdf/strength_of_bonds_between_ice_grains_after_short_contact_times.pdf#page=2)。两个冰锥尖端接触，压紧一段时间后拉开。A 类试验按 $F_T=q\alpha t^\beta$ 拟合，$q=1\,\mathrm{s}^{-\beta}$，$F_T$ 和 $\alpha$ 用 N，压紧时间 $t$ 用 s，$\beta$ 无量纲。压紧力 $10^{-2}$ N，拉力加载率 $2\times10^{-2}$ N s⁻¹，62 组，−44 至 −0.16 °C。p.459 正文列出的时间序列为 2、5、10、20、40、80、160、320 s，表 I 列 2–300 s，表注另有部分延至 3000 s。

p.460 说明 $\beta$ 在 −1 至 −5 °C 一带最高，接近熔点时急降。**按 p.461 图 3 曲线读图**，−5 °C 附近约 0.4–0.5，−20 °C 附近约 0.3。图中区分逐步延长、缩短压紧时间和全组拟合。

**整份雪样的贯入阻力。** van Herwijnen & Miller (2013)，见 [pp.270–271，表 1 和方法、结果正文](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/0EE38666F876660D5D5176418E1A8356/S0022143000204310a.pdf/experimental_and_numerical_investigation_of_the_sintering_rate_of_snow.pdf#page=2)。−10 °C、相对湿度约 50%，筛雪装箱后 1–2 min 内做基准测量。以平均贯入阻力 $f$（N）定义无量纲比值 $F(t)=f(t)/f(t_0)$，按 $F(t)=a\,t^b$ 拟合。$t$ 从基准测量起算，表 1 用 min，$b$ 无量纲。表中 A–R 样品密度 104–400 kg m⁻³，末次测量在 289–474 min。实测 $b$ 平均 **$0.18\pm0.05$**，其中人工雪 A（分解、破碎粒子，104 kg m⁻³）为 $0.07\pm0.03$，单样品的误差为 95% 置信区间。这里的 0.18 描述相对贯入阻力，单个接触点的拉断力见上段。

## 5. 湿雪的强度与黏附

**雪层内部。** Techel、Pielmeier & Schneebeli (2008)，见 [pp.1019–1020、1024，§3.3、表 3](https://arc.lib.montana.edu/snow-science/objects/P__8125.pdf#page=6)。瑞士东部 3 次首次湿润试验，共 91 次雪微型贯入仪测量。$\theta$ 是液水占雪总体积的百分数。表内为初、末次贯入阻力中位数和末次层中部含水量中位数。

| 试验层 | 初始阻力（N） | 末次阻力（N） | 末次 $\theta$（体积 %） |
|---|---|---|---|
| 1 | 0.31 | 0.05 | 5.6 |
| 2 | 0.34 | 0.27 | 2.0 |
| 3 | 0.58 | 0.37 | 3.2 |

第 1 层的棱面晶与深霜在 $\theta<2\%$ 时已显著变软，第 3 层在接近 3% 时显著变软。第 2、3 层的下部有先稍增硬再变软的现象。作者没有测湿润沉降，不能把固定深度的含水量逐一对应到原来的子层。**雪粒间黏结最强的统一含水量未见原文。**

山野井克己、遠藤八十一 (2002)，见 [《雪氷》pp.448–449，式 (8)–(10)、图 6–7](https://www.jstage.jst.go.jp/article/seppyo1941/64/4/64_4_443/_pdf#page=6)。现场剪切强度 $\sigma=K\rho_{\mathrm{dry}}^{2.91}e^{-0.235\theta}$，$\sigma$ 用 Pa，干密度 $\rho_{\mathrm{dry}}$ 用 kg m⁻³，$\theta$ 按体积百分数代入。新雪、轻度压实雪、压实雪的 $K=9.40\times10^{-4}$，粒雪为 $4.97\times10^{-4}$。实测体积含水率 0–8.2%，同批按质量为 0–22.3%。式 (9) 把体积含水率为 0 时的强度比固定为 1。

**雪与固体表面的黏附。** Heil 等 (2020)，见 [pp.2、6、10，图 4a 和结论](https://doi.org/10.3390/app10165407)。这里的 LWC 是液水质量占雪总质量的百分数。基底 0 °C，人工雪在 6061 铝和光伏玻璃上的剪切黏附强度（Pa）都在 **约 20%（质量）** 达峰，再增湿时界面出现液层，黏附减弱。这个峰值只对应这两种界面。

## 6. 有内聚力材料的直立高度

### 6.1 直立切坡的教材公式

《Foundation Engineering-II》[第 5 单元，PDF 第 6、14–16 页，图 5.21、式 (5.31) 和例 5.7–5.8](https://egyankosh.ac.in/bitstream/123456789/28720/1/Unit-5.pdf#page=15)。教材从黏性土主动土压力分布出发，以合力为零求无侧向支撑的竖直开挖深度。原式及该单元的主动土压力系数为

$H_c=2z_0=\frac{4C}{\gamma\sqrt{K_a}},\qquad K_a=\frac{1-\sin\phi}{1+\sin\phi}=\tan^2\left(45^\circ-\frac{\phi}{2}\right)$。

$z_0$ 是主动土压力为零的深度，$H_c$、$z_0$ 用 m，$C$ 为内聚力（kN m⁻²），$\gamma$ 为单位体积的重量（kN m⁻³），$\phi$ 为内摩擦角（°），$K_a$ 无量纲。**式 (5.31) 下方的说明**指出，切坡与挡墙的破坏条件不同，实际无支护深度可能更小。这是土体模型。

- 正切形式见 [Srinix 地基工程讲义，PDF 第 24 页](https://srinix.org/lecture_notes/SEM6/FE%28MOD-1%29.pdf#page=24)，写作 $H_c=4c\tan\alpha/\gamma$，$\tan\alpha=\tan(45^\circ+\phi/2)$，该页例题取 $\phi=0$。
- 重度与密度的单位关系见 [Das & Sobhan，《Principles of Geotechnical Engineering》第 9 版，p.67，式 (3.14) 下](https://build-engr.com/wp-content/uploads/2026/07/Principles-of-Geotechnical-Engineering_9th-Ed-_-BM-Das-K-Sobhan.pdf#page=92)，$\gamma\ (\mathrm{kN\,m^{-3}})=g\rho\ (\mathrm{kg\,m^{-3}})/1000$，括号内 kg m⁻³ 指 $\rho$ 的单位，$g=9.81$ m s⁻²。以上按各自原式保留 $\gamma$。

### 6.2 新雪的内聚力与内摩擦角

Sharma、Yadav & Sharma (1968)，见 [pp.173、177–178，表 2–3 和结论](https://publicationsdrdo.in/index.php/dsj/article/download/7448/4142/19039#page=5)。Gulmarg 的履齿板剪切试验。**表 2 只有一行明确标为新雪**，表 3 又列了同日同一组数。其余三行有雪龄标注。

| 表 2 雪况 | 温度（°C） | 密度（g cm⁻³） | 板尺寸（in × in） | $C$（lb/in²） | $\phi$ |
|---|---|---|---|---|---|
| 新雪 | −5.0 | 0.125 | 8 × 8 | 0.110 | 39° |
| 2 日 | −3.5 | 0.200 | 4 × 4 | 0.250 | 45° |
| 2 日 | −3.5 | 0.200 | 9 × 36 | 0.104 | 34° |
| 3 日 | −9.0 | 0.286 | 6 × 6 | 0.125 | 42° |

p.178 结论把新雪写成 0.11 lb/in²、40°。表中 34°–45° 跨板尺寸和雪龄，不能称为新雪的实测范围。

四手井綱英 (1950)，见 [《雪氷》pp.36–38，式 (1)、表 1–2](https://www.jstage.jst.go.jp/article/seppyo1941/12/1/12_1_35/_pdf/-char/ja#page=3)。加压剪切试验写作 $\sigma_s=c+fP$，$f=\tan\theta$，抗剪力、黏着力和荷载按原文用 g cm⁻²。表 2 第 1 行「あらゆき」按手捏法归为湿雪 $W_2$，$c=725$ g cm⁻²，$\theta=61^\circ20'$，$f=1.83$。同一作者在[《雪圧による林木の雪害》pp.11、16，式 (4) 上下](https://www.ffpri.go.jp/fic/s/documents/73-1.pdf#page=13)把「あらゆき」定义为还保留雪晶形状的新雪，并指出小荷载时关系有弯曲。该项湿新雪试验和 Sharma 等的履齿板试验装置不同。

Matsushita、Matsuzawa & Abe (2012)，见 [pp.31–36，式 (1)、图 4、11–12](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/24C7A6999F8E402BE8C12FA00AAA82A5/S0260305500250064a.pdf/influences_of_temperature_and_normal_load_on_the_shear_strength_of_snow_consisting_of_precipitation_particles.pdf#page=2)。约 60 cm 厚人工枝晶雪，剪切框指数 $\mathrm{SFI}\simeq\Sigma=C+\sigma\tan\phi$。$\sigma$ 为砝码和板施加的法向应力，$\Sigma$ 为剪切强度，图 4 以 kN m⁻² 为单位，回归例为 $\mathrm{SFI}=1.06\sigma+0.32$。**按图 11b、12b 读点**，低温组 L（制雪后室温设为 −7 °C）上中下三层首测至 24 h，$C$ 约 0.1–0.6 kN m⁻²，$\tan\phi$ 约 0.5–1.3。后者是无量纲斜率，图上没有以度表示的角度范围。

## 7. 推雪时的压密与破裂

**刀前压入、开裂与块体分离。** Lysyannikov、Shram & Lysyannikova (2016)，见 [pp.1177–1180，图 1–4 及其讨论](https://elib.sfu-kras.ru/bitstream/handle/2311/27939/shram_v.g_0.pdf?isAllowed=y&sequence=2#page=2)，[DOI](https://doi.org/10.1016/j.proeng.2016.07.232)。用 1∶10、宽 250 mm 的平地机模型铲刀切削路面压雪，环境 −8 至 −5 °C。作者描述，切削角 15°–45° 时先将雪压入雪体，刃口继续深入，克服刀前雪的剪切阻力后雪片分离。裂纹形成后有碎块抛出，刀继续移动则过程重复。45°–50° 时很浅的切入就能分离雪粒。

图 2 的铲刀安装角固定为 45°，切深 10、20、30、40 mm。**读图 2a**，密度 400–450 kg m⁻³、切深 40 mm 的第 4 条曲线，切削角 15° 和 90° 时水平切削力分别约 0.75、0.80 kN。这两点是测力结果，文中未给相应的刀前密度增量。

**压密区有独立实测。** Wakahama & Sato (1977)，见 [p.176 的装置、pp.179–180 图 5 及正文](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/4CDFBF8395BA995FC59A01AF8FBFFB6E/S0022143000029269a.pdf/propagation-of-a-plastic-wave-in-snow.pdf#page=5)。1 kg 金属重物从 2 m 高处落下冲击雪块。初始密度 0.30 Mg m⁻³ 的试样，冲击后每隔 10 mm 测密度，压密区 A 从顶部 0.61 降至底部 0.49 Mg m⁻³，下方 B 区保持原密度。这里测的是落锤下方的雪。

**切削形态的适用范围。** 磯部等 (1981)，见 [p.125，§4.2](https://dil-opac.bosai.go.jp/publication/nrcdp/nrcdp_report/PDF/26/26isobe.pdf#page=21)。人工压雪接近 0 °C、较软且切削薄时观察到剪切型，低温硬压雪、高密度压雪或冰更接近裂纹型。

## 8. 屋面积雪滑动与雪檐断裂

**屋面开始滑动。** Cao 等 (2024)，见 [pp.3–5，§2.2–2.4、图 4](https://doi.org/10.3390/buildings14041036)。天然雪筛到 0.5 × 0.5 m 屋面试件上，雪块底面 0.3 × 0.3 m。避直射、弱风、气温低于 −10 °C、无融化，缓慢抬高一端，雪块刚开始滑动时记倾角。4 种材料各试 3、5、7 cm 厚，共 12 次。

- **图 4b 读图**　雪厚从 3 增至 7 cm，钢板与膜材的起滑角从约 25°–27° 降至约 18°，混凝土从约 65° 降至约 55°。玻璃的三次记录正文均报 90°。
- **另做的界面剪切试验**　同文 [pp.7–8，图 8–10](https://pdfs.semanticscholar.org/b55d/f475b5ea42de4499f28a4e94c702b7da67d7.pdf#page=7)，雪厚 5、10、15 cm，温度 −15、−10、−5、0 °C，共 48 次，强度 0.15–2 kPa。0 °C 时仍高于 −10 和 −15 °C，作者明确指出不能单凭达到 0 °C 判定屋面积雪滑落。

**山脊雪檐断裂。** Hancock 等 (2020)，见 [p.609 表 1、p.616 §5.2](https://nhess.copernicus.org/articles/20/603/2020/nhess-20-603-2020.pdf#page=7)。斯瓦尔巴两处山脊的 6 次雪檐坠落雪崩事件中，5 次伴随冬季风暴和断裂前的积雪增长。另一次是 2018 年 1 月 14 日 Gruvefjellet 事件，强降水时气温为正、测点雪深下降，作者据此判断为雨，表 1 将触发因素列为温度（雨）。6 是事件数，每次可有多处坠落。该观测没有给屋檐的通用断裂跨度。

## 9. 度日因子融雪与融冰

Hock (2003)，见 [p.105 式 (1)、pp.106–107 表 1 及表注](https://repository.geologyscience.ru/server/api/core/bitstreams/51f0ff99-360e-4d05-a77d-e2efeadeceb6/content#page=2)，[DOI](https://doi.org/10.1016/S0022-1694%2803%2900257-9)。

$\sum_{i=1}^{n}M=\mathrm{DDF}\sum_{i=1}^{n}T^+\Delta t$。

$M$ 是融化量（mm），$T^+$ 是正气温（°C），$\Delta t$ 用 d，$\mathrm{DDF}$ 用 mm d⁻¹ °C⁻¹。按日累计时，表中每个数表示每一正度日的融水毫米数。[Zemp 等 (2010)，p.349 式 (3)](https://tc.copernicus.org/articles/4/345/2010/tc-4-345-2010.pdf#page=5) 用同式，明确给出 $M$ 的单位为 mm 水当量。

| Hock 表 1 中的地点或时段 | 雪（mm d⁻¹ °C⁻¹） | 裸冰（mm d⁻¹ °C⁻¹） |
|---|---|---|
| 美国 3 个流域，多个雪季 | 2.7–4.9 | — |
| 芬兰 12 站，1959–1978 | 2.8–4.9 | — |
| 挪威 Hellstugubreen，1961–1990 | 3.5 | 5.5 |
| 挪威 Alfotbreen，1961–1990 | 4.5 | 6.0 |
| 冰岛 Satujökull，1987–1992 | 5.6 | 7.7 |
| 喜马拉雅 Glacier AX010，1978 年 6–8 月，4956 m | 7.3 | 8.1 |
| 同冰川、同期，5072 m | 8.7 | 8.8 |

**按表 1 两列逐项核对的全距**　雪 **2.5–11.6**，裸冰 **5.4–20.0** mm d⁻¹ °C⁻¹。雪列两端为 Gooseberry Creek 和 Glacier AX010 的 5245 m 点，冰列两端为 Storglaciären 的 1250 m 点和 GIMEX 剖面 1028 m 点。表注 b 说明部分条目的表面类型未注明，可能有部分积雪。上表挪威、冰岛三行为用实测净平衡求得的最佳拟合值。Glacier AX010 两行的雪、冰分别平均了 47 与 45 d、11 与 81 d。p.105 指出资料可短至几日、长至数年，不能把全距当成统一的典型区间。

## 10. 冰柱的形状、生长和间距

### 10.1 理想滴水冰柱

Short、Baygents & Goldstein (2006)，见 [pp.083101-2–3，图 2、式 (4)、(7)–(10)](https://www.damtp.cam.ac.uk/user/gold/pdfs/icicles.pdf#page=2)。模型假定静止环境中的自然对流，水沿表面形成薄膜，冰柱以形状不变的方式向下生长。$r$ 是半径，$z$ 为沿轴向上的高度。原文称用同一长度 $a$ 缩放 $r,z$，按这一定义记为 $\rho=r/a$、$\zeta=z/a$。

$\ell\equiv\left(\frac{\nu_a^2}{g\beta\Delta T}\right)^{1/3},\qquad v_c\equiv\frac{\kappa_a\Delta T}{LC\ell},\qquad a=\ell\left(\frac{v_c}{v_t}\right)^4$。

$\nu_a$ 是空气运动黏度（文中约 0.13 cm² s⁻¹），$g$ 为重力加速度，$\beta$ 为空气体膨胀系数（约 $3.7\times10^{-3}$ K⁻¹），$\Delta T$ 为表面与远处空气的温差（K）。$\kappa_a$ 是空气热导率，$L$ 是水单位体积的熔化潜热（334 J cm⁻³），$C$ 是与空气普朗特数有关的无量纲常数。$v_c$ 为特征速度，$v_t$ 为尖端生长速度，$\ell,a$ 是长度。式 (7) 的表面法向生长速度为 $v_g=v_c(\ell/z)^{1/4}$。原文在 $\Delta T=10$ K 时给出 $\ell$ 约 0.01–0.1 cm、$v_c$ 约 $10^{-4}$ cm s⁻¹。

$\rho'=\frac{1}{\sqrt{\zeta^{1/2}-1}},\qquad \rho=\frac{4}{3}(\zeta^{1/2}+2)\sqrt{\zeta^{1/2}-1}$。

右式是式 (10) 的完整轮廓。**$\rho\sim\zeta^{3/4}$ 只在 $\zeta$ 大时成立。** p.083101-2 说明，尖端附近与毛细长度相当的几毫米内受悬滴脱落影响，薄膜厚度律失效。

### 10.2 伸长与增粗

Makkonen (1988)，见 [pp.68–69，图 5–6 及对照实验说明](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/E24F016F722BF87ECBE54C994EFCFF60/S0022143000009072a.pdf/div-class-title-a-model-of-icicle-growth-div.pdf#page=5)。静风冷室，气温 −20.3 至 −4.9 °C，供水 4–30 mg s⁻¹。图 5 横轴是 Maeno 与 Takahashi 的实测伸长速度，纵轴是模型预测，横轴各点约 **3–22 cm h⁻¹**（读图）。图 6 比较增粗速度。

Maeno 等 (1994)，见 [p.321 表 1](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/1F84F9F7191A2B3228E1EDBE907A7F30/S0022143000007401a.pdf/growth-rates-of-icicles.pdf#page=3)。下列为表中风速 0 m s⁻¹ 的实测行，最后一列是水滴**半径**。

| 试次 | 气温（°C） | 供水（mg s⁻¹） | 伸长（cm h⁻¹） | 直径增长（cm h⁻¹） | 滴频（s⁻¹） | $r$（mm） |
|---|---|---|---|---|---|---|
| 8403 | −4.9 | 13 | 3.3 | 0.38 | 0.22 | 2.54 |
| 8404 | −10.4 | 4 | 12.5 | 0.38 | 0.071 | 2.37 |
| 8411 | −15.4 | 28.6 | 6.4 | 0.63 | 0.34 | 2.72 |
| 8412 | −20 | 8.4 | 22.4 | 0.95 | 0.11 | 2.33 |

### 10.3 悬垂水膜的间距

Brun 等 (2015)，见 [论文预印本 pp.2–3，式 (5) 及下段](https://arxiv.org/pdf/1503.02345#page=2)。水平平板下的黏性薄液膜受重力和表面张力共同作用。Rayleigh–Taylor 不稳定性在线性分析中增长最快的模态给出相邻液滴的间距

$\lambda_{\alpha=\pi/2}=2\pi\sqrt{2}\,\ell_c,\qquad \ell_c=\sqrt{\frac{\gamma}{\rho g}}$。

$\alpha$ 从竖直方向量起，$\alpha=\pi/2$ 对应水平板。$\ell_c$ 为毛细长度，$\gamma$ 为液膜表面张力，$\rho$ 为液体密度，$g$ 为重力加速度。$\lambda$ 和 $\ell_c$ 都是长度。

- de Bruyn (1997)，见 [p.225 原刊摘要](https://www.sciencedirect.com/science/article/abs/pii/S0165232X97000025)。作者提出，冻雨中固体下方薄水膜的不稳定波长决定周期性冰柱间距，**0 °C 水为 2.47 cm**。数值取自摘要，波长公式见上引 Brun 等。
- Makkonen & Fujii (1993)，见 [p.317，作者单位所载摘要](https://cris.vtt.fi/en/publications/spacing-of-icicles/)。中等风速的风洞试验中，垂直于风向的细长水平物体上报告的冰柱间距为 **2 cm**。摘要未列风速上下限。

## 11. 悬滴脱落与雪面凹坑

### 11.1 从管口和冰柱滴落的水

Tate (1864)，见 [Biodiversity Heritage Library 收录的卷册原文 OCR，pp.176–178，表 I](https://bhl-open-data.s3.us-east-2.amazonaws.com/ocr/item-121147/item-121147.txt)，[原刊 DOI](https://doi.org/10.1080/14786446408643645)。竖直薄刃口管缓慢滴水，相邻两滴至少相隔 40 s，收集 5–10 滴称量。其他条件相同，滴重正比于管径。表 I 的恒温水试验给出 $w=5.5D$，$D$ 用英寸，$w$ 用格令（grain）。表题写 50°，p.179 的温度实验标明华氏。p.178 指出，管径超过 0.7 英寸后已不能形成规则的单滴。

Šklubalová & Zatloukal (2007)，见 [pp.750–752，式 (4)–(6)、(8)、表 2，p.755 测量说明](https://storage.imrpress.com/IMR/pharmazie/application/62_10_S750_755.pdf)。这是该文所用的 Tate 力平衡和 Harkins–Brown 修正。

$F=Mg=2\pi r\sigma,\qquad M=\frac{2\pi r\sigma}{g},\qquad F_{\mathrm{HB}}=\frac{m}{M}=\frac{mg}{2\pi r\sigma}$。

$r$ 为管口半径，$\sigma$ 为表面张力，$M$ 为理论最大滴质量，$m$ 为实际脱落的滴质量，$F_{\mathrm{HB}}$ 无量纲。原文取 $g=9.80665$ m s⁻²。式 (8) 按有效口径 $d$（mm）、$m$（mg）、$\sigma$（mN m⁻¹）给出 $F_{\mathrm{HB}}=3.12\,m/(d\sigma)$。竖直 Traube 滴重计 $d=5.14$ mm，20 °C 蒸馏水行 $\sigma=72.75$ mN m⁻¹，$M=119.79$ mg、$m=74.36$ mg，$F_{\mathrm{HB}}=0.62$。

**冰柱滴水另有实测式。** Maeno 等 (1994)，见 [pp.320–321，图 3、式 (1)–(2)、表 1](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/1F84F9F7191A2B3228E1EDBE907A7F30/S0022143000007401a.pdf/growth-rates-of-icicles.pdf#page=2)。$r=0.0098W+2.33$，$f=0.0166W+0.0281$。这里 $r$ 为滴落水滴半径（mm），$W$ 为供水率（mg s⁻¹），$f$ 为滴频（s⁻¹）。图 3 标注 −4 至 −21 °C。p.320 报告平均水滴半径 **2.44 mm**。表中列出水滴半径和滴频的 8401–8414 试次均为静风，供水 4–30 mg s⁻¹。管口公式里的 $r$ 和这里的 $r$ 指不同的量。

### 11.2 水滴落进雪里

**单滴落雪后的坑径、坑深实测未见原文。** 另有持续降水形成雪窝的实验。島田等 (2017)，见 [《雪氷》pp.539、541–542，表 1、图 3](https://www.jstage.jst.go.jp/article/seppyo/79/6/79_539/_pdf/-char/ja#page=3)。含高密度夹层的人工积雪，试验 1 初始总厚 17 cm、降水强度设为 5 mm h⁻¹，逐帧回看认定 96 min 时开始凹陷，至此实测累计降水 4.9 mm，218 min 时有 3 处凹陷。作者讨论的是入渗、局部下渗与雪层变质。

## 12. 风吹雪起动

**摩擦风速。** Schmidt (1980)，见 [pp.454、456，式 (7) 前的定义](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/56EDB95E91DA5BA77609D0B691EFAF40/S0022143000010972a.pdf/threshold_windspeeds_and_elastic_impact_in_snow_transport.pdf#page=2)，区分气流直接带动与跃移粒子撞击维持输运两种阈值。摩擦风速阈值 $U_{*t}=(\tau_c/\rho_a)^{1/2}$，$\tau_c$ 为临界剪应力，$\rho_a$ 为空气密度。该页的颗粒受力推导先讨论砂土。

Pomeroy、Gray & Landine (1993)，见 [pp.167–168，跨页段落](https://research-groups.usask.ca/hydrology/documents/pubs/papers/pomeroy_et_al_1993.pdf#page=3)。其模型把 $u_t^*$ 定义为输运终止或起动时的摩擦风速。该文所列的典型范围也见 [Li & Pomeroy (1997) p.206](https://research-groups.usask.ca/hydrology/documents/pubs/papers/li_pomeroy_1997.pdf#page=2)。

| 雪况 | $u_t^*$（m s⁻¹） |
|---|---|
| 新鲜、松散的干雪，或降雪期间的输运 | 0.15–0.25 |
| 较老、风硬化、密实或湿的雪 | 0.25–1.0 |

**10 m 高处风速。** Li & Pomeroy (1997)，见 [pp.208–212，表 1、式 (3)、图 3–6](https://research-groups.usask.ca/hydrology/documents/pubs/papers/li_pomeroy_1997.pdf#page=4)。加拿大西部草原 16 站，1970/71 至 1975/76 六个冬季，以首次观测到输雪的当小时和前一小时的平均值近似阈值。干雪事件的气温约 −40 至 0 °C，低于 −30 °C 的样本较少。

$U_t(10)=a+bT+cT^2$。

$U_t(10)$ 为 10 m 高度的临界风速（m s⁻¹），$T$ 为 2 m 高气温（°C）。p.211 给出 $a=9.43$ m s⁻¹，$b=0.18$ m °C⁻¹ s⁻¹，$c=0.0033$ m °C⁻² s⁻¹，估计标准误 1.97 m s⁻¹。p.212 图 6 附近报告新雪、老雪平均阈值分别为 7.5、8.0 m s⁻¹。此式限干雪，结果不能当作上表的摩擦风速。

## 13. 近地气温的日变化

**观测时刻。** Parton & Logan (1981)，见 [pp.206–209、图 1 附近的原文转载](https://paperzz.com/doc/9415856/a-model-for-diurnal-variation-in-soil-and-air)，[原刊 DOI](https://doi.org/10.1016/0002-1571%2881%2990105-9)。美国科罗拉多 Pawnee 短草草原 1977 年逐时观测。作者描述的年平均最低气温时刻通常比日出早 2–3 h，但日出时和最低时气温仅相差约 1 °C。土壤表面最高温在正午，**离地 150 cm 气温最高在 13:15**。这是图 1 的观测说明，与表 I 拟合的滞后参数分列。

Applequist 等 (2012)，见 [p.1640 图 3 及正文](https://journals.ametsoc.org/view/journals/bams/93/11/bams-d-11-00173.1.pdf#page=4)。美国 Albuquerque 1981–2010 年逐时气候平均值，取每月 14、28 日。最低温在早晨，暖季随日出提前。图示各日的最高逐时平均温度都在**当地标准时 15:00** 达到或并列达到。上述时间各有站点和统计口径。

**白昼正弦、夜间指数。** Parton & Logan 的[转载文本 pp.206–207、210 表 I、215 附录 TEMP](https://paperzz.com/doc/9415856/a-model-for-diurnal-variation-in-soil-and-air)中，式 (1) 的分式排版残缺。附录白昼段的正弦自变量写作 `(3.14*BBD)/(ADY+2*A)`，夜间段使用指数衰减。下列两式按 Reicosky 等 (1989) [pp.197–198，Method 4 的 (a)、(b)](https://www.ars.usda.gov/ARSUserFiles/50600000/Products-Reprints/1989/459.pdf#page=5) 印刷版转录，该文明确注明为 Parton & Logan 的 TEMP 方法。

- 从最低温到日落，$T(H)=(T_{\mathrm{MAX}}-T_{\mathrm{MIN}})\sin\left(\frac{\pi m}{y+2a}\right)+T_{\mathrm{MIN}}$。
- 日落后到下一次最低温，$T(H)=T_{\mathrm{MIN}}+(T_{\mathrm{SUNSET}}-T_{\mathrm{MIN}})\exp\left(-\frac{bn}{z}\right)$。

$H$ 为所求时刻（h），温度用 °C。$T_{\mathrm{MAX}}$、$T_{\mathrm{MIN}}$、$T_{\mathrm{SUNSET}}$ 分别为最高、最低和日落时温度。$y,z$ 为昼长、夜长（h），白昼段 $m$ 自最低温时刻算至所求时刻，夜间段 $n$ 自日落算起（h）。$a$ 为最高温相对正午的滞后（h），$b$ 为无量纲夜间降温系数，$c$ 为最低温相对日出的滞后（h），用于划分两段。模型假定最高温在日落前，最低温在日出前后数小时内。

| Parton & Logan p.210，年参数 | $a$（h） | $b$ | $c$（h） |
|---|---|---|---|
| 表 I，Pawnee 离地 150 cm | 1.86 | 2.20 | −0.17 |
| 表 I，Pawnee 离地 10 cm | 1.52 | 2.00 | −0.18 |
| 表 I 下方正文，Denver 1950–1954 年气温 | 1.80 | 2.20 | 0.88 |

## 14. 雪面上的表面霜

Hachikubo、Fukuzawa & Akitaya (1994)，见 [pp.133–136，表 1、图 2–4](https://arc.lib.montana.edu/snow-science/objects/issw-1994-132-137.pdf#page=2)。北海道北部天盐试验林山脊，1994 年 1–3 月。风速、气温和湿度测于雪面以上 10 cm 与 1 m，雪面水汽凝结量每 30 min 测一次。

- **条件**　图 2 以雪面上方 10 cm 处的风速作横轴，按该高度与雪面的水汽压差 $\Delta P$（Pa）分组。$\Delta P<0$ 时发生蒸发，表面霜不生长。作者认为 **1–2 m s⁻¹** 的轻风有利，静风时水汽输送弱，风过强会使雪面获得显热，减小水汽压梯度。
- **实测量**　p.133 报告观测期最大凝结量约 **30 min 内 10 g m⁻²**。p.135 记载 3 月 1–2 日整夜晴朗，霜晶长至 **5 mm 高**。两数分别是观测期的质量通量极值和一次晴夜的晶高。

Hachikubo (2000)，见 [pp.128–131，图 1–3、式 (1)–(4)](https://arc.lib.montana.edu/snow-science/objects/issw-2000-128-134.pdf#page=3)。研究者选择晴朗、潮湿的夜间观测。向下为正的水汽通量 $E=C_e\rho u_z(q_z-q_s)$，单位 kg m⁻² s⁻¹。$\rho$ 是空气密度（kg m⁻³），$u_z$ 是高度 $z$ 处的风速（m s⁻¹），$q_z,q_s$ 分别为该高度和雪面的比湿。1 m 高度的水汽交换系数 $C_e$ 平均为 $2.4\times10^{-3}$。

1994 年 12 月 27–28 日，从 18:00 至次日 06:00 逐小时拍摄，表面霜长至 3 mm。原文用 $S=\int_0^t E\,\mathrm{d}t$ 表示累计水汽沉积量（kg m⁻²），$t$ 用 s。晶体长轴 $d$（mm）与 $S$ 的回归为 $d=23S$。作者指出各时刻的标准差较大。

**晴夜也有不结霜的记录。** Lang 等 (1984)，见 [p.188 摘要、p.193 讨论](https://arc.lib.montana.edu/snow-science/objects/ISSW-1984-188-195.pdf#page=6)。蒙大拿 Big Sky 两个冬季的观测中，夜间晴空辐射冷却、近雪面温度梯度超过 200 °C m⁻¹ 时，雪面也不一定出现水汽凝结。

## 15. 没查到原文的

- **第 1、5 项**　排除全部微湿试件后另拟的抗拉幂律、雪粒间黏结最强的统一含水量，均未见原文。
- **第 6 项**　同一测法下仅针对天然新雪的内聚力和内摩擦角成对范围未见原文。教材写的是重度 $\gamma$ 和 $K_a$，将 $\rho g$ 与正切项写在同一条高度公式里的教材原页未见原文。
- **第 7 项**　同一次推松散新雪试验中，连续量出刀前密度增长和首次成块断裂对应的应力或位移，未见原文。
- **第 10、11 项**　de Bruyn (1997) 的正文推导、Harkins & Brown (1919) 原始修正表未见原文。单颗水滴落入雪面所留坑径、深度及其与滴径或落高的定量关系，未见原文。
- **第 13 项**　Parton & Logan (1981) p.206 式 (1) 的清晰原刊版面未见原文。第 13 节分别标明了所见转载、附录和另篇论文的印刷公式。
