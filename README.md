

# RISC-V HPC Applications Porting

Repository for building, porting, running, and validating HPC applications on RISC-V.

The repository focuses on source-based builds, native x86_64 reference runs, riscv64 builds, QEMU-based functional validation, output parsing, and reproducible reports.

## Scope

For each application, the repository provides:

- Native x86_64 build flow.
- riscv64 build or cross-compilation flow.
- Small input configuration for validation.
- QEMU execution flow.
- Output parser.
- JSON or Markdown report.
- Porting notes.
- Build errors and fixes.
- QEMU limitations.

## Current Applications

| Application | Category | Status | Notes |
|---|---|---:|---|
| HPCC | HPC benchmark suite | Initial target | First application selected for RISC-V porting |
| MATLAB/Octave | Mathematical computing environment | Future | MATLAB workloads through generated C/C++ or Octave-compatible scripts |
| Graph500 | Graph analytics benchmark | Future | Irregular memory-access workload |
| Eigen | C++ linear algebra library | Future | Header-only C++ template library |

## First Target: HPCC

HPCC is the first application target.

HPCC includes several HPC workload types:

- HPL.
- DGEMM.
- STREAM.
- RandomAccess.
- FFT.
- PTRANS.
- MPI communication tests.

Initial objective:

1. Fetch HPCC source code.
2. Build HPCC natively on x86_64.
3. Run a small native configuration.
4. Save native output as reference.
5. Build HPCC for riscv64.
6. Run the riscv64 binary with QEMU.
7. Parse `hpccoutf.txt`.
8. Generate a structured report.
9. Document build issues, fixes, and limitations.

## Validation Model

QEMU is used for functional validation only.

The QEMU run checks:

1. The riscv64 binary is generated.
2. The executable starts correctly.
3. Runtime dependencies are available.
4. HPCC produces `hpccoutf.txt`.
5. Output fields can be parsed.
6. Results can be stored in a machine-readable report.

QEMU results are not used for final RISC-V performance claims.

## General Workflow

```text
step 1. select application
step 2. fetch source code
step 3. configure native x86_64 build
step 4. build native binary
step 5. run native validation input
step 6. save reference output
step 7. configure riscv64 build
step 8. build riscv64 binary
step 9. run riscv64 binary with QEMU or hardware
step 10. parse output
step 11. generate report
step 12. document porting notes
