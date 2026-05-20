# RISC-V HPC Applications Porting

Repository for reproducible RISC-V porting workflows for HPC applications.

The objective is to keep one isolated workflow per application, including source fetch, native baseline, riscv64 build, QEMU/binfmt execution, output parsing, validation reports, and porting notes.

## Repository Structure

```text
applications/
    hpcc/
        configs/
        docker/
        docs/
        scripts/
        build/       # generated locally
        reports/     # generated locally
        upstream/    # generated locally

docs/
    repository-level documentation

scripts/
    repository-level helper scripts

templates/
    reusable application porting templates
```

## Applications

| Application | Category | Status | Documentation |
|---|---|---:|---|
| HPCC | HPC benchmark suite | Working | [applications/hpcc](applications/hpcc) |
| Graph500 | Graph analytics benchmark | Planned | Pending |
| Eigen | C++ linear algebra library | Planned | Pending |
| MATLAB/Octave workloads | Numerical computing workloads | Planned | Pending |

## Current Validated Target

### HPCC

HPCC is the first application-level porting workflow in this repository.

Validated targets:

| Target | Execution | Status | Parsed Metrics |
|---|---|---:|---:|
| x86_64 | native | PASS | 143 |
| riscv64 | qemu-container | PASS | 143 |

HPCC workflow:

```text
step 1. fetch upstream HPCC source
step 2. build native x86_64 binary
step 3. run native validation input
step 4. parse native hpccoutf.txt
step 5. build riscv64 binary inside riscv64 Docker userland
step 6. run riscv64 binary using QEMU/binfmt
step 7. parse riscv64 hpccoutf.txt
step 8. compare native and riscv64 reports
```

HPCC documentation:

```text
applications/hpcc/README.md
```

Comparison snapshot:

```text
applications/hpcc/docs/hpcc_comparison_snapshot.md
```

## General Porting Model

Each application should follow this structure:

```text
applications/<app>/
    configs/     input files and build templates
    docker/      target-specific container definitions
    docs/        strategy notes, issues, snapshots
    scripts/     fetch, build, run, parse, compare
    build/       generated binaries and runtime outputs
    reports/     generated reports
    upstream/    external source code
```

## Validation Model

Each porting workflow should provide:

```text
step 1. native x86_64 reference build
step 2. native x86_64 reference run
step 3. riscv64 build
step 4. riscv64 execution through QEMU/binfmt or hardware
step 5. output parser
step 6. JSON or Markdown report
step 7. documented limitations
```

## QEMU Scope

QEMU/binfmt is used for functional validation.

QEMU results are not RISC-V hardware performance results.

Hardware execution is required for final performance analysis.

## Related Repository

Initial RISC-V HPC proof-of-concept repository:

```text
https://github.com/crissmath/RISCV-HPC-Life
```
