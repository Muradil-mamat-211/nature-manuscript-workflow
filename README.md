# Nature Manuscript Workflow for Claude Code

这是一个基于 **Claude Code + nature-skills** 的科研论文初稿写作工作流模板。

本项目不是重新编写 `nature-skills`，而是把原始 `nature-skills` 仓库接入到 Claude Code 中，并提供一套可复用的 **manuscript pipeline**。用户只需要提供自己的研究主题、实验事实、原始数据和初步结果，Claude Code 就可以通过多个 subagents 调用对应的 `nature-*` skills，逐步完成论文初稿、图表计划、引用计划、审稿式检查和润色。

---

## 1. 项目目标

本项目解决的问题是：

```text
如何让 Claude Code 调用 nature-skills，
从用户自己的研究材料出发，
生成一个更加可信、可追踪、可迭代的论文初稿。
```

传统方式通常是直接对模型说：

```text
帮我写一篇论文初稿。
```

这种方式的问题是：

- 容易凭空生成结果；
- 容易把还没有证据支持的 claim 写得很确定；
- 图表、引用、结果和正文之间容易脱节；
- 润色之后的文本虽然好看，但科学证据不一定稳定。

因此，本项目把论文写作拆成多个明确阶段：

```text
研究材料
  ↓
claim-evidence map
  ↓
results organization
  ↓
citation planning
  ↓
figure/table planning
  ↓
first draft
  ↓
reviewer audit
  ↓
revision plan
  ↓
polishing
```

核心原则是：

```text
用户提供事实和原始材料；
agent 负责结构化、组织、写作、检查和润色；
所有结果必须回到证据，不允许编造。
```

---

## 2. 与 nature-skills 的关系

本项目依赖原始仓库：

```text
https://github.com/Yuan1z0825/nature-skills
```

原始 `nature-skills` 提供了多个科研写作相关 skills，例如：

- `nature-writing`
- `nature-polishing`
- `nature-citation`
- `nature-academic-search`
- `nature-figure`
- `nature-reviewer`
- `nature-data`
- `nature-response`

本项目的作用是为 Claude Code 提供：

```text
1. subagent wrappers
2. manuscript workflow command
3. writing_workspace 模板
```

其中：

```text
external/nature-skills/
```

用于保存原始 `nature-skills` 仓库。

```text
.claude/agents/
```

用于保存 Claude Code subagent wrappers。每个 wrapper 会指向原始仓库中对应的 `SKILL.md`。

```text
.claude/commands/nature-manuscript.md
```

用于定义完整论文初稿写作流程。

---

## 3. 项目结构

推荐项目结构如下：

```text
skills_demo_manuscripts/
├── CLAUDE.md
├── .gitignore
├── .claude/
│   ├── agents/
│   │   ├── nature-writing.md
│   │   ├── nature-polishing.md
│   │   ├── nature-citation.md
│   │   ├── nature-academic-search.md
│   │   ├── nature-figure.md
│   │   ├── nature-reviewer.md
|   |   ├── nature-response.md
│   │   └── nature-data.md
│   └── commands/
│       └── nature-manuscript.md
├── external/
│   └── nature-skills/
├── writing_workspace/
│   ├── notes.md
│   ├── claims.md
│   ├── results.md
│   ├── figure_plan.md
│   ├── references.md
│   ├── data/
│   │   ├── raw/
│   │   ├── processed/
│   │   └── source_data/
│   ├── figures/
│   ├── drafts/
│   └── outputs/
└── scripts/
    ├── setup_external_nature_skills.ps1
    └── check_setup.ps1
```

---

## 4. 核心文件说明

### 4.1 `.claude/agents/`

这里保存 Claude Code subagent wrapper。

这些文件不是原始 `nature-skills` 的 skill 本体，而是 Claude Code 的入口文件。它们的作用是告诉 Claude Code：

```text
当用户需要执行某类任务时，
先读取 external/nature-skills/skills/<skill-name>/SKILL.md，
并按照原始 skill 的 workflow 工作。
```

例如：

```text
.claude/agents/nature-writing.md
```

会指向：

