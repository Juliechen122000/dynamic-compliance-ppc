# Aprime_analysis.R — A' 主分析（base R，零依赖）
# 题目: Intraoperative dynamic compliance and postoperative pulmonary complications
#       in cardiac and thoracic surgery: a retrospective cohort study
# 主暴露: 连续 derived Cdyn (per 10 mL/cmH2O)
# 次要: <30 二分类（法国口径对话）
# 敏感性: ASA/BMI 缺失四情景 + cluster-robust SE（按 subject_id）
#
# 用法: Rscript Aprime_analysis.R
# 数据不随包分发：自动探测同目录与父目录的 Aprime_main_dataset.csv
# 期望输出见 expected_output.txt（已用本机 R 4.6.0 实跑验证）

options(stringsAsFactors = FALSE)

csv_path <- "Aprime_main_dataset.csv"
if (!file.exists(csv_path)) csv_path <- file.path("..", "Aprime_main_dataset.csv")
if (!file.exists(csv_path)) stop("未找到 Aprime_main_dataset.csv（同目录或父目录）")
cat("data file =", csv_path, "\n")
d0 <- read.csv(csv_path, skip = 1, check.names = FALSE)
cat("loaded rows =", nrow(d0), "\n")

# ---------- 工具函数 ----------
evalue <- function(or) {
  rr <- if (or < 1) 1/or else or
  rr + sqrt(rr * (rr - 1))
}

# cluster-robust sandwich SE（按 subject_id）
vcov_cluster <- function(fit, cl) {
  X <- model.matrix(fit)
  u <- as.vector(residuals(fit, type = "response"))   # y - p
  agg <- rowsum(X * u, group = cl, reorder = FALSE)   # 每组 score 求和
  meat <- crossprod(agg)
  G <- length(unique(cl)); n <- nrow(X); k <- ncol(X)
  corr <- (G/(G-1)) * ((n-1)/(n-k))
  corr * vcov(fit) %*% meat %*% vcov(fit)
}

# 返回无 name 的数值向量 c(or, lo, hi, p, se)
or_ci <- function(fit, term, V = NULL) {
  b <- unname(coef(fit)[term])
  se <- if (is.null(V)) sqrt(vcov(fit)[term, term]) else sqrt(V[term, term])
  se <- unname(se)
  c(exp(b), exp(b-1.96*se), exp(b+1.96*se), 2*pnorm(-abs(b/se)), se)
}

report <- function(d, label, expo = "cdyn_per10") {
  d$asa34 <- as.integer(d$asa_num >= 3)
  d$surgery_grp <- relevel(factor(d$surgery_grp), ref = "other")
  f <- as.formula(sprintf("ppc ~ %s + age_years + asa34 + emergency_flag + surgery_grp + anes_duration_min + bmi", expo))
  fit <- glm(f, data = d, family = binomial)
  V <- vcov_cluster(fit, d$subject_id)
  o  <- or_ci(fit, expo)
  oc <- or_ci(fit, expo, V)
  near <- if (o[1] < 1) o[3] else o[2]
  ec <- if (o[2] < 1 && o[3] > 1) 1 else evalue(near)
  cat("\n=== ", label, " ===\n", sep = "")
  cat("n =", nrow(d), " events =", sum(d$ppc), "\n")
  cat(sprintf("  aOR = %.3f (%.3f-%.3f), p = %.4g\n", o[1], o[2], o[3], o[4]))
  cat(sprintf("  cluster-robust CI = %.3f-%.3f\n", oc[2], oc[3]))
  cat(sprintf("  E-value(point) = %.3f, E-value(CI near-null %.3f) = %.3f\n",
              evalue(o[1]), near, ec))
  invisible(list(fit=fit, or=o[1], lo=o[2], hi=o[3],
                 or_cl_lo=oc[2], or_cl_hi=oc[3], e_point=evalue(o[1]), e_ci=ec))
}

# ---------- 缺失处理（完整病例 + 四情景） ----------
cc_vars <- c("ppc","cdyn_per10","cdyn_lt30","age_years","asa_num",
             "emergency_flag","surgery_grp","anes_duration_min","bmi")

fill_run <- function(asa_fill = NA, bmi_fill = NA, label = "", expo = "cdyn_per10") {
  d <- d0
  if (!is.na(asa_fill)) d$asa_num[is.na(d$asa_num)] <- asa_fill
  if (!is.na(bmi_fill)) d$bmi[is.na(d$bmi)] <- bmi_fill
  d <- d[complete.cases(d[, cc_vars]), ]
  report(d, label, expo)
}

cat("\n########## PRIMARY: continuous Cdyn per 10 ##########\n")
r0 <- fill_run(label = "0 complete-case (ASA/BMI missing dropped)")
r1 <- fill_run(asa_fill = 2, label = "1 ASA missing -> ASA1-2")
r2 <- fill_run(asa_fill = 3, label = "2 ASA missing -> ASA3-4")
r3 <- fill_run(asa_fill = 2, bmi_fill = 26.5, label = "3 ASA1-2 + BMI median 26.5")

cat("\n########## SECONDARY: cdyn <30 binary (French) ##########\n")
s0 <- fill_run(label = "binary <30 complete-case", expo = "cdyn_lt30")
s3 <- fill_run(asa_fill = 2, bmi_fill = 26.5,
               label = "binary <30 ASA1-2 + BMI median", expo = "cdyn_lt30")

cat("\n########## GATE ##########\n")
cat("cut-D requires CI crosses 1 AND E-value>1.5; or selection E-value>2\n")
cat(sprintf("primary aOR=%.3f CI %.3f-%.3f crosses1=%s\n",
            r0$or, r0$lo, r0$hi,
            ifelse(r0$lo < 1 && r0$hi > 1, "YES", "NO")))
cat("French OR 1.30 in binary CI:",
    ifelse(s0$lo <= 1.30 && s0$hi >= 1.30, "YES", "NO"), "\n")
