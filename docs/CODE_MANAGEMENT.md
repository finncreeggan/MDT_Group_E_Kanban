# Code management plan

Keep it simple. **One repo, one branch per person, merge through a pull request, and never commit data.**

## 1. The repo

The repo *is* the notebook's working folder. Clone it as `~/GM5_family/mdt`, because the notebook has to write everything there:

```bash
cd ~/GM5_family
git clone https://github.com/finncreeggan/MDT_Group_E_Kanban.git mdt
cd mdt
```

```
mdt/                        ← repo root = ~/GM5_family/mdt
├── README.md               how to run it, who does what
├── Kanban_D_TRIO-D.ipynb   THE deliverable notebook (one owner, see §4)
├── pipeline/
│   ├── Snakefile           Practical 7 pipeline, extended by the team
│   ├── config.yaml         TRIO-D samples, read groups, paths
│   └── TRIO-D.ped          pedigree
├── notebooks/              each person's scratch notebook
├── scripts/                small helper scripts (.sh / .py / .R)
├── docs/                   these plans + workshop summary
└── .gitignore              keeps data and results out of git
# Not in git (ignored): TRIO-D/ (reads), results/, logs/, .snakemake/
```

## 2. Who owns what

| Person | Branch | Owns these files | Hands over |
|---|---|---|---|
| **Me** (infrastructure, then PED) | `infra`, later `ped` | `README.md`, `.gitignore`, `docs/`, `pipeline/config.yaml`, `pipeline/TRIO-D.ped` | Repo set up, download cell, PED file + summary tables for the clinical team |
| **Abbagail** (FASTQ → BAM/CRAM) | `bam` | Snakefile rules `fastqc` … `apply_bqsr`, plus a new `cram` rule | `results/bam/{sample}.recal.bam` + `.bai` and `results/cram/{sample}.cram` + `.crai` |
| **Alice** (BAM → VCF) | `vcf` | Snakefile rules `haplotype_caller` onwards (joint genotyping, normalise, VEP, filters) | `results/vcf/TRIO-D.final.vcf.gz` + `.tbi` |

One person owns each file. If you need to change someone else's file, tell them first (or open an issue). This avoids almost every merge conflict.

## 3. Daily loop (the only git you need)

```bash
git switch main && git pull          # 1. start from the latest main
git switch -c bam                    # 2. your branch (first time only; after that: git switch bam)
# ... edit, run, test ...
git add pipeline/Snakefile           # 3. add the files you changed (by name, not "git add .")
git commit -m "bam: add CRAM rule"   # 4. short message, starting with your area
git push -u origin bam               # 5. push
```

Then on GitHub, **open a Pull Request into `main`**, ask one teammate to glance at it, and merge it. Afterwards, everyone runs `git pull` on main.

Merge small and often (every 20–30 min). Don't sit on one large change until 15:10.

## 4. Notebooks: the main source of conflicts

Git can't merge two people's edits to the same `.ipynb` cleanly. So:

- **Only one person edits `Kanban_D_TRIO-D.ipynb`.** I suggest me, as the infrastructure owner. Everyone else experiments in `notebooks/<name>.ipynb`.
- Put the real logic in the Snakefile or `scripts/`. The main notebook just calls them (`!snakemake ...`, `!bash scripts/x.sh`) with a Markdown cell explaining each step. That way people edit plain text files, which git merges easily.
- **Before committing a notebook:** *Kernel → Restart Kernel and Clear Outputs*, then save. Outputs are large, noisy and full of conflicts.

## 5. Link it to the Kanban board

- Use **GitHub Projects** (Board view) as the Kanban board, or keep the paper board but mirror it with one **Issue per card**.
- Columns: `To do → Doing (max 1 each) → Review (PR open) → Done (merged)`.
- In the PR description, write `Closes #<issue>` so the card moves to Done automatically when the PR is merged.

## 6. Handoffs = tags

When a handoff is ready on `main`, tag it so the next person knows exactly what they're building on:

```bash
git tag -a v0.1-bams -m "BAM/CRAM ready, QC passed" && git push --tags
git tag -a v0.2-vcf  -m "QC'd joint VCF ready for clinical team" && git push --tags
git tag -a v1.0-handin -m "Notebook handed in 15:15" && git push --tags
```

## 7. Before hand-in (15:05)

1. Everyone's PRs are merged and `git pull` has been run on main.
2. Run a clean test in a fresh folder, which is what the markers do:
   `git clone <repo> /tmp/test && cd /tmp/test` → open the notebook → **Restart Kernel and Run All Cells**.
   (If the notebook hard-codes `~/GM5_family/mdt`, test by temporarily moving your `mdt/results` aside instead.)
3. Tool versions are printed in the notebook (`snakemake --version`, `bwa 2>&1 | head -3`, `samtools --version | head -1`, `gatk --version`, `bcftools --version | head -1`, `vep --help | head`).
4. Tag `v1.0-handin`.

## Rules on one card

1. Never commit data (FASTQ, BAM, CRAM, VCF) or results. `.gitignore` handles this, so don't force-add (`git add -f`).
2. Each person works on their own branch and edits only the files they own.
3. Merge through a pull request, small and often.
4. Clear notebook outputs before committing.
5. Stuck in a conflict? Don't panic and don't force-push. Ask the team.
