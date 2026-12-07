# OpenSNESJoystick — KiCad project

Copyright (c) 2016 Akerasoft. Original project-authored materials are licensed under CC BY 4.0; see `LICENSE` and `COPYRIGHT.txt`.

## Open the project

Open `OpenSNESJoystick.kicad_pro` in KiCad Project Manager. The project includes the editable schematic, a compact placement-only PCB draft, local symbol and footprint libraries, a bill-of-materials draft, and audit files.

## Project contents

- `OpenSNESJoystick.kicad_pro` — KiCad project settings.
- `OpenSNESJoystick.kicad_sch` — reconstructed native schematic source.
- `OpenSNESJoystick.kicad_pcb` — P0.5 compact component-placement draft; **unrouted**.
- `OpenSNESJoystick.kicad_sym` and `sym-lib-table` — local CD4021B-family and connector symbols; the selected IC value is CD4021BE.
- `OpenSNESJoystick.pretty/` and `fp-lib-table` — custom five-conductor SNES cable and M3 mounting-hole footprints. JST-XH headers use the standard KiCad `Connector_JST` library.
- `pin-net-audit.csv` — pin-to-net cross-check derived from the project requirements and schematic; **not** a KiCad-exported netlist.
- `placement-audit.csv` and `placement-audit.txt` — component positions and placement assumptions.
- `bom-draft.csv` — preliminary BOM; resistor and capacitor package choices remain provisional.
- `requirements.md` — concise project requirements snapshot; the canonical requirements register is in the repository root.
- `validation-status.md` — exact validation state and remaining checks.

## Electrical design represented

- Two Texas Instruments CD4021BE 16-pin plastic PDIP/N shift registers, directly soldered without sockets.
- U2 is the first serial byte: B, Y, Select, Start, Up, Down, Left, Right.
- U1 is the second serial byte: A, X, L, R, followed by four parallel inputs tied HIGH.
- U1 pin 3 (Q8) connects to U2 pin 11 (SERIAL IN); U2 pin 3 (Q8) drives SNES DATA.
- Both pin 9 connections share LATCH; both pin 10 connections share CLOCK. CLOCK, LATCH, DATA, and GND are distinct nets.
- U1 pin 11 and both IC pin 8 connections are GND; both IC pin 16 connections are VCC.
- Twelve active inputs each have a 10 kΩ pull-up to VCC and a two-wire switch path to GND.
- Two 100 nF, 50 V ceramic bypass capacitors, one per IC.
- Eight 2-pin JST-XH button headers and one 5-pin JST-XH joystick header.
- Five SNES cable solder holes only: +5V, CLOCK, LATCH, DATA, GND, in one straight 4.0 mm-pitch row. No NC cable holes.

## PCB placement draft P0.5

- Provisional rounded-rectangle outline: **105 × 75 mm**, 5 mm corner radius. This is a proposed compact size, not a user-approved final dimension.
- Four 3.2 mm NPTH M3 mounting holes at 5 mm corner insets.
- Nine JST XH top-entry/vertical through-hole headers: J2 is B5B-XH-A (5-position); J3-J10 are B2B-XH-A (2-position). No right-angle PCB headers are used.
- Five direct-solder SNES cable holes at the rear, with 4.0 mm pitch.
- Through-hole ICs, resistors, capacitors, connectors, and cable pads.

## Provenance and validation

The user previously approved a schematic review, but the exact native schematic source from that review was not present in the GitHub repository. This native `.kicad_sch` file is therefore a **reconstruction from the documented requirements and pin assignments**, not a claim to be the exact previously validated source. Review it against the approved schematic before relying on it.

Structural checks confirm balanced KiCad S-expressions, unique UUIDs, expected component references, and matching PCB pad-to-net assignments against `pin-net-audit.csv`. The generation environment does not have KiCad installed, so the project has **not** been opened in Eeschema/Pcbnew, KiCad ERC has not been run, no native KiCad netlist has been exported, and no KiCad DRC has been run.

The PCB is **placement-only**: no tracks, vias, filled copper zones, or completed routing. The 105 × 75 mm outline, passive footprints, top-entry plug insertion clearance, cable-wire fit, joystick harness, and enclosure clearances remain subject to review. No fabrication files are released. Do not manufacture from this draft.

## Next validation steps

1. Open the project in KiCad and inspect the reconstructed schematic.
2. Run ERC and compare the exported KiCad netlist with `pin-net-audit.csv` and the canonical requirements.
3. Verify the exact JST-XH mating housings and cable insertion directions.
4. Verify resistor/capacitor body dimensions and the five cable conductor fit.
5. Confirm the provisional PCB outline and four mounting-hole positions against the FreeCAD enclosure.
6. Route both copper layers, add required copper zones, and run KiCad DRC before considering fabrication.


## PCB silkscreen attribution

The provisional PCB layout includes the following attribution on the back
silkscreen (`B.SilkS`):

- Copyright (c) 2016 Akerasoft
- CC BY 4.0
- https://creativecommons.org/licenses/by/4.0/

The full license terms and project copyright notice are provided in the
root-level `LICENSE` and `COPYRIGHT.txt` files in this project directory.


## Corrected JST-XH connector selection — R0.3

The previous side-entry/right-angle JST-XH footprints have been replaced with the official KiCad standard top-entry/vertical footprints: `Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical` for J2 and `Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical` for J3-J10. All connector rotations are 0 degrees. See `connector-selection.md` for model numbers, pin orientation, and outstanding harness checks.
