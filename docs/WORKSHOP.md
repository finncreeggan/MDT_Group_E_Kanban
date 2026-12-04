# MDT simulation: Voyage to planet Jupyter

GM5 Bioinformatics · Dr Tim Hearn and Dr Stefan Gräf (MDT: Dr Diana Prepelita)
**Friday 4 December 2026, 13:15–16:30**

## In one sentence

Working as an agile bioinformatics team, build a Jupyter notebook that turns a family's raw exome reads into a table of candidate variants, classify the most likely cause of the proband's PAH with ACGS 2024 / ACMG-AMP, and present it at a mock multidisciplinary team (MDT) meeting.

## Learning objectives

1. Put the week's bioinformatics into practice.
2. Meet the project-management terms used in bioinformatics teams (Scrum, Kanban).
3. Find and classify the candidate variant in a new family, and present it as at an MDT.
4. Have fun.

## The cases

| | TRIO-D (Scrum D, **Kanban D**) | TRIO-E (Scrum E, Kanban E) |
|---|---|---|
| Proband | `TRIO-D_2-1`, woman, PAH diagnosed this year aged 58. KCO 41% of predicted, mild lung parenchyma changes on CT, never smoked | `TRIO-E_2-1`, woman, PAH diagnosed this year aged 34. KCO normal |
| Father | `TRIO-D_1-2`, 85, well | `TRIO-E_1-2`, 64, well |
| Mother | `TRIO-D_1-1`, 83, well | `TRIO-E_1-1`, 61, well |

There is no family history in either family. The clinical question: **is there a genetic cause for the proband's PAH?**

## Teams and methods

Four teams. Each family has one Scrum team and one Kanban team.

| | Scrum | Kanban |
|---|---|---|
| Rhythm | Fixed-length sprints | Continuous flow |
| Practices | Sprint planning, daily scrum, review, retrospective | Make the work visible on a board, limit work in progress, manage flow |
| Roles | Product owner, scrum master, development team | None required. One team leader with no management duties |

**Kanban in practice:** write the tasks on a board (*To do → Doing → Done*). Each person pulls **one** task into *Doing* at a time and moves it along. Everyone should be working on something at every point, with the steps developed in parallel.

## What the notebook must do

- Start by downloading the family's reads into `~/GM5_family/mdt`, and write everything it makes there.
- Run top to bottom without errors after **Kernel → Restart Kernel and Run All Cells**. It is re-run in a clean environment at hand-in.
- Record the version of every tool it uses.
- Explain each step in a short Markdown cell.
- End with a **table of the candidate variants**.

The whole run takes about 3–5 minutes on the VM, so get a first version working early and improve it afterwards. You can call the practical commands, the Practical 7 Snakemake pipeline, or both.

```bash
conda activate gm5
mkdir -p ~/GM5_family/mdt && cd ~/GM5_family/mdt
jupyter lab
```

```bash
# First notebook cell (%%bash)
cd ~/GM5_family/mdt
wget -nc https://comparativechrono.github.io/PAH-trio/TRIO-D.tar.gz
tar -xzf TRIO-D.tar.gz
cd TRIO-D && md5sum -c md5sums.txt
```

Already on the VM in `~/GM5_family`: `reference/` (GRCh38 chr2, 3, 4, 8, 17), `resources/` (known sites, MANE genes, PanelApp list) and `pipeline/` (the Practical 7 Snakefile).

## The analysis path

```
Download FASTQ → QC + trimming (P2) → alignment (P3) → duplicates + BQSR (P4)
→ gVCF per person (P5) → joint genotyping (P7) → normalise, rsIDs, VEP (P7)
→ pedigree check (P7) → de novo / inherited variants (P7) → exon depth (P7)
→ candidate table → ACGS 2024 classification → MDT
```

### From calls to a candidate

1. **Good-quality calls.** Filter on GQ and depth, then confirm the family with a Mendelian check.
2. **Rare and protein-changing.** Keep coding or splicing variants that are rare in gnomAD.
3. **In a PAH gene.** Check ClinGen and the PanelApp list in `~/GM5_family/resources`.
4. **Fits the inheritance.** De novo, from one parent, or one from each. A parent who is well can still carry it.

### For each candidate

HGVS on the MANE Select transcript → is the gene known to cause PAH? → collect the evidence and choose the criteria and strengths → add up the points.

| Evidence | Pathogenic | Benign |
|---|---|---|
| Predicted loss of function | PVS1 | – |
| Population frequency | PM2 | BA1, BS1 |
| Computational prediction | PP3 | BP4 |
| De novo / segregation | PS2, PM6, PP1 | BS4 |
| Seen in a healthy adult | – | BS2 |
| Phenotype fit | PP4 | – |
| Functional data / literature | PS3 | BS3 |
| Hot spot / critical domain | PM1 | – |

**Points:** supporting 1, moderate 2, strong 4, very strong 8. Benign evidence counts against.
**Pathogenic ≥10 · Likely pathogenic 6–9 · VUS 0–5 · Likely benign −1 to −6 · Benign ≤−7.** ACGS splits VUS into 4–5, 2–3 and 0–1. That split is useful at the MDT but is not put in the lab report.

**A parent who is well:** PAH genes have reduced penetrance (often lower in men) and PAH can start late in life, so an unaffected carrier parent does **not** count against the variant. BS4 is only for *affected* relatives who don't carry it. Compare the gnomAD frequency with how rare PAH is, and check ClinVar for an expert-panel classification (if there is one, use that panel's gene-specific rules).

### Where to look

ACGS 2024 guidelines · PVS1 tree (Abou Tayoun 2018) · PS3/BS3 (Brnich 2019) · ClinGen gene validity · PanelApp · OMIM · gnomAD · ClinVar · ClinGen eRepo · VariantValidator · CSpec (expert panel rules) · your VEP results (Practical 6).

## Schedule

| Time | Activity |
|---|---|
| 13:15–13:30 | Introduction and case briefing |
| 13:30–13:50 | Planning with stakeholders: agree deliverables and who does what, and set up the board |
| 13:50–15:15 | Agile working: build the notebook, then find and classify the variant |
| **15:15** | **Hand in the notebook.** It is re-run in a clean environment during the break |
| 15:45 | TRIO-D presentations (~6 min per team plus questions) |
| 16:00 | TRIO-E presentations |
| 16:15–16:30 | Debrief and retrospective |

**Fallback:** if the notebook hasn't reached the variants by **14:45**, ask a demonstrator for the family's VCF and classify from that, while keeping the notebook going alongside.

## The MDT presentation (~6 min)

1. The candidate variant in HGVS on the MANE Select transcript (c. and p.), and how it was inherited.
2. The evidence for and against, with criteria codes and strengths (e.g. *PP3 at Supporting*).
3. The classification, plus the variants you ruled out and why.
4. Your recommendation and its limitations, including what it means for the rest of the family.
5. What the notebook does, and whether it ran in a clean environment.

## Debrief questions to prepare for

- What does the result mean for the carrier parent and for the proband's children? Should the carrier be offered screening and relatives offered testing?
- What did the family consent to? Would you report a secondary or incidental finding? Who else needs the result?
- Retrospective: what went well? Did Scrum or Kanban get further, and why? Did the notebook run first time in a clean environment?
