# Data dictionary — Aprime_main_dataset.csv

分析单位：一台手术（op）。来源：INSPIRE 1.4，`derived.v_ops_cohort` + `vitals` + `diagnosis`，只读导出。
完整病例 5,796/160（导出 5,982/165，ASA 缺失 151 + BMI 缺失 40，去重删 186）。

## 标识与结局

| 字段 | 类型 | 定义 |
|---|---|---|
| `op_id` | int | 手术唯一标识 |
| `subject_id` | int | 患者标识（用于 cluster-robust SE；394 台重复手术，最多同 subject 17 台） |
| `ppc` | 0/1 | 新发术后肺部并发症：诊断码前 3 位 ∈ {J18,J69,J80,J81,J95,J96}，时间窗 `opend_min+1440` 至 `discharge_min`，术前同码排除 |

## 暴露

| 字段 | 类型 | 定义 |
|---|---|---|
| `cdyn_mean` | numeric | 每台手术的动态肺顺应性均值：逐时间点 `VT/(PIP−PEEP)`，排除 PIP−PEEP≤0，截尾 5–100 mL/cmH₂O，麻醉窗 `anstart_min`–`anend_min` 内取均值 |
| `cdyn_per10` | numeric | `cdyn_mean/10`，**主暴露尺度**（per 10 mL/cmH₂O） |
| `cdyn_lt30` | 0/1 | `cdyn_mean < 30`，次要暴露（法国队列 `<30` 口径） |
| `pheno_desc` | P1/P2/P3 | pilot 三分类轨迹表型，**仅描述不推断**：P1=三段 c1/c2/c3 均<30；P2=c1−c3≥8；P3=其他。P2 跨定义一致率仅 57.5% |
| `n_pts` | int | 该 op 纳入的有效时间点数 |

## 协变量（8 参数模型）

| 字段 | 类型 | 定义 / 建模 |
|---|---|---|
| `age_years` | numeric | 年龄（岁），连续 |
| `asa_num` | int 1–5 | ASA 分级；模型中 `asa34 = (asa_num>=3)`。**缺失 151 台（非随机）** |
| `emergency_flag` | 0/1 | 急诊手术 |
| `surgery_grp` | 0B/02/other | 手术分组（来自 `icd10_pcs`）；参考水平 **other**，生成 2 个哑变量 |
| `anes_duration_min` | numeric | 麻醉时长（分钟），连续 |
| `bmi` | numeric | 体重指数；空值 SQL 层用 `weight_kg/(height_cm/100)^2` 补算，仍缺 40 台 |

## 模型

`glm(ppc ~ cdyn_per10 + age_years + asa34 + emergency_flag + surgery_grp + anes_duration_min + bmi, family=binomial)`
9 列设计矩阵（截距 + 8 参数），EPV 20.6（165/8）。
cluster-robust SE 按 `subject_id`。敏感性：ASA 缺失全归 1–2 / 全归 3–4 / BMI 中位数 26.5 插补。
