# HPCC Native vs RISC-V/QEMU Comparison

Generated at UTC: `2026-05-19T21:59:46.535584+00:00`

## Summary

| Field | Native | RISC-V/QEMU |
|---|---:|---:|
| Status | PASS | PASS |
| Target | x86_64 | riscv64 |
| Execution | native | qemu-container |
| Line count | 536 | 536 |
| Parsed key/value metrics | 143 | 143 |
| Common metrics | 143 | 143 |

## Structural Validation

| Check | Result |
|---|---:|
| Native report PASS | PASS |
| RISC-V/QEMU report PASS | PASS |
| Common metrics found | PASS |
| Overall structural validation | PASS |

## Selected Metrics

| Metric | Native | RISC-V/QEMU | Note |
|---|---:|---:|---|
| Success | 1 | 1 | Validation-related metric. |
| CommWorldProcs | 1 | 1 | Configuration metric. |
| HPL_N | 2560 | 2560 | Configuration metric. |
| HPL_NB | 80 | 80 | Configuration metric. |
| HPL_Tflops | 0.0553918 | 0.000109604 | Performance value; QEMU is not hardware performance. |
| HPL_RnormI | 1.53431e-12 | 2.66249e-12 | Configuration metric. |
| PTRANS_GBs | 1.5209 | 0.385283 | Performance value; QEMU is not hardware performance. |
| PTRANS_residual | 0 | 0 | Validation-related metric. |
| MPIFFT_Gflops | 1.85777 | 0.0817215 | Performance value; QEMU is not hardware performance. |
| MPIFFT_maxErr | 1.42286e-15 | 1.37146e-15 | Validation-related metric. |
| MPIRandomAccess_GUPs | 0.012818 | 0.00161187 | Performance value; QEMU is not hardware performance. |
| MPIRandomAccess_Errors | 0 | 0 | Validation-related metric. |
| SingleDGEMM_Gflops | 91.4575 | 0.140239 | Performance value; QEMU is not hardware performance. |
| StarDGEMM_Gflops | 70.1521 | 0.147767 | Performance value; QEMU is not hardware performance. |
| SingleSTREAM_Triad | 21.2993 | 0.97665 | Performance value; QEMU is not hardware performance. |
| StarSTREAM_Triad | 19.606 | 0.97665 | Performance value; QEMU is not hardware performance. |

## Metric Coverage

- Native metrics: `143`
- RISC-V/QEMU metrics: `143`
- Common metrics: `143`
- Native-only metrics: `0`
- RISC-V-only metrics: `0`

## Interpretation

The RISC-V/QEMU run is used for functional portability validation. It confirms that the HPCC binary can be built for riscv64, executed in a riscv64 userland, generate `hpccoutf.txt`, and produce parseable benchmark metrics.

Performance values from QEMU must not be interpreted as real RISC-V hardware performance. Hardware-based benchmarking is required for final performance analysis.
