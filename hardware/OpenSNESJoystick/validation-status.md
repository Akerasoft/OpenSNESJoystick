# Validation status — OpenSNESJoystick KiCad project

## Current source state

- Canonical requirements register: repository-root requirements.md, revision 8.21.
- PCB source revision: P0.9, footprint-synchronized placement draft.
- The board contains 35 electrical footprints and four board-only M3 mounting holes (39 footprints total).
- The source pin-to-net audit contains 104 numbered pad assignments: 100 connected pads and four explicitly unused CD4021BE pins.
- P0.9 remains unrouted, with no copper segments, vias, or copper zones.

## Native KiCad 10.0.8 run 4 — 2026-12-07

| Check | Result | Status |
|---|---:|---|
| ERC messages | 0 errors, 0 warnings | PASS |
| Schematic parity | 0 issues | PASS |
| Native netlist comparison | 104/104 | PASS |
| DRC ordinary violations | 0 | PASS |
| DRC footprint errors | 0 | PASS |
| DRC unconnected items | 82 | FAIL release gate |
| DRC command exit code | 5 | FAIL |
| Output hashes | 17/17 | PASS |
| Installed-footprint hashes | 5/5 | PASS |
| Source-input hashes | 11/11 after CRLF normalization | PASS |
| Source unchanged during run | PASS | PASS |

The DRC report confirms that the 34 prior footprint-library mismatch findings and four capacitor silk-over-copper findings are absent. It reports zero ordinary DRC violations and zero footprint errors. It still reports 82 unconnected items; the validation script therefore marks the DRC command FAIL. These connectivity findings are consistent with the placement-only board, which has no copper tracks or vias. They remain a release blocker.

All 17 output manifest entries and five installed-footprint captures were independently checked against the uploaded archive bytes. All 11 input hashes match the current feature-branch source after Windows CRLF line-ending normalization.

See repository-root validation/run-04-review.md for full evidence and the ignored-check lists.

## Ignored checks requiring review

ERC lists four ignored checks: single-use global labels; four connection points joined together; SPICE model issue; assigned footprint not matching footprint filters.

DRC lists five ignored checks: footprint has no courtyard; track endpoint not centered on via; tuning profile track geometries; footprint does not match symbol footprint filters; footprint component type does not match footprint pads.

The run archive does not include a written disposition for these ignored checks. Review each check and any project-level exclusions before release; do not assume they are harmless.

## Required next steps

1. Review and document the applicability/disposition of every ignored ERC/DRC check and any severity/exclusion settings.
2. Route the PCB, then run the complete validation workflow again. Require zero ordinary DRC violations and zero unconnected items.
3. Inspect copper clearances, board edges, connector courtyards, pad clearances, silkscreen, and 3D placement in KiCad.
4. Complete and verify the editable FreeCAD enclosure and PCB-to-enclosure fit. No FreeCAD document is currently committed in this branch.
5. Verify physical connector housings/crimps, harness polarity, cable fit and strain relief, accessory load current, SNES port supply margin/voltage drop, and original-hardware protocol operation.
6. Generate and inspect review-only CAM outputs only after routing and a zero-issue native DRC. Do not release fabrication files without review and approval.

## Release status

**P0.9 native ERC and netlist checks pass. The DRC report has zero ordinary violations, but 82 unconnected-item findings remain and the DRC command exits 5. Engineering draft only — not approved for fabrication.**


## PowerShell routing workflow

- Repository-root route-review.ps1 and validation/kicad-specctra.py are committed, modeled on SNEStoUSB capture-ground.ps1 and validate.ps1.
- The workflow uses KiCad 10.0.8 pcbnew Python bindings to export Specctra DSN and import SES, FreeRouting 2.0.1 or later for headless autorouting, and native KiCad CLI checks on a review copy.
- It records command logs, exit codes, ERC/DRC reports, netlist comparison, and SHA-256 input/output manifests.
- The script has not yet been run on Windows. No routing result is claimed. The active P0.9 PCB remains unchanged and unrouted.
- Run from the repository root with: powershell.exe -ExecutionPolicy Bypass -File .\route-review.ps1. See validation/ROUTING_WORKFLOW.md.
