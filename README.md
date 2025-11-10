# MannWhitU-WilcoxonStatsR-Python

> Statistical analysis tools for comparing strain data from FIJIDTAcc using R or Python

[![R](https://img.shields.io/badge/R-4.0%2B-blue.svg)](https://www.r-project.org/)
[![Python](https://img.shields.io/badge/Python-3.7%2B-green.svg)](https://www.python.org/)

---

## 📋 Table of Contents

- [Introduction](#introduction)
- [Prerequisites](#prerequisites)
- [Data Preparation](#data-preparation)
- [Choosing the Right Test](#choosing-the-right-test)
- [Mann-Whitney U Test](#mann-whitney-u-test-unpaired)
- [Wilcoxon Signed-Rank Test](#wilcoxon-signed-rank-test-paired)
- [Quick Reference](#quick-reference)
- [Common Workflows](#common-workflows)
- [Troubleshooting](#troubleshooting)
- [Summary](#summary)

---

## 🎯 Introduction

This manual guides you through using statistical analysis tools to compare strain data from **FIJIDTAcc** (FIJI Derivative Threshold Analysis for centered circles). 

### What You'll Learn:
- ✅ Organize your data from FIJIDTAcc results
- ✅ Run **Mann-Whitney U tests** (unpaired comparisons) in R or Python
- ✅ Run **Wilcoxon signed-rank tests** (paired comparisons) in R or Python
- ✅ Interpret and visualize your results

> **Important:** Both R and Python can perform both types of statistical tests. Choose the language you're most comfortable with!

---

## 🛠️ Prerequisites

### For R Analysis

- **R** (version 4.0 or higher recommended)
- **RStudio** (recommended but optional)
- **Required packages:** `tidyverse`, `readxl`, `broom`

```r
install.packages(c("tidyverse", "readxl", "broom"))
```

### For Python Analysis

- **Python** (version 3.7 or higher)
- **Required packages:** `numpy`, `scipy`, `pandas`, `matplotlib`
- **Code editor:** Jupyter Notebook, VS Code, or any Python IDE

```bash
pip install numpy scipy pandas matplotlib
```

---

## 📊 Data Preparation

### Step 1: Export FIJIDTAcc Results

After running FIJIDTAcc, you'll have a results table with:

| Column | Description |
|--------|-------------|
| **Label** | Image filename |
| **Mark** | EB number |
| **Quality** | G (good), B (bad), or S (saturated) |
| **Area** | EB area in microns |
| **Mean** | Mean pixel intensity |

### Step 2: Organize Data by Strain

Create an Excel workbook with your strain data organized in one of two ways:

#### Option A: Single sheet with multiple columns

```
| SB210  | N2KO   | Twi7   | Twi8   |
|--------|--------|--------|--------|
| 4.968  | 5.856  | 3.458  | 6.653  |
| 3.458  | 3.947  | 5.52   | 4.299  |
| ...    | ...    | ...    | ...    |
```

#### Option B: Multiple sheets (one per strain)

- Sheet1: SB210 data in column A
- Sheet2: N2KO data in column A
- Sheet3: Twi7 data in column A

> ⚠️ **Important:** Only include "Good" quality EBs (Quality = "G") in your analysis.

---

## 🎲 Choosing the Right Test

### Mann-Whitney U Test (Unpaired Comparisons)

**Use when comparing independent groups:**

- ✓ Comparing different strains measured separately
- ✓ Example: EB sizes in strain A vs. strain B
- ✓ Example: Control cells vs. mutant cells
- ✓ Data is **unpaired** (no one-to-one correspondence)
- ✓ **Sample sizes can differ** between groups

### Wilcoxon Signed-Rank Test (Paired Comparisons)

**Use when comparing paired samples:**

- ✓ Same subjects measured at two time points
- ✓ Example: Same cells before/after treatment
- ✓ Example: Matched pairs (siblings, identical conditions)
- ✓ Data is **paired** (each point corresponds one-to-one)
- ✓ **Sample sizes must be equal** between groups

---

## 📈 Mann-Whitney U Test (Unpaired)

### Option A: Using R

#### 1️⃣ Set Up Your Environment

Open RStudio or VS Code with R extension and create a new R script.

#### 2️⃣ Configure the Analysis

```r
# === USER CONFIGURATION ===
setwd("C:/Users/YourName/Documents/YourProject")
file_path <- 'YourDataFile.xlsx'

baseline_strain <- "SB210"  # Your control group
alpha <- 0.05

strain_metadata <- tribble(
  ~strain_name, ~sheet_name, ~cell_range,
  "SB210",    "Sheet1",    "A2:A150",
  "N2KO",     "Sheet1",    "B2:B145",
  "Twi7",     "Sheet1",    "C2:C132"
)
```

#### 3️⃣ Run the Script

- **RStudio:** `Ctrl + Alt + R`
- **VS Code:** Run in R terminal

#### 4️⃣ Interpret Results

```
--- Running Mann-Whitney U Tests (comparing all to 'SB210') ---

  comparison_strain  statistic  p.value  conclusion                      
1 N2KO                  12345    0.023   Statistically Significant      
2 Twi7                   8901    0.456   NOT Statistically Significant  
```

---

### Option B: Using Python

#### 1️⃣ Create Python Script

```python
import numpy as np
import pandas as pd
from scipy.stats import mannwhitneyu
import matplotlib.pyplot as plt

# === 1. CONFIGURATION ===
baseline_strain = 'SB210'  # Your control group
alpha = 0.05

# === 2. DATA STORE ===
# Note: Sample sizes can be different for Mann-Whitney U test
all_strain_data = {
    'SB210': [4.968, 3.458, 5.52, 3.603, 2.499, 3.806, 5.637, 7.206, 7.816, 2.935],
    'N2KO': [5.856, 3.947, 6.653, 4.299, 3.198, 3.935, 5.517, 10.377, 8.796],
    'Twi7': [3.5, 4.2, 5.1, 6.3, 4.8, 5.5, 6.1],
    'Twi8': [4.1, 5.3, 6.2, 5.8, 4.9, 6.7, 5.4, 6.0],
}

# === 3. ANALYSIS ===
print(f"--- Running Mann-Whitney U Tests (comparing all to '{baseline_strain}') ---")
print(f"Significance level: {alpha}\n")

baseline_data = all_strain_data[baseline_strain]
results = []

for strain_name, strain_data in all_strain_data.items():
    if strain_name == baseline_strain:
        continue
    
    # Perform Mann-Whitney U test
    statistic, p_value = mannwhitneyu(baseline_data, strain_data, alternative='two-sided')
    
    # Determine significance
    conclusion = "Statistically Significant" if p_value < alpha else "NOT Statistically Significant"
    
    results.append({
        'Comparison': f'{baseline_strain} vs {strain_name}',
        'Strain': strain_name,
        'U-statistic': statistic,
        'P-value': p_value,
        'Conclusion': conclusion
    })
    
    print(f"{strain_name}:")
    print(f"  U-statistic: {statistic:.3f}")
    print(f"  P-value: {p_value:.5f}")
    print(f"  {conclusion}\n")

results_df = pd.DataFrame(results)
print("\n=== Summary Table ===")
print(results_df.to_string(index=False))

# === 4. VISUALIZATION ===
plot_data = []
plot_labels = []

plot_data.append(all_strain_data[baseline_strain])
plot_labels.append(baseline_strain + ' (baseline)')

for strain_name in all_strain_data.keys():
    if strain_name != baseline_strain:
        plot_data.append(all_strain_data[strain_name])
        plot_labels.append(strain_name)

fig, ax = plt.subplots(figsize=(10, 6))
bp = ax.boxplot(plot_data, labels=plot_labels, patch_artist=True)

bp['boxes'][0].set_facecolor('#00BFC4')
for i in range(1, len(bp['boxes'])):
    bp['boxes'][i].set_facecolor('lightgray')

for i, data in enumerate(plot_data, 1):
    y = data
    x = np.random.normal(i, 0.04, size=len(y))
    ax.plot(x, y, 'o', alpha=0.3, color='black', markersize=4)

ax.set_ylabel('Value', fontsize=12)
ax.set_xlabel('Strain', fontsize=12)
ax.set_title(f'Distribution of Values by Strain\n(All groups compared to {baseline_strain})', 
             fontsize=14, fontweight='bold')
ax.grid(axis='y', alpha=0.3)
plt.xticks(rotation=45, ha='right')
plt.tight_layout()
plt.show()

# Save results
results_df.to_csv('mann_whitney_results.csv', index=False)
print("\nResults saved to 'mann_whitney_results.csv'")
```

#### 2️⃣ Run the Script

- **Jupyter:** Paste into cell, press `Shift + Enter`
- **VS Code:** Press `F5` or right-click → "Run Python File"
- **Terminal:** `python mann_whitney_analysis.py`

---

## 🔄 Wilcoxon Signed-Rank Test (Paired)

### Option A: Using Python

#### 1️⃣ Configure Your Paired Data

```python
import numpy as np
from scipy.stats import wilcoxon

# === CONFIGURATION ===
group1_name = 'Before_Treatment'
group2_name = 'After_Treatment'
alpha = 0.05

# === DATA STORE ===
# CRITICAL: Both lists must have the same length!
all_paired_data = {
    'Before_Treatment': [4.968, 3.458, 5.52, 3.603, 2.499],
    'After_Treatment':  [5.856, 3.947, 6.653, 4.299, 3.198],
}

# === ANALYSIS ===
print(f"--- Running Wilcoxon Signed-Rank Test for Paired Samples ---")
print(f"Comparing: '{group1_name}' vs. '{group2_name}' (alpha = {alpha})\n")

group1_data = all_paired_data[group1_name]
group2_data = all_paired_data[group2_name]

# Validation
if len(group1_data) != len(group2_data):
    print(f"!!! ERROR: Paired samples must have the same length.")
    print(f"'{group1_name}' has {len(group1_data)} samples.")
    print(f"'{group2_name}' has {len(group2_data)} samples.")
else:
    statistic, p_value = wilcoxon(group1_data, group2_data)
    
    print(f"Wilcoxon signed-rank test statistic: {statistic:.3f}")
    print(f"P-value: {p_value:.5f}")
    
    if p_value < alpha:
        print(f"\nConclusion: The difference is statistically significant.")
    else:
        print(f"\nConclusion: There is NOT a statistically significant difference.")
```

---

### Option B: Using R

#### 1️⃣ Create R Script for Paired Comparisons

```r
# === WILCOXON SIGNED-RANK TEST FOR PAIRED SAMPLES IN R ===

# Load required packages
if (!require(tidyverse)) install.packages("tidyverse")
library(tidyverse)

# === 1. CONFIGURATION ===
group1_name <- "Before_Treatment"
group2_name <- "After_Treatment"
alpha <- 0.05

# === 2. DATA STORE ===
# CRITICAL: Both vectors must have the same length!
paired_data <- list(
  Before_Treatment = c(4.968, 3.458, 5.52, 3.603, 2.499, 3.806, 5.637, 7.206),
  After_Treatment  = c(5.856, 3.947, 6.653, 4.299, 3.198, 3.935, 5.517, 10.377)
)

# === 3. ANALYSIS ===
cat("--- Running Wilcoxon Signed-Rank Test for Paired Samples ---\n")
cat(paste0("Comparing: '", group1_name, "' vs. '", group2_name, "' (alpha = ", alpha, ")\n\n"))

group1_data <- paired_data[[group1_name]]
group2_data <- paired_data[[group2_name]]

# Validation
if (length(group1_data) != length(group2_data)) {
  cat("!!! ERROR: Paired samples must have the same length.\n")
  cat(paste0("'", group1_name, "' has ", length(group1_data), " samples.\n"))
  cat(paste0("'", group2_name, "' has ", length(group2_data), " samples.\n"))
  cat("Please check your data. Aborting test.\n")
} else {
  # Perform Wilcoxon signed-rank test
  test_result <- wilcox.test(group1_data, group2_data, paired = TRUE, alternative = "two.sided")
  
  cat(paste0("Wilcoxon signed-rank test statistic: ", round(test_result$statistic, 3), "\n"))
  cat(paste0("P-value: ", format(test_result$p.value, scientific = FALSE, digits = 5), "\n\n"))
  
  if (test_result$p.value < alpha) {
    cat(paste0("Conclusion: The difference between '", group1_name, "' and '", 
               group2_name, "' is statistically significant.\n"))
  } else {
    cat(paste0("Conclusion: There is NOT a statistically significant difference.\n"))
  }
}

# === 4. VISUALIZATION ===
paired_df <- tibble(
  Sample = rep(1:length(group1_data), 2),
  Group = rep(c(group1_name, group2_name), each = length(group1_data)),
  Value = c(group1_data, group2_data)
) %>%
  mutate(Group = fct_relevel(Group, group1_name))

paired_plot <- ggplot(paired_df, aes(x = Group, y = Value, group = Sample)) +
  geom_line(alpha = 0.3, color = "gray50") +
  geom_point(aes(color = Group), size = 3, alpha = 0.7) +
  scale_color_manual(values = c("#00BFC4", "#F8766D")) +
  labs(
    title = "Paired Comparison of Values",
    subtitle = paste0(group1_name, " vs. ", group2_name),
    x = "Group",
    y = "Value"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "none"
  )

print(paired_plot)

# Optional: Save plot
# ggsave("wilcoxon_paired_plot.png", plot = paired_plot, width = 8, height = 6)
```

#### 2️⃣ Run the Script

- **RStudio:** `Ctrl + Alt + R`
- **VS Code:** Run in R terminal

---

## 📚 Quick Reference

### Test Comparison Table

| Test Type | R Function | Python Function | When to Use | Sample Size |
|-----------|-----------|-----------------|-------------|-------------|
| **Mann-Whitney U** | `wilcox.test(x, y)` | `mannwhitneyu(x, y)` | Independent groups | Can differ |
| **Wilcoxon Signed-Rank** | `wilcox.test(x, y, paired=TRUE)` | `wilcoxon(x, y)` | Paired samples | Must be equal |
| **Multiple comparisons** | `pairwise.wilcox.test()` | Loop with correction | Either | Varies |

### Language Features

| Feature | R | Python |
|---------|---|--------|
| Read Excel | `read_excel()` | `pd.read_excel()` |
| Visualization | `ggplot2` | `matplotlib`/`seaborn` |
| Data manipulation | `tidyverse` | `pandas` |
| Statistical tests | Built-in | `scipy.stats` |

---

## 🔬 Common Workflows

### Workflow 1: Comparing Multiple Strains to Control

**Goal:** Compare 4 mutant strains to wild-type (SB210)

**Choose R or Python based on preference**

**Steps:**
1. Export all strain data to one Excel file
2. Configure strain metadata/data dictionary
3. Set baseline strain
4. Run analysis
5. Review results and save plots

---

### Workflow 2: Before/After Treatment

**Goal:** Compare EB sizes before and after treatment (same cells)

**Use Wilcoxon Signed-Rank Test (paired)**

**Steps:**
1. Ensure paired measurements (same cells tracked)
2. Export data with matching order
3. Configure data with equal sample sizes
4. Run paired test
5. Interpret results

---

### Workflow 3: Mixed Analysis

**Scenario:** Compare strains (unpaired) AND treatment effects within each strain (paired)

**Solution:** Use both types of tests!

1. **First:** Mann-Whitney U to compare strains
2. **Then:** Wilcoxon signed-rank for before/after within each strain

---

## 🔧 Troubleshooting

### Common Issues (Both Languages)

#### ❌ Sample sizes don't match (Wilcoxon)

**Solution:** Check that both groups have exactly the same number of data points

```r
# In R
length(group1) == length(group2)
```

```python
# In Python
len(group1) == len(group2)
```

#### ❌ Not enough data

**Minimum recommended:** n ≥ 20 per group

Both tests work with smaller samples but statistical power is limited.

---

### R-Specific Issues

#### Error: "cannot open file"

```r
# Use forward slashes or double backslashes
setwd("C:/Users/Name/Documents")  # ✓ Correct
setwd("C:\\Users\\Name\\Documents")  # ✓ Correct
```

#### Error: "could not find function"

```r
# Install missing packages
install.packages("tidyverse")
library(tidyverse)
```

---

### Python-Specific Issues

#### Error: "ModuleNotFoundError"

```bash
pip install numpy scipy pandas matplotlib
```

#### Error: "KeyError"

```python
# Check spelling and case-sensitivity
print(list(all_strain_data.keys()))  # See available keys
```

---

## 🎯 Summary

### When to Use R:
- ✅ Reading directly from Excel files
- ✅ Automatic, publication-ready plots
- ✅ All-in-one analysis with multiple comparisons
- ✅ Familiar with R/RStudio ecosystem

### When to Use Python:
- ✅ Integration with other Python workflows
- ✅ More control over data manipulation
- ✅ Working in Jupyter notebooks
- ✅ Familiar with Python/scientific computing

### The Bottom Line:

> **Both languages can do both tests!** Choose based on:
> - Your comfort level with the language
> - Your existing workflow
> - Available tools and environment

---

## 📝 Key Takeaways

1. ✅ **Both R and Python can run both types of statistical tests**
2. ✅ **Mann-Whitney U** is for unpaired/independent groups
3. ✅ **Wilcoxon signed-rank** is for paired/matched samples
4. ✅ Choose your language based on preference and workflow
5. ✅ Both provide equivalent statistical results

> 💡 **Remember:** The statistical test you choose depends on your **experimental design**, not the programming language!

---

## 📖 Additional Resources

- [R Documentation](https://www.r-project.org/other-docs.html)
- [Python SciPy Stats](https://docs.scipy.org/doc/scipy/reference/stats.html)
- [FIJIDTAcc Documentation](https://github.com/yourusername/fijidtacc)
- [Statistical Consulting Resources](https://www.example.com)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

## 📧 Contact

For questions or support, please open an issue or contact [your-email@example.com](mailto:your-email@example.com)

---

<div align="center">
  
**Made with ❤️ for the scientific community**
  
[⬆ Back to Top](#mannwhitu-wilcoxonstatsrpython)

</div>
