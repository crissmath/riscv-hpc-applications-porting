# HPCC RISC-V Porting

HPCC porting workflow for:

- native x86_64
- riscv64 Docker userland using QEMU/binfmt

The workflow builds HPCC, runs a small validation input, parses `hpccoutf.txt`, and compares native vs riscv64 reports.

## Status

| Component | Status |
|---|---:|
| HPCC source fetch | Done |
| Native x86_64 build | Done |
| Native x86_64 run | Done |
| Native JSON report | Done |
| riscv64 Docker image | Done |
| riscv64 HPCC build | Done |
| riscv64/QEMU run | Done |
| riscv64 JSON report | Done |
| Native vs riscv64 comparison | Done |

## Directory Layout

```text
applications/hpcc/
├── build/                         # generated locally
│   ├── native/
│   └── riscv64/
├── configs/
│   ├── hpccinf.small.txt
│   ├── Make.Linux_x86_64.template
│   └── Make.Linux_riscv64.template
├── docker/
│   └── Dockerfile.riscv64
├── docs/
├── reports/                       # generated locally
├── scripts/
│   ├── fetch_hpcc.sh
│   ├── build_native.sh
│   ├── run_native.sh
│   ├── build_riscv64_container.sh
│   ├── run_riscv64_container.sh
│   ├── parse_hpcc_output.py
│   └── compare_hpcc_reports.py
└── upstream/                      # generated locally
    └── hpcc/
```

## Target Application

HPCC is the HPC Challenge benchmark suite.

Benchmark components:

```text
HPL
DGEMM
STREAM
RandomAccess
FFT
PTRANS
MPI communication tests
```

## Build Model

| Target | Build Mode | Execution Mode |
|---|---|---|
| x86_64 | native build | native execution |
| riscv64 | riscv64 Docker userland | QEMU/binfmt execution |

The riscv64 binary is generated inside a riscv64 Ubuntu container.

Expected binary type:

```text
ELF 64-bit LSB pie executable, UCB RISC-V, RVC, double-float ABI
```

## Workflow

```text
step 1. fetch HPCC source
step 2. generate HPL Makefile for x86_64
step 3. build HPCC natively
step 4. run native HPCC with small input
step 5. parse native hpccoutf.txt
step 6. generate native JSON report
step 7. generate HPL Makefile for riscv64
step 8. build HPCC inside riscv64 container
step 9. run riscv64 binary inside riscv64 container
step 10. parse riscv64 hpccoutf.txt
step 11. generate riscv64 JSON report
step 12. compare native and riscv64 reports
```

## Dependencies

Native build:

```text
build-essential
openmpi-bin
libopenmpi-dev
libopenblas-dev
python3
```

RISC-V build:

```text
Docker
QEMU/binfmt
linux/riscv64 Ubuntu container
OpenMPI
OpenBLAS
```

## Docker RISC-V Check

Check riscv64 container execution:

```bash
docker run --rm --platform linux/riscv64 ubuntu:24.04 uname -m
```

Expected output:

```text
riscv64
```

Install binfmt support if needed:

```bash
docker run --privileged --rm tonistiigi/binfmt --install riscv64
```

## Commands

### Fetch HPCC

```bash
bash applications/hpcc/scripts/fetch_hpcc.sh
```

### Build Native x86_64

```bash
bash applications/hpcc/scripts/build_native.sh
```

### Run Native x86_64

```bash
bash applications/hpcc/scripts/run_native.sh
```

Generated files:

```text
applications/hpcc/build/native/run/hpccoutf.txt
applications/hpcc/reports/hpcc_native_x86_64_report.json
```

### Build riscv64

```bash
bash applications/hpcc/scripts/build_riscv64_container.sh
```

Generated binary:

```text
applications/hpcc/build/riscv64/hpcc_riscv64
```

Check binary:

```bash
file applications/hpcc/build/riscv64/hpcc_riscv64
```

### Run riscv64 with QEMU/binfmt

```bash
NP=1 RUN_TIMEOUT=900 bash applications/hpcc/scripts/run_riscv64_container.sh
```

Generated files:

```text
applications/hpcc/build/riscv64/run/hpccoutf.txt
applications/hpcc/reports/hpcc_riscv64_qemu_report.json
```

### Compare Reports

```bash
python3 applications/hpcc/scripts/compare_hpcc_reports.py \
  --native applications/hpcc/reports/hpcc_native_x86_64_report.json \
  --riscv applications/hpcc/reports/hpcc_riscv64_qemu_report.json \
  --output applications/hpcc/reports/hpcc_comparison_report.md
```

Generated file:

```text
applications/hpcc/reports/hpcc_comparison_report.md
```

## Report Format

The parser extracts HPCC key/value metrics from `hpccoutf.txt`.

JSON fields:

```text
application
target
execution
status
input_file
generated_at_utc
line_count
parsed_key_value_count
metrics
```

## Result Snapshot

| Target | Execution | Status | Lines | Parsed Metrics |
|---|---|---:|---:|---:|
| x86_64 | native | PASS | 536 | 143 |
| riscv64 | qemu-container | PASS | 536 | 143 |

## Parsed Metrics

Selected metrics:

```text
Success
CommWorldProcs
HPL_N
HPL_NB
HPL_Tflops
HPL_RnormI
PTRANS_GBs
PTRANS_residual
MPIFFT_Gflops
MPIFFT_maxErr
MPIRandomAccess_GUPs
MPIRandomAccess_Errors
SingleDGEMM_Gflops
StarDGEMM_Gflops
SingleSTREAM_Triad
StarSTREAM_Triad
```

## Validation Criteria

```text
step 1. HPCC binary exists
step 2. binary has expected target architecture
step 3. execution completes without timeout
step 4. hpccoutf.txt is generated
step 5. output is non-empty
step 6. output parser extracts metrics
step 7. JSON report status is PASS
step 8. native and riscv64 reports share common metrics
```

## QEMU Limitation

The riscv64 run uses QEMU/binfmt for functional validation.

QEMU results are not RISC-V hardware performance results.

Hardware execution is required for final performance analysis.
