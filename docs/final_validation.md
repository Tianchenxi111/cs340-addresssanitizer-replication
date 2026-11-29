# Final GitHub evidence check — 29 November 2026

The previous three complete Linux/ASan campaigns are in `results/linux_asan/`. This week's independent-directory rerun used identical source and settings on the **same machine**, producing `results/final_check_2026-11-29/`.

| Check | Result | Evidence |
|---|---|---|
| Fresh source directory, rebuilt binaries | Passed | `timing/commands.json`, compiler stdout/stderr in `timing/raw_logs.zip` |
| Four ASan diagnostics and clean control | Passed | `timing/detection.json`, full stderr/exit files in `timing/raw_logs.zip` |
| Three measured runs per size and mode | Passed | `timing/timings.csv`, `timing/summary.json` |
| Input-size extension | Passed | Both 8,388,608 and 16,777,216 elements in `timing/summary.json` |
| Three memory runs per size and mode | Passed | `memory/memory.csv`, `memory/summary.json` |
| Original raw logs retained | Passed | `timing/raw_logs.zip` and `memory/raw_logs.zip` contain all files from the two new completed run directories |
| Separate clean machine | Not tested | The new directory was on the same WSL installation and hardware |
| SPEC CPU2006 reproduction | Not tested | Original suite and original HP Z600 were unavailable |

The paper's 73% runtime and 3.37× aggregate memory results are **inconclusive** in this reduced setting. The report states metric and configuration differences. All values in `docs/final_report.md` derive from the archived `summary.json` files; no unrun result is claimed.
