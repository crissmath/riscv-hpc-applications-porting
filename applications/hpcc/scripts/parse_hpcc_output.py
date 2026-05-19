#!/usr/bin/env python3

import argparse
import json
import os
import re
from datetime import datetime, timezone


def parse_hpcc_output(text):
    values = {}

    pattern = re.compile(
        r"^\s*([A-Za-z0-9_*./+-]+)\s*=\s*([-+]?(\d+(\.\d*)?|\.\d+)([eE][-+]?\d+)?)\s*$"
    )

    for line in text.splitlines():
        match = pattern.match(line)
        if match:
            key = match.group(1)
            value = float(match.group(2))
            values[key] = value

    return values


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--target", required=True)
    parser.add_argument("--execution", required=True)
    args = parser.parse_args()

    report = {
        "application": "HPCC",
        "target": args.target,
        "execution": args.execution,
        "status": "FAIL",
        "input_file": args.input,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "line_count": 0,
        "parsed_key_value_count": 0,
        "metrics": {},
    }

    if not os.path.exists(args.input):
        report["reason"] = "hpcc output file not found"
    else:
        with open(args.input, "r", encoding="utf-8", errors="replace") as f:
            text = f.read()

        values = parse_hpcc_output(text)

        report["status"] = "PASS" if len(text.strip()) > 0 else "FAIL"
        report["line_count"] = len(text.splitlines())
        report["parsed_key_value_count"] = len(values)
        report["metrics"] = values

    output_dir = os.path.dirname(args.output)
    if output_dir:
        os.makedirs(output_dir, exist_ok=True)

    with open(args.output, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=2, sort_keys=True)

    print("Report written:", args.output)
    print("Status:", report["status"])
    print("Parsed metrics:", report["parsed_key_value_count"])


if __name__ == "__main__":
    main()