```text
external/nature-skills/skills/nature-writing/SKILL.md
```

### 4.2 `.claude/commands/nature-manuscript.md`

这是完整论文初稿 pipeline 的总控命令。

当用户在 Claude Code 中输入：

```text
/nature-manuscript
```

Claude Code 会读取：

```text
.claude/commands/nature-manuscript.md
```

然后按照其中定义的流程调用不同的 subagents。

### 4.3 `external/nature-skills/`

这里保存原始 `nature-skills` 仓库。

建议通过 Git submodule 或 clone 的方式接入，而不是只复制单个 `SKILL.md`。原因是很多 `nature-*` skills 不只是一个提示词文件，还可能依赖：

- `references/`
- `static/`
- `assets/`
- `scripts/`
- `_shared/`

### 4.4 `writing_workspace/`

这里是用户自己的论文材料工作区。

用户最开始主要需要提供：

```text
writing_workspace/notes.md
writing_workspace/data/raw/
```

其他文件可以先是空模板，后续由 Claude Code 和各个 subagents 逐步生成或更新。

---

## 5. Skills Pipeline

本项目的核心 workflow 如下：

```text
notes.md + data/raw/
        ↓
nature-writing
        ↓
claim-evidence map
        ↓
nature-academic-search / nature-citation
        ↓
citation needs + reference plan
        ↓
nature-figure
        ↓
figure/table plan + plotting outputs
        ↓
nature-writing
        ↓
first manuscript draft
        ↓
nature-reviewer
        ↓
reviewer comments + revision plan
        ↓
nature-writing / nature-figure / nature-citation
        ↓
revised draft
        ↓
nature-polishing
        ↓
polished manuscript draft
```

这个流程不是要求每次都调用所有 skills，而是根据论文写作阶段选择合适的 subagent。

---

## 6. 各个 subagent 的职责

### 6.1 `nature-writing`

负责论文写作的核心结构，包括：

- one-sentence argument
- section architecture
- claim-evidence map
- Abstract
- Introduction
- Results / Main findings
- Discussion
- full draft

它不会凭空写作，而是读取用户提供的 `notes.md`、`claims.md`、`results.md`、`figure_plan.md` 和 `references.md`。

---

### 6.2 `nature-academic-search`

用于文献检索规划和相关工作梳理。

适合处理：

- 需要找哪些背景文献；
- 应该用哪些关键词检索；
- 哪些 claim 需要领域综述或方法论文支撑；
- 如果无法联网，生成可人工检索的 search queries。

---

### 6.3 `nature-citation`

用于 claim-level citation planning。

它会围绕 `claims.md` 中的 claim 生成：

- 哪些 claim 需要引用；
- 每个 claim 需要什么类型的文献；
- 推荐搜索 query；
- 引用位置建议；
- verification status。

注意：不能凭空生成作者、年份、DOI 或期刊信息。没有核验的文献必须标记为 `need verification`。

---

### 6.4 `nature-figure`

用于设计科研图表。

它会根据：

- `claims.md`
- `results.md`
- `figure_plan.md`
- `data/raw/`
- `data/processed/`

来生成：

- figure contract；
- panel design；
- plotting plan；
- figure legend；
- plotting scripts；
- `figures/` 输出；
- `data/source_data/`。

---

### 6.5 `nature-reviewer`

用于模拟审稿人检查初稿。

它会检查：

- claim 是否过度；
- evidence 是否足够；
- figure 是否支撑正文；
- citation 是否缺失；
- method 是否讲清楚；
- Results 和 Discussion 是否解释合理；
- 文章结构是否顺畅。

`nature-reviewer` 的作用不是最后写回复信，而是在初稿阶段充当内部审稿人，帮助发现问题。

---

### 6.6 `nature-polishing`

用于语言润色。

它应该放在 reviewer audit 和主要修改之后使用。

原因是：不能先把一篇证据不稳定的文章润色得很好看。正确顺序应该是：

```text
先稳定 claim / evidence / figure / citation
再进行 polishing
```

它可以改进：

- 语言流畅性；
- 学术表达；
- 段落衔接；
- 句子简洁度；
- 语气强弱。

