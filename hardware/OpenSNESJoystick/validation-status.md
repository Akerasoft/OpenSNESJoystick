# Validation status — OpenSNESJoystick KiCad project

## Current source state

- Canonical requirements register: repository-root `requirements.md`, revision 8.20.
- PCB source revision: P0.9, footprint-synchronized placement draft.
- The board contains 35 electrical footprints and four board-only M3 mounting holes (39 footprints total).
- The source pin-to-net audit contains 104 numbered pad assignments: 100 connected pads and four explicitly unused CD4021BE pins.
- P0.9 remains unrouted, with no copper segments, vias, or copper zones.

## Last native KiCad evidence — run 3, before P0.9

KiCad 10.0.8 run 3 reported:

| Check | Result |
|---|---:|
| ERC messages | 0 |
| Schematic parity issues | 0 |
| Native netlist comparison | 104/104 |
| DRC warnings | 38 |
| DRC unconnected items | 82 |
| Footprint errors | 0 |

The 38 DRC warnings comprised 34 `lib_footprint_mismatch` warnings and four capacitor `silk_over_copper` warnings. The 82 unconnected items are expected on the placement-only board. All 17 report-output hashes, five installed-footprint hashes, and 11 source-input hashes matched the supplied run-3 evidence. See repository-root `validation/run-03-review.md`.

These results apply to the pre-P0.9 board. They are not a validation pass for the current P0.9 source.

## P0.9 source-level corrections

- Synchronized 32 standard footprint instances (U1/U2, J2-J19, and R1-R12) against the exact KiCad 10.0.8 definitions captured in run 3.
- Preserved pad numbers, local pad centers, pad sizes, drill diameters, net assignments, and UUID child records.
- Replaced C1/C2 with project-local `OpenSNESJoystick:C_Disc_5mmPitch_D5x2p5`, retaining 5.00 mm pad pitch, 1.6 mm pads, and 0.8 mm drills while shortening the side silkscreen segments for pad clearance.
- Updated schematic footprint properties, BOM, and placement audit.
- Source-level comparison confirms all 104 numbered PCB pads still match `pin-net-audit.csv`.

See repository-root `validation/run-04-prep.md`. No KiCad process has yet been run against P0.9; the expected resolution of the previous warnings must be confirmed natively.

## Required next steps

1. Open the P0.9 project in KiCad 10.0.8 and run repository-root `validate.ps1`. Retain the complete timestamped validation directory, including installed-footprint captures and SHA-256 manifests.
2. Review ERC/DRC reports, rule severities, exclusions, and ignored checks. Confirm zero warnings/errors, zero unconnected items, zero schematic-parity issues, and zero footprint mismatches. Confirm the native schematic netlist still matches all 104 audit rows.
3. Inspect footprint courtyards, pad clearances, silkscreen, connector insertion access, and 3D placement in KiCad.
4. Route the PCB only after the P0.9 native checks and placement review. Re-run the full validation after routing.
5. Complete the editable FreeCAD enclosure and verify PCB, joystick, button, connector, cable-exit, and assembly clearances. No FreeCAD document is currently committed in this branch.
6. Verify physical mating housings/crimps, cable wire fit and strain relief, accessory polarity/current, SNES port current margin and voltage drop, and the 16-bit protocol on original hardware.
7. Generate and inspect review-only manufacturing outputs only after routing and zero-issue native DRC. Do not release fabrication files without review and approval.

## Release status

**Engineering draft only — not approved for fabrication.** P0.9 source-level checks do not replace native KiCad verification, routing, physical testing, or mechanical verification.
