#!/usr/bin/env python3

import argparse
import json
import os
from datetime import datetime, timezone

KEY_METRICS = [
    "Success",
    "CommWorldProcs",
    "HPL_N",
    "HPL_NB",
    "HPL_Tflops",
    "HPL_RnormI",
    "PTRANS_GBs",
    "PTRANS_residual",
    "MPIFFT_Gflops",
    "MPIFFT_maxErr",
    "MPIRandomAccess_GUPs",
    "MPIRandomAccess_Errors",
    "SingleDGEMM_Gflops",
    "StarDGEMM_Gflops",
    "SingleSTREAM_Triad",
    "StarSTREAM_Triad",
]


def load_report(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def get_metric(report, key):
    return report.get("metrics", {}).get(key, None)


def fmt(value):
    if value is None:
        return "N/A"
    if isinstance(value, float):
        return f"{value:.6g}"
    return str(value)


def main():
    parser = argparse.ArgumentParser(
        description="Compare HPCC native and RISC-V/QEMU JSON reports."
    )

    parser.add_argument("--native", required=True)
    parser.add_argument("--riscv", required=True)
    parser.add_argument("--output", required=True)

    args = parser.parse_args()

    native = load_report(args.native)
    riscv = load_report(args.riscv)

    native_metrics = native.get("metrics", {})
    riscv_metrics = riscv.get("metrics", {})

    common_metrics = sorted(set(native_metrics.keys()) & set(riscv_metrics.keys()))
    native_only = sorted(set(native_metrics.keys()) - set(riscv_metrics.keys()))
    riscv_only = sorted(set(riscv_metrics.keys()) - set(native_metrics.keys()))

    structural_pass = (
        native.get("status") == "PASS"
        and riscv.get("status") == "PASS"
        and len(common_metrics) > 0
    )

    lines = []

    lines.append("# HPCC Native vs RISC-V/QEMU Comparison")
    lines.append("")
    lines.append(f"Generated at UTC: `{datetime.now(timezone.utc).isoformat()}`")
    lines.append("")
    lines.append("## Summary")
    lines.append("")
    lines.append("| Field | Native | RISC-V/QEMU |")
    lines.append("|---|---:|---:|")
    lines.append(f"| Status | {native.get('status')} | {riscv.get('status')} |")
    lines.append(f"| Target | {native.get('target')} | {riscv.get('target')} |")
    lines.append(
        f"| Execution | {native.get('execution')} | {riscv.get('execution')} |"
    )
    lines.append(
        f"| Line count | {native.get('line_count')} | {riscv.get('line_count')} |"
    )
    lines.append(
        f"| Parsed key/value metrics | {native.get('parsed_key_value_count')} | {riscv.get('parsed_key_value_count')} |"
    )
    lines.append(f"| Common metrics | {len(common_metrics)} | {len(common_metrics)} |")
    lines.append("")
    lines.append("## Structural Validation")
    lines.append("")
    lines.append("| Check | Result |")
    lines.append("|---|---:|")
    lines.append(
        f"| Native report PASS | {'PASS' if native.get('status') == 'PASS' else 'FAIL'} |"
    )
    lines.append(
        f"| RISC-V/QEMU report PASS | {'PASS' if riscv.get('status') == 'PASS' else 'FAIL'} |"
    )
    lines.append(
        f"| Common metrics found | {'PASS' if len(common_metrics) > 0 else 'FAIL'} |"
    )
    lines.append(
        f"| Overall structural validation | {'PASS' if structural_pass else 'FAIL'} |"
    )
    lines.append("")
    lines.append("## Selected Metrics")
    lines.append("")
    lines.append("| Metric | Native | RISC-V/QEMU | Note |")
    lines.append("|---|---:|---:|---|")

    for key in KEY_METRICS:
        native_value = get_metric(native, key)
        riscv_value = get_metric(riscv, key)

        if key in [
            "HPL_Tflops",
            "PTRANS_GBs",
            "MPIFFT_Gflops",
            "MPIRandomAccess_GUPs",
            "SingleDGEMM_Gflops",
            "StarDGEMM_Gflops",
            "SingleSTREAM_Triad",
            "StarSTREAM_Triad",
        ]:
            note = "Performance value; QEMU is not hardware performance."
        elif key in [
            "Success",
            "PTRANS_residual",
            "MPIFFT_maxErr",
            "MPIRandomAccess_Errors",
        ]:
            note = "Validation-related metric."
        else:
            note = "Configuration metric."

        lines.append(f"| {key} | {fmt(native_value)} | {fmt(riscv_value)} | {note} |")

    lines.append("")
    lines.append("## Metric Coverage")
    lines.append("")
    lines.append(f"- Native metrics: `{len(native_metrics)}`")
    lines.append(f"- RISC-V/QEMU metrics: `{len(riscv_metrics)}`")
    lines.append(f"- Common metrics: `{len(common_metrics)}`")
    lines.append(f"- Native-only metrics: `{len(native_only)}`")
    lines.append(f"- RISC-V-only metrics: `{len(riscv_only)}`")
    lines.append("")
    lines.append("## Interpretation")
    lines.append("")
    lines.append(
        "The RISC-V/QEMU run is used for functional portability validation. "
        "It confirms that the HPCC binary can be built for riscv64, executed in a riscv64 userland, "
        "generate `hpccoutf.txt`, and produce parseable benchmark metrics."
    )
    lines.append("")
    lines.append(
        "Performance values from QEMU must not be interpreted as real RISC-V hardware performance. "
        "Hardware-based benchmarking is required for final performance analysis."
    )
    lines.append("")

    os.makedirs(os.path.dirname(args.output), exist_ok=True)

    with open(args.output, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

    print("Comparison report written:", args.output)
    print("Structural validation:", "PASS" if structural_pass else "FAIL")
    print("Common metrics:", len(common_metrics))


if __name__ == "__main__":
    main()