但不能：

- 添加新 claim；
- 强化没有证据的结论；
- 编造引用；
- 编造数据；
- 改变科学含义。

---

### 6.7 `nature-data`

用于数据和代码可用性说明。

适合接近投稿格式时使用，例如：

- Data Availability statement；
- Code Availability statement；
- repository plan；
- FAIR checks；
- reproducibility notes。

对于第一版小论文初稿，它是可选阶段。

---

## 7. 为什么 reviewer 在 polishing 前面？

本项目采用：

```text
draft
  ↓
reviewer audit
  ↓
revision plan
  ↓
revised draft
  ↓
polishing
```

而不是：

```text
draft
  ↓
polishing
  ↓
reviewer
```

原因是：

```text
Reviewer 负责检查科学问题；
Polishing 负责改善语言表达。
```

如果先 polishing，可能会把一个证据不足、claim 过度、图文不一致的初稿变得“语言很好看”，但科学问题仍然存在。

因此，本项目先用 `nature-reviewer` 找出结构、证据、引用、图表方面的问题，再使用 `nature-writing`、`nature-figure`、`nature-citation` 等 subagents 修改，最后才调用 `nature-polishing` 做语言层面的优化。

---

## 8. Writing Workspace：用户需要提供什么？

`writing_workspace/` 是真实论文材料的存放位置。

它不是展示用目录，而是 workflow 的实际工作区。

核心原则：

```text
用户提供事实和原始数据；
agent 生成结构化 claim、结果解释、图表计划、引用需求、图表、草稿和修改建议。
```

### 8.1 最小启动材料

用户最少需要提供：

```text
writing_workspace/notes.md
writing_workspace/data/raw/
```

也就是说，用户至少需要告诉 agent：

- 我研究什么；
- 我想解决什么问题；
- 现有工作有什么 gap；
- 我的办法是什么；
- 我有什么初步结果；
- 原始数据或实验输出在哪里；
- 我想先生成什么内容。

---

### 8.2 `notes.md`

`notes.md` 是最重要的输入文件。

用户需要在这里写：

- 论文主题；
- 研究问题；
- 背景 gap；
- 为什么这个问题重要；
- 方法 / 模型 / 系统 / 实验设计概要；
- 关键结果，最好包含数字；
- 初步贡献；
- 目标输出。

示例：

```markdown
# Notes

## Topic
基于 MinerU 和 Agent Skill 的论文结构化阅读工作流。

## Research problem
直接让 LLM 阅读 PDF 论文时，容易丢失图表、公式、表格和版面结构，导致论文精读不稳定。

## Background gap
现有流程通常把 PDF 当作纯文本处理，缺少对图表、公式、Markdown、JSON 等结构化输出的统一利用。

## Method
本项目先使用 MinerU 将 PDF 转换为 Markdown、images、tables、formulas、JSON 和 layout PDF，再让 Codex 通过 mineru-paper-reading skill 完成预精读和逐句精读。

## Key results
LoRA.pdf 已经成功完成远程 MinerU 解析，并在本地生成 `mineru_result/LoRA/hybrid_auto/LoRA.md`。

## Desired output
先生成论文初稿的 Abstract 和 Introduction。
```

---

### 8.3 `claims.md`

`claims.md` 是 claim-evidence map。

用户可以先写粗糙 claim：

```markdown
# Claims

- 我的 workflow 可以把 PDF 变成结构化阅读材料。
- 我的 reading skill 可以把正文和图表结合起来解释。
- 我的 pipeline 可以减少手动上传、解析、下载的工作量。
- 这个方法可能可以推广到更多论文。
```

然后 agent 会把它整理成结构化表格，并写回或建议写回 `claims.md`：

```markdown
# Claim-Evidence Map

| Claim ID | Claim | Evidence | Related file / figure / table | Status |
|---|---|---|---|---|
| C1 | The proposed workflow converts unstructured PDF papers into structured reading materials for agent-based analysis. | MinerU output includes Markdown, images, tables, formulas, JSON, and layout PDF. | MinerU output folder | supported |
| C2 | The reading skill improves paper-reading coherence by integrating figures and text during explanation. | Sentence-level reading output links figure/table/equation references to local MinerU assets. | reading output examples | supported |
| C3 | The pipeline reduces manual effort in PDF parsing and retrieval. | AutoDL upload, remote MinerU execution, and local download are automated by PowerShell script. | pipeline script | supported |
| C4 | The workflow generalizes to all scientific papers. | Only tested on limited examples. | TODO | needs evidence |
```

