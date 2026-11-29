# AddressSanitizer: A Fast Address Sanity Checker — Partial Replication

**CS340 Operating Systems · 29 November 2026**  
**Group:** Tian Chenxi (1240021771), Liu Yuzhe (1240025695), Long Zhenxiang (1240036717), Xu Yixiao (1240035180)

## Abstract

We tested four AddressSanitizer (ASan) error classes and measured its runtime and memory overhead on an original C workload. ASan identified heap, stack and global buffer overflows and heap use-after-free, while a clean control ran normally. A fresh-directory run on 29 November measured 52.7% and 50.6% runtime overhead for two input sizes, with three timed runs per configuration. Peak resident memory increased by 1.103× and 1.053×. The original paper's 73% slowdown and 3.37× memory factor describe a SPEC CPU2006 suite on different hardware and settings; our reduced experiment cannot confirm or refute those aggregate claims.

## 1. Paper claims and replication scope

Serebryany et al. describe compiler instrumentation plus shadow memory and a runtime allocator to detect address and lifetime errors [1]. Section 4, Figure 2 reports 73% average slowdown on SPEC CPU2006. Table 1 sums memory usage across the suite and reports a 3.37× factor, measured with Linux `VmPeak` [1]. We test the detection mechanism with small original programs and quantify overhead on one synthetic workload. We do not present a single synthetic benchmark as a SPEC suite reproduction.

## 2. Method

The paper used 64-bit Linux, an HP Z600 with two quad-core Xeon E5620 CPUs, Clang `-O2`, 32-byte redzones, disabled allocation/free stack unwinding and zero quarantine [1]. We used a Lenovo laptop with Ryzen 7 7840H, Ubuntu 24.04.5 in WSL 2 and Clang 18.1.3. The baseline build used `-std=c11 -O2 -g -fno-omit-frame-pointer`; the ASan build added `-fsanitize=address`. `ASAN_OPTIONS` was `detect_leaks=0:halt_on_error=1:abort_on_error=0:symbolize=1`. We did not exactly reproduce the paper's redzone, unwinding and quarantine settings.

`src/detection.c` exercises heap, stack and global overflow and heap use-after-free, plus a clean control. `src/benchmark.c` performs 256 rounds of integer-array updates. We tested 8,388,608 and 16,777,216 elements, changing only the input size for the extension. The same source, input and machine were used for baseline and ASan. Each condition had one warmup and three measured runs; measured order alternated. Python `time.perf_counter()` measured elapsed process time including startup. The memory variant read `VmPeak` and `VmHWM` from `/proc/self/status` near process exit, also after one warmup and across three measured runs. Sample standard deviations use `n − 1`.

The 22 November initial and controlled rerun were retained. On 29 November, we copied the same source and scripts into a new directory on the Ubuntu filesystem and reran the full detection, timing and memory workflow. This tests reproduction from a fresh directory on the same computer; it does not test a second machine. Exact commands, source hashes and individual outputs are in the archived result directories [2].

## 3. Detection results

The ASan build produced the expected `heap-buffer-overflow`, `stack-buffer-overflow`, `global-buffer-overflow` and `heap-use-after-free` diagnostics; each exited with code 1. The ASan clean control exited 0 without an error. These outcomes occurred in the initial run, controlled rerun and 29 November fresh-directory check. Exit codes from uninstrumented faulty C programs are not interpreted because their behavior is undefined. The result supports these four detection cases, not a general detection-rate claim.

## 4. Runtime and input-size extension

The table reports mean ± sample standard deviation in seconds, with three measured runs per mode and size. Overhead is `(ASan mean / baseline mean − 1) × 100`.

| Input elements | Campaign | Baseline, s | ASan, s | Overhead |
|---:|---|---:|---:|---:|
| 8,388,608 | 22 Nov initial | 0.8306 ± 0.0145 | 1.2369 ± 0.0202 | 48.9% |
| 16,777,216 | 22 Nov initial | 1.6424 ± 0.0209 | 2.4576 ± 0.0068 | 49.6% |
| 8,388,608 | 22 Nov controlled rerun | 0.8499 ± 0.0072 | 1.2957 ± 0.0064 | 52.5% |
| 16,777,216 | 22 Nov controlled rerun | 1.5491 ± 0.1383 | 2.3833 ± 0.1594 | 53.9% |
| 8,388,608 | 29 Nov fresh directory | 0.8239 ± 0.0026 | 1.2583 ± 0.0433 | 52.7% |
| 16,777,216 | 29 Nov fresh directory | 1.6426 ± 0.0081 | 2.4745 ± 0.0249 | 50.6% |

