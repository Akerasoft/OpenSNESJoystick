# OpenSNESJoystick — KiCad project

Copyright (c) 2016 Akerasoft. Original project-authored materials are licensed under CC BY 4.0; see `LICENSE` and `COPYRIGHT.txt`.

## Open the project

Open `OpenSNESJoystick.kicad_pro` in KiCad Project Manager. The repository contains editable KiCad source files, local symbol/footprint libraries, a draft BOM, and source-level audit records.

## Project contents

- `OpenSNESJoystick.kicad_pro` — KiCad project settings.
- `OpenSNESJoystick.kicad_sch` — reconstructed native schematic source.
- `OpenSNESJoystick.kicad_pcb` — P0.9 footprint-synchronized placement draft; **unrouted and not fabrication-ready**.
- `OpenSNESJoystick.kicad_sym` and `sym-lib-table` — local CD4021B-family and connector symbols; the selected IC value is CD4021BE.
- `OpenSNESJoystick.pretty/` and `fp-lib-table` — custom cable-pad, capacitor, and M3 mounting-hole footprints. JST-XH headers use KiCad's standard `Connector_JST` library.
- `pin-net-audit.csv` — source pin-to-net audit; it is not a KiCad-exported netlist.
- `placement-audit.csv` and `placement-audit.txt` — component coordinates and placement assumptions.
- `bom-draft.csv` — preliminary BOM; resistor/capacitor package and ratings remain subject to final part selection.
- `requirements.md` — concise revision 8.22 snapshot; the canonical requirements register is at the repository root.
- `validation-status.md` — current native-validation and release-gate status.

## Electrical design represented

- Two Texas Instruments CD4021BE 16-pin plastic PDIP/N shift registers, directly soldered without sockets.
- U2 is the first serial byte: B, Y, Select, Start, Up, Down, Left, Right.
- U1 is the second serial byte: A, X, L, R, followed by four parallel inputs tied HIGH.
- U1 pin 3 (Q8) connects to U2 pin 11 (SERIAL IN); U2 pin 3 (Q8) drives SNES DATA.
- Both pin 9 connections share LATCH; both pin 10 connections share CLOCK.
- Twelve active inputs use 10 kΩ pull-ups to VCC and switch to GND when pressed.
- Two 100 nF, 50 V ceramic bypass capacitors, one local to each IC.
- Eight 2-pin JST-XH button headers and one 5-pin JST-XH joystick header.
- Five SNES cable solder holes only: +5V, CLOCK, LATCH, DATA, GND. No NC cable holes.

## PCB placement draft P0.9

- Provisional rounded-rectangle outline: **105 × 75 mm**, 5 mm corner radius.
- Four 3.2 mm NPTH M3 mounting holes at 5 mm corner insets.
- 35 electrical component footprints plus four board-only mounting holes (39 PCB footprints total).
- Eighteen JST-XH top-entry/vertical through-hole headers: J2 is B5B-XH-A; J3-J19 are B2B-XH-A.
- Five direct-solder SNES cable pads in one rear row at 4.0 mm pitch.
- P0.9 synchronizes 32 standard footprint instances against the captured KiCad 10.0.8 library definitions and uses a project-local pad-clearance footprint for C1/C2.
- All 104 numbered pad-to-net assignments are retained at source level.

The board is still **placement-only**: it has no copper tracks, vias, or copper zones. The 105 × 75 mm outline and component placement remain provisional pending native DRC, routing, and mechanical review.

## Validation status

Native KiCad 10.0.8 run 4 on P0.9 reports ERC 0, schematic parity 0, native netlist 104/104, zero ordinary DRC violations, and zero footprint errors. The 34 previous footprint-library mismatch findings and four capacitor silk-over-copper findings are absent. The report still contains 82 unconnected items, so the DRC command exits 5 and the board is not yet routed. All 17 output hashes, five installed-footprint hashes, and 11 source-input hashes after Windows CRLF normalization match.

Run the repository-root `validate.ps1` with KiCad 10.0.8 after every PCB change. The run-4 report is recorded in `../../validation/run-04-review.md`; the board still needs routing and a fresh run to zero unconnected items. The repository-root `route-review.ps1` now provides the SNEStoUSB-style PowerShell routing workflow; it creates a separate review copy and does not overwrite this source PCB. It has not yet been executed. See `../../validation/ROUTING_WORKFLOW.md`, `../../verification.md`, and `../../validation/run-04-review.md`.

## Mechanical and physical status

No editable FreeCAD document is currently committed in this repository branch. The enclosure model and PCB-to-enclosure interference check remain outstanding. The exact user-approved native schematic from the earlier review was not available in GitHub; the committed schematic is reconstructed from the canonical requirements and must be reviewed against that approved baseline.

Physical JST mating housings/crimps, vertical plug insertion, cable-wire fit, joystick harness orientation, component body dimensions, SNES port supply/current margin, and actual SNES bench operation remain unverified. **Do not fabricate from this draft.**

## PCB silkscreen attribution

The provisional PCB layout includes Copyright (c) 2016 Akerasoft and the CC BY 4.0 license URL on B.SilkS. The full legal text remains in the repository-root `LICENSE` and `COPYRIGHT.txt`.
