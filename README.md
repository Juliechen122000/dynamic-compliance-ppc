# A′ 提交包：术中动态肺顺应性 × PPC

Reproducibility package for: *Intraoperative dynamic compliance and postoperative pulmonary complications in cardiac and thoracic surgery: a retrospective cohort study* (hypothesis-generating).

## 目录内容

| 文件 | 用途 |
|---|---|
| `Aprime_analysis.R` | 主分析脚本（base R，零依赖）：8 参数 logistic + cluster-robust SE + 缺失四情景 |
| `expected_output.txt` | 期望输出（Python IRLS 交叉验证基准，投稿前核对用） |
| `data_dictionary.md` | 字段定义、暴露/结局/协变量口径 |
| `disclosure_note.md` | post-hoc 修订披露（中英双版）+ pilot 数字表 |

## 重要声明（先看）

1. **已双实现验证**：`Aprime_analysis.R` 在本机 **R 4.6.0** 实跑通过（`R_output.txt`），数字与 Python 标准库 IRLS 用同一套 9×9 设计矩阵的独立实现（`q_a1_adjusted.txt`）**逐项精确吻合**。换环境重跑 `Rscript Aprime_analysis.R` 与 `expected_output.txt` 核对即可（aOR 允许 ±0.002）。本机 R 路径：`C:\Program Files\R\R-4.6.0\bin\Rscript.exe`（不在 PATH，需全路径调用）。
2. **数据不随包分发**：`Aprime_main_dataset.csv` 含个体级手术记录，受 INSPIRE 数据使用协议约束，**不得上传 GitHub / Zenodo**，无论是否去标识。本包只放脚本与文档。
3. **不注册**：观察性研究非 ICMJE 强制注册；诚信披露落在 `disclosure_note.md` 与稿件 Methods 首段，时间戳用 GitHub commit + Zenodo DOI 留痕。

## 复现步骤（投稿环境）

```bash
# 1. 把 Aprime_main_dataset.csv 放到本目录或其父目录（从数据持有方按协议获取）
# 2. 运行分析（脚本自动探测两处数据位置）
Rscript Aprime_analysis.R
# 3. 与 expected_output.txt 逐项核对
# 4. 若一致，把输出贴入稿件 Results；若不一致，按 expected_output.txt 末尾四类问题排查
```

> 本机示例：`"/c/Program Files/R/R-4.6.0/bin/Rscript.exe" Aprime_analysis.R`

**R 输出中的 `glm.fit: fitted probabilities numerically 0 or 1 occurred` 警告**：来自截尾变量（bmi/anes_duration）的个别极端拟合值，两个实现（R glm / Python IRLS）给出**完全相同的系数**，不影响 aOR 与结论；但投稿时应在 Methods 说明该警告及处理方式（本脚本未做额外正则化）。

## GitHub → Zenodo 归档步骤

1. 新建**公开** GitHub 仓库（Zenodo 自动归档需公开仓库），上传本目录 6 个文件：R 脚本、README、R 实跑日志、数据字典、披露说明、期望输出（**不要**上传 CSV）
2. 提交时 commit message 写明：`post-hoc amendment: phenotype -> continuous Cdyn`
3. Settings → Releases → 打 tag `v1.0`
4. Zenodo → 关联 GitHub 账号 → 打开该仓库归档开关 → 每次 release 自动冻结并给 DataCite DOI
5. 把 DOI 填入稿件 availability statement：

> **Data availability.** Individual participant data from the INSPIRE registry (Seoul National University Hospital) are not publicly available owing to the institutional data use agreement. Qualified researchers may apply to the data holder for access. Aggregated summary statistics are available from the corresponding author on reasonable request.
>
> **Code availability.** The SQL extraction script, R analysis script, data dictionary, and post-hoc amendment note are archived at [GitHub URL] and frozen in Zenodo at [DOI].

*注：availability 声明中数据使用协议的具体措辞需按你实际签署的 INSPIRE DUA 原文核对（待确认）。*

## 关键数字速查

- 导出 5,982 台 / 165 事件；完整病例 **5,796 / 160**（ASA 缺失 151、BMI 缺失 40，去重删 186）
- 主效应 aOR **0.737 (0.607–0.895)**，cluster-robust 0.581–0.934
- `<30` 二分类 aOR **1.753 (1.178–2.609)**，法国 1.30 在 CI 内
- E-value：点估计 2.054 / CI 近零端 1.480
- 切 D 两条件均未触发 → A′ 保留