All recorded checksums matched within each input size. Doubling the input approximately doubled mean time in both modes. Across three campaigns, overhead ranged from 48.9% to 53.9%. The 22 November large-input rerun had unusually high spread (baseline SD 0.1383 s, ASan SD 0.1594 s); we retain it rather than select only low-variance runs. Host load is a plausible source of variation but was not isolated experimentally.

## 5. Memory results

`VmHWM` records peak resident memory. In the 29 November fresh-directory check (mean ± sample SD, kB; `n = 3`):

| Input elements | Baseline VmHWM | ASan VmHWM | Ratio |
|---:|---:|---:|---:|
| 8,388,608 | 34,505 ± 2 | 38,069 ± 61 | 1.103× |
| 16,777,216 | 67,273 ± 2 | 70,831 ± 74 | 1.053× |

The 22 November resident ratios were 1.102× and 1.053×, respectively. The paper's Table 1 used `VmPeak`, a virtual-address-space metric. In our environment, ASan reserved a very large shadow address region: `VmPeak` was about 21,474,921,576 kB at the smaller size, versus 35,464 kB for baseline. That is a reservation, not physical memory consumption. The paper's 3.37× aggregate suite result and our `VmHWM` ratios use different workloads and metrics and are not directly comparable. Our measured `VmPeak` is also dominated by a modern ASan mapping unlike the paper's configuration.

## 6. Comparison, limitations and verdict

| Claim | Paper [1] | Our evidence | Verdict |
|---|---:|---:|---|
| Average SPEC CPU2006 runtime slowdown | 73% | 48.9–53.9% on one synthetic workload | Inconclusive for paper claim |
| Aggregate SPEC CPU2006 memory factor | 3.37× | 1.053–1.103× peak resident memory on one synthetic workload; `VmPeak` dominated by reservation | Inconclusive for paper claim |
| Detection of representative address/lifetime errors | Heap, stack, global out-of-bounds and use-after-free | Four expected diagnostics in small tests | Supported for these cases |

The approximate 19–24 percentage-point numeric gap between the paper's 73% and our measured overhead is descriptive only: workload, processor, compiler/runtime generation, ASan flags and timing method differ. No causal share can be assigned to a particular difference. A matched SPEC CPU2006 suite and original settings are required for a direct reproduction verdict. The experiment ran in WSL 2 rather than on the paper's native Linux workstation. A second-machine reproduction has not been performed.

## 7. Reproducibility

The repository root README gives two commands to rebuild and rerun the experiments using Python 3, Clang 18 and `libclang-rt-18-dev`. The scripts save raw stdout/stderr, exit codes, compiler output, per-run measurements, summaries and source hashes. The 29 November archives preserve the complete original run directories, while summary files remain readable without extraction. The `docs/final_validation.md` index maps the displayed figures to those files.

## Contributions and AI use

**Tian Chenxi (1240021771):** selected the AddressSanitizer paper, created and managed the group GitHub repository, invited collaborators, and organized the weekly submission files and milestones.

**AI assistance:** An AI assistant helped draft experiment scripts, protocol notes and report text, and assisted with configuring the local Linux/Clang environment and running the recorded tests. The measurements above come from saved program outputs on the project computer.

## References

[1] K. Serebryany, D. Bruening, A. Potapenko, and D. Vyukov, “AddressSanitizer: A Fast Address Sanity Checker,” USENIX ATC, 2012. https://www.usenix.org/system/files/conference/atc12/atc12-final39.pdf

[2] CS340 group repository, `results/linux_asan/` and `results/final_check_2026-11-29/`, accessed 29 November 2026. https://github.com/Tianchenxi111/cs340-addresssanitizer-replication
