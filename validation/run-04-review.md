# Native KiCad verification run 4 — 2026-12-07

## Evidence identity

- User-supplied archive: 20261207-185610-71abcf44.zip
- KiCad CLI version: 10.0.8
- Tested source: OpenSNESJoystick P0.9 on feature/prerelease1.
- All 11 input-hash entries match the current feature-branch source after Windows CRLF line-ending normalization. The script's input-source-unchanged check also passed.
- All 17 output-manifest entries independently match the uploaded archive bytes.
- All five installed KiCad footprint captures match installed-footprint-hashes.json and the corresponding output-manifest entries.
- Native KiCad commands and exit codes are recorded in commands.txt.

## Results

| Check | Result | Status |
|---|---:|---|
| KiCad version | 10.0.8 | PASS |
| Installed footprint capture | 5/5 hashes match | PASS |
| Schematic ERC | 0 messages; 0 errors; 0 warnings | PASS |
| PCB DRC violation count | 0 | PASS for ordinary DRC violations |
| PCB unconnected items | 82 | FAIL release gate; board is unrouted |
| PCB footprint errors | 0 | PASS |
| Schematic parity | 0 issues | PASS |
| Native schematic netlist export | Exit code 0 | PASS |
| Native netlist vs pin audit | 104/104 rows PASS | PASS |
| Input hashes vs current branch | 11/11 after CRLF normalization | PASS |
| Input source unchanged during run | PASS | PASS |
| Output hashes | 17/17 | PASS |
| DRC command exit code | 5 | FAIL |
| Manual release gates | Pending | PENDING |

The DRC log reports zero violations, 82 unconnected items, and zero schematic-parity issues. The DRC report states "Found 0 DRC violations", "Found 82 unconnected pads", and "Found 0 Footprint errors". The script marks the DRC step FAIL because the KiCad CLI command returned exit code 5. The outstanding connectivity findings are consistent with the current placement-only PCB, which has no copper tracks or vias. They remain a release blocker and must be eliminated by routing and a fresh native validation run.

## P0.9 corrections confirmed by run 4

The run-3 findings are no longer present in the run-4 DRC report:

- No lib_footprint_mismatch findings remain for the 34 previously affected standard-library footprints.
- No silk_over_copper findings remain for C1/C2.
- The DRC report records zero footprint errors and zero ordinary DRC violations.

This is the first native KiCad 10.0.8 run against the P0.9 footprint-synchronized source. It confirms the footprint-geometry and capacitor-silkscreen source corrections at native DRC level, subject to the ignored-check review below.

## Ignored checks requiring manual review

The ERC report lists these ignored checks:

- Global label only appears once in the schematic.
- Four connection points are joined together.
- SPICE model issue.
- Assigned footprint doesn't match footprint filters.

The DRC report lists these ignored checks:

- Footprint has no courtyard defined.
- Track endpoint not centered on via.
- Tuning profile track geometries.
- Footprint doesn't match symbol's footprint filters.
- Footprint component type doesn't match footprint pads.

The reports expose these ignored-check lists, but the archive does not include a written disposition for each item. Review their applicability and any project-level exclusions before treating the release gate as complete. No claim is made that ignored checks are harmless or that all checks are enabled.

## Netlist comparison

All 104 rows in netlist-comparison.csv pass. The native schematic export matches the pin-net audit, including the four explicitly unused CD4021BE pins and the five SNES cable pads numbered 1, 2, 3, 4, and 7.

## Remaining release gates

1. Review and document each ERC/DRC ignored check and any severity/exclusion settings.
2. Route the PCB, then rerun the complete validation workflow. Require zero DRC violations and zero unconnected items.
3. Inspect copper clearances, board edges, connector courtyards, pad clearances, silkscreen, and 3D placement in KiCad.
4. Complete and verify the editable FreeCAD enclosure and PCB-to-enclosure fit. No FreeCAD document is currently committed in this branch.
5. Verify physical connector housings/crimps, harness polarity, cable fit and strain relief, accessory load current, SNES port supply margin/voltage drop, and original-hardware protocol operation.
6. Generate and inspect review-only CAM outputs only after routing and a zero-issue native DRC. Do not release fabrication files without review and approval.

## Release status

**P0.9 native ERC and netlist checks pass. The DRC report has zero ordinary violations, but 82 unconnected-item findings remain and the DRC command exits 5. Engineering draft only; not approved for fabrication.**