后续 citation、figure、draft 和 reviewer 都会围绕更新后的 `claims.md` 工作。

---

### 8.4 `results.md`

`results.md` 保存关键结果解释。

用户可以先写观察：

```markdown
# Results

- LoRA.pdf 已成功通过 pipeline 完成解析。
- MinerU 输出包含 Markdown、图片、JSON、layout PDF 等结构化文件。
- 预精读模式可以总结论文主旨、章节结构和是否值得继续精读。
- 逐句精读模式可以输出原文短摘、翻译和解析。
```

agent 会把这些结果整理成更接近论文 Results 部分的表述，并标记哪些结果支持哪些 claim。

---

### 8.5 `figure_plan.md`

`figure_plan.md` 说明每张图要证明什么。

用户可以先写图表想法：

```markdown
# Figure Plan

## Figure 1
我想画一个总流程图，展示 PDF → MinerU → Markdown/images/JSON → reading skill → reading report。

## Figure 2
我想展示预精读和逐句精读两个模式的区别。
```

agent 会把它整理成 figure contract：

```markdown
## Figure 1: End-to-end MinerU reading workflow

### Scientific claim
The workflow converts PDF papers into structured reading materials and enables agent-based paper reading.

### Panels
- Fig. 1a: PDF upload and remote MinerU parsing
- Fig. 1b: MinerU output assets: Markdown, images, tables, formulas, JSON
- Fig. 1c: Reading skill output: pre-reading and sentence-level close reading

### Expected output
- `figures/figure1/workflow.svg`
- `figures/figure1/workflow.png`
- `figures/figure1/legend.md`
```

---

### 8.6 `references.md`

`references.md` 保存已知文献、关键词和待检索引用需求。

用户可以先写：

```markdown
# References

## Known references or keywords

- MinerU
- LoRA
- How to Read a Paper
- PDF parsing
- LLM paper reading
- agent skill
```

agent 会根据 `claims.md` 生成 citation needs：

```markdown
# Citation Needs

| Claim ID | Claim | Needed reference type | Search query | Status |
|---|---|---|---|---|
| C1 | PDF papers contain complex structures such as figures, tables, formulas, and layout information. | Document parsing / scientific PDF parsing | "scientific PDF parsing figures tables formulas layout" | need search |
| C2 | LoRA is a parameter-efficient fine-tuning method. | Original method paper | "LoRA low-rank adaptation arxiv 2021" | need verification |
```

注意：未核验的文献不能当作真实参考文献使用。

---

### 8.7 `data/`

`data/` 用于保存原始数据、处理后数据和最终图表 source data。

```text
data/
├── raw/
├── processed/
└── source_data/
```

#### `data/raw/`

用户提供的原始数据，例如：

- 实验日志；
- 模型输出；
- benchmark 结果；
- CSV / Excel / JSON；
- 运行时间记录；
- 人工评估结果。

#### `data/processed/`

agent 从 raw 数据中清洗、汇总、统计后生成的结果数据。

这些数据用于：

- 写 `results.md`；
- 画图；
- 生成表格；
- 支撑 `claims.md`。

#### `data/source_data/`

最终图表对应的数据备份。

例如：

```text
source_data_fig1.csv
source_data_fig2.xlsx
```

它用于确保图表中的每个点、柱子或曲线都可以追溯到具体数据。

---

### 8.8 `figures/`

`figures/` 保存图、绘图代码和图注。

示例：

```text
figures/
├── figure1/
│   ├── plot_fig1.py
│   ├── figure1.svg
│   ├── figure1.png
│   └── legend.md
├── figure2/
│   ├── plot_fig2.py
│   ├── figure2.svg
│   ├── figure2.png
│   └── legend.md
```

