# CS340: AddressSanitizer replication

**Team:** Tian Chenxi (1240021771), Liu Yuzhe (1240025695), Long Zhenxiang (1240036717), Xu Yixiao (1240035180).

**Paper:** Konstantin Serebryany, Derek Bruening, Alexander Potapenko, and Dmitry Vyukov, [“AddressSanitizer: A Fast Address Sanity Checker”](https://www.usenix.org/system/files/conference/atc12/atc12-final39.pdf), USENIX ATC 2012.

## What we tested

This is a **reduced-scale, partial replication**. The paper reports a 73% average runtime slowdown on SPEC CPU2006 (Figure 2) and a 3.37× aggregate memory increase (Table 1). We ran four original memory-error tests and one synthetic C workload on Ubuntu 24.04.5 LTS in WSL 2, using Clang 18.1.3. Our workload, hardware and ASan settings differ from the paper; our ratios do not reproduce its SPEC aggregate claims.

The instrumented tests reported heap, stack and global buffer overflows plus heap use-after-free. The clean control exited without an ASan report. At 8,388,608 and 16,777,216 elements, the 29 November fresh-directory run measured 52.7% and 50.6% runtime overhead, respectively (three measured runs per mode and input after a warmup). Peak resident memory ratios were 1.103× and 1.053×. The full results, uncertainty, settings and limitations are in [the English report](docs/final_report.pdf); its editable source is [here](docs/final_report.md).

## Reproduce

On 64-bit Ubuntu 24.04 with Python 3, Clang 18 and its ASan runtime installed (`clang-18`, `libclang-rt-18-dev`), copy this repository to a Linux filesystem directory. From the repository root:

```bash
python3 run.py --cc clang-18 --runs 3 --sizes 8388608 16777216
python3 run_memory.py
```

Or run `bash scripts/verify_all.sh` for the same two commands. The scripts create timestamped `results/` directories with compiler output, commands, raw stdout/stderr, individual measurements, summaries and completion markers. The scripts require no external Python packages or benchmark input. The source is original C; `src/detection.c` contains intentionally invalid memory accesses and must be run only for the stated ASan checks. Build output stays in `build/` and is ignored by Git.

## Evidence and limitations

- Earlier 22 November campaigns and their full raw logs remain under `results/linux_asan/`; each `raw_logs.zip` preserves the original files.
- The 29 November fresh-directory check is under `results/final_check_2026-11-29/`. Its source files were copied to a new Linux directory and both scripts were run again on the **same machine**. This is not an independent clean-machine reproduction.
- `docs/final_validation.md` maps each claim to its source logs. `figures/asan_runtime.svg` plots the earlier paired timing results.
- The paper's SPEC CPU2006 suite, original HP Z600 hardware and exact ASan configuration were not reproduced. The paper's aggregate performance and memory claims therefore remain inconclusive here.

The group should review the [report](docs/final_report.pdf) and GitHub history before tagging the final version. No final tag is claimed by these files.
