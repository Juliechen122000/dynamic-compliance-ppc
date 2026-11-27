# Post-hoc 修订披露（Methods 首段用）

## English (for manuscript)

> **Post-hoc analysis plan amendment.** The analysis was originally designed with a three-category intraoperative Cdyn trajectory phenotype (persistently low / declining / stable) as the primary exposure. In a pilot feasibility assessment conducted before analysis lock, we found this phenotype to be threshold-sensitive: agreement between two independent exposure definitions (derived Cdyn from binned inputs vs the 15-level binned cpat variable) was 81.2% (Cohen's κ = 0.692), with only 57.5% agreement for the declining subphenotype. More importantly, the two definitions yielded mutually inconsistent crude odds ratios for P1 versus P3 (1.287, 95% CI 1.132–1.465 vs 1.736, 95% CI 1.481–2.029; non-overlapping CIs), indicating that phenotype classification was driven by measurement resolution rather than a stable physiological subtype. In contrast, the continuous values of the two exposure definitions were highly correlated (Pearson r = 0.912; Spearman ρ = 0.939; Bland–Altman mean difference −0.37 mL/cmH₂O). We therefore revised the primary exposure from the three-category phenotype to continuous Cdyn and demoted the phenotype to descriptive analyses. This revision was based on an assessment of exposure reliability — including the divergence in crude effect estimates between definitions, which itself is evidence of misclassification rather than a basis for selecting a more favourable result — and was not based on which definition showed a stronger association with PPC. Effect estimates for the continuous exposure (crude and adjusted) were calculated after the decision to use the continuous scale had been made. The analysis dataset was locked after this revision. This study is hypothesis-generating.

## 中文（核对用，不投稿）

本分析原计划以三分类轨迹表型为主要暴露。锁定分析前的 pilot 发现该表型阈值敏感：两套独立定义一致率 81.2%（κ=0.692），P2 亚类仅 57.5%；两套定义给出的 P1 vs P3 粗 OR 相互矛盾（1.287 vs 1.736，CI 不重叠），说明表型分类反映测量分辨率而非稳定生理亚型。相反，两套定义的连续值高度相关（r=0.912，Spearman 0.939，Bland–Altman 差 −0.37）。据此将主要暴露改为连续 Cdyn，三表型降为描述。此修订基于暴露信度评估（含粗效应量分歧作为错分证据），并非依据哪套定义与 PPC 关联更强；连续暴露的效应估计在决定改用连续尺度之后才计算。数据集在该修订后锁定。本研究为假设生成性研究。

## Pilot 数字表（Supplement 用）

| 项目 | derived | cpat |
|---|---:|---:|
| 可分型手术 | 5,982 | 4,119 |
| 事件 | 165 | 78 |
| 表型内部稳定性（bootstrap 1000 次） | 87.1% | 88.3% |
| 跨定义一致率 | 81.2%（κ=0.692） | — |
| P2 亚类跨定义一致率 | 57.5% | — |
| P1 vs P3 粗 OR | 1.287 (1.132–1.465) | 1.736 (1.481–2.029) |
| 连续值相关（台均值） | Pearson r=0.912 / Spearman 0.939 / Bland–Altman −0.37 (SD 4.93) | |

## 措辞红线

- 不要写 "we did not use outcome data" / "未使用结局关联结果"——bootstrap 失败判据本身就含粗 OR 不一致，假。
- 必须留 "并非依据哪套定义与 PPC 关联更强"——区分信度修订 vs 结果挑选。
- 必须留 "连续暴露效应估计在决定之后才计算"——事实（用户拍板后才跑 mdor_a1.py）。