---

### 8.9 `drafts/`

`drafts/` 保存论文草稿版本。

示例：

```text
drafts/
├── abstract_v1.md
├── introduction_v1.md
├── results_v1.md
├── full_draft_v1.md
├── full_draft_v2.md
└── full_draft_polished.md
```

---

### 8.10 `outputs/`

`outputs/` 保存 agent 的中间分析结果。

示例：

```text
outputs/
├── missing_inputs.md
├── claim_evidence_map.md
├── citation_plan.md
├── search_queries.md
├── figure_contracts.md
├── reviewer_comments.md
└── revision_plan.md
```

这些文件用于记录 agent 的分析过程和下一步修改计划。

---

## 9. 安装与使用

### 9.1 克隆本项目

```powershell
git clone <YOUR_REPOSITORY_URL>
cd skills_demo_manuscripts
```

### 9.2 接入原始 nature-skills

推荐使用脚本：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup_external_nature_skills.ps1
```

或者手动执行：

```powershell
git submodule add https://github.com/Yuan1z0825/nature-skills.git external/nature-skills
```

如果已经是 clone 后的仓库，使用者也可以执行：

```powershell
git submodule update --init --recursive
```

### 9.3 检查配置

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check_setup.ps1
```

确认存在：

```text
external/nature-skills/skills/nature-writing/SKILL.md
.claude/commands/nature-manuscript.md
.claude/agents/nature-writing.md
```

### 9.4 启动 Claude Code

```powershell
cd D:\skills_demo_manuscripts
claude
```

检查 agents：

```text
/agents
```

切换到 Library，应该可以看到：

```text
nature-writing
nature-citation
nature-academic-search
nature-figure
nature-polishing
nature-reviewer
nature-data
```

---

## 10. 使用方式

最推荐的使用方式是：

```text
/nature-manuscript

我想基于 writing_workspace/notes.md 写一篇小论文初稿。
请先检查素材是否足够。
如果不够，先问我问题。
如果够，请按 workflow 生成 claim-evidence map、figure plan、citation needs，并开始写 Abstract 和 Introduction。
```

也可以指定更具体任务：

```text
/nature-manuscript

请基于 writing_workspace/notes.md 和 writing_workspace/data/raw/，
先生成 claims.md、results.md 和 figure_plan.md，
暂时不要写完整初稿。
```

或者：

```text
/nature-manuscript

请检查 drafts/full_draft_v1.md，
调用 nature-reviewer 做审稿式检查，
然后生成 outputs/revision_plan.md。
```

---

## 11. 推荐工作顺序

建议按下面顺序使用：

```text
1. 填写 notes.md
2. 放入 data/raw/
3. 运行 /nature-manuscript
4. 生成或更新 claims.md
5. 生成或更新 results.md
6. 生成或更新 figure_plan.md
7. 生成或更新 references.md
8. 写出 drafts/full_draft_v1.md
9. 使用 nature-reviewer 生成 reviewer_comments.md
10. 根据 revision_plan.md 修改初稿
11. 使用 nature-polishing 生成 polished draft
```

---

## 12. 注意事项

本项目不是自动编造论文的工具。

请遵守：

```text
不要让 agent 编造实验结果；
不要让 agent 编造参考文献；
不要让 agent 编造图表数据；
不要把未核验文献当成真实引用；
不要把 needs evidence 的 claim 写成 supported claim；
不要在 reviewer 之前过早 polishing。
```

如果材料不足，正确输出应该是：

```text
缺少哪些信息？
需要用户补充什么？
哪些 claim 只能作为 TODO？
```

而不是直接生成一篇看似完整但没有证据支持的论文。

---

## 13. 一句话总结

这个项目把 `nature-skills` 从一组独立 skills，组织成了一个 Claude Code 可调用的科研论文初稿 pipeline。

```text
notes + raw data
  ↓
claims / results / figures / citations
  ↓
first draft
  ↓
reviewer audit
  ↓
revision plan
  ↓
polished manuscript
```

它的目标不是替代研究者，而是帮助研究者把已有研究材料组织成更清晰、更可追踪、更接近论文结构的初稿。
