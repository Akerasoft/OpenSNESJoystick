# OpenSNESJoystick Hardware

Copyright (c) 2016 Akerasoft. Original project-authored hardware materials are licensed under CC BY 4.0; see the repository-root `LICENSE` and `COPYRIGHT.txt`.

## Native KiCad project

The editable KiCad project is committed as individual source files under `hardware/OpenSNESJoystick/`:

- `OpenSNESJoystick.kicad_pro` — KiCad project settings
- `OpenSNESJoystick.kicad_sch` — reconstructed editable schematic
- `OpenSNESJoystick.kicad_pcb` — P0.9 footprint-synchronized placement draft; **unrouted**
- `OpenSNESJoystick.kicad_sym`, `sym-lib-table`, and `fp-lib-table` — local symbols and project library configuration
- `OpenSNESJoystick.pretty/` — custom cable-solder-pad, capacitor, and M3 mounting-hole footprints
- BOM, connector selection, pin-to-net audit, placement audit, requirements snapshot, and validation records

Open `hardware/OpenSNESJoystick/OpenSNESJoystick.kicad_pro` in KiCad Project Manager. Native source files are committed individually; no source archive is used.

## Connector arrangement

- J2: JST XH B5B-XH-A, 5-position, 2.50 mm pitch, top-entry/vertical through-hole
- J3-J19: JST XH B2B-XH-A, 2-position, 2.50 mm pitch, top-entry/vertical through-hole
- All 18 PCB headers are vertical at 0 degrees; pin 1 is leftmost in the PCB top view
- Eight button switch connections remain two-wire/two-pin only
- J11-J19 are separate optional +5 V/GND accessory outputs; do not connect loads until polarity, load current, and SNES port power margin are verified
- The permanently attached SNES cable uses five direct-solder plated through-holes, not a PCB connector

See `OpenSNESJoystick/connector-selection.md` for connector details and outstanding mating-harness checks.

## Design summary

- Two TI CD4021BE 16-pin plastic PDIP/N shift registers, soldered directly without sockets
- Twelve 10 kΩ active-input pull-ups and two 100 nF, 50 V local bypass capacitors
- Eight individual 2-pin button headers and one 5-pin joystick header
- Five SNES cable solder holes for +5V, CLOCK, LATCH, DATA, and GND
- Four board-only M3 mounting holes
- Provisional 105 × 75 mm rounded-rectangle PCB outline with 5 mm corner radii
- Back silkscreen includes Copyright (c) 2016 Akerasoft and CC BY 4.0 attribution

## Current PCB and validation state

P0.9 is a **source-level footprint correction**, not a native KiCad verification pass:

- 32 standard footprint instances (U1/U2, J2-J19, R1-R12) were synchronized against the exact KiCad 10.0.8 definitions captured during run 3.
- C1/C2 now use the project-local `OpenSNESJoystick:C_Disc_5mmPitch_D5x2p5` footprint with shortened silkscreen segments for pad clearance.
- Pad numbers, centers, sizes, drills, nets, and UUIDs were retained; all 104 numbered pads match the source pin-to-net audit.
- The PCB still has zero copper segments, vias, and copper zones.

Native KiCad 10.0.8 run 4 on P0.9 reports ERC 0, schematic parity 0, native netlist 104/104, zero ordinary DRC violations, and zero footprint errors. The 34 previous footprint-library mismatches and four capacitor silk-over-copper findings are absent. However, 82 unconnected items remain; the DRC CLI exits 5 and the board is still unrouted. All output, installed-footprint, and source-input hash checks pass. Review ignored checks, route, and rerun to zero unconnected items. See the repository-root `verification.md` and `validation/run-04-review.md`.

**No P0.9 DRC pass is claimed. Do not fabricate.** A PowerShell review-copy routing workflow is now committed at the repository root as route-review.ps1, modeled on SNEStoUSB capture-ground.ps1 and validate.ps1. It exports/imports Specctra through KiCad's pcbnew Python API, invokes FreeRouting, and runs native checks on a copy without overwriting the active PCB. The script has not yet been executed; routing, zero-issue native DRC, ignored-rule review, accessory power-budget analysis, physical harness checks, SNES bench testing, and mechanical fit verification remain pending. See validation/ROUTING_WORKFLOW.md.

## Mechanical status

The confirmed project deliverable includes an editable FreeCAD enclosure, but no FreeCAD document is currently committed in this branch. The enclosure model and PCB-to-enclosure interference check remain outstanding. The 105 × 75 mm PCB outline is provisional and must not be treated as a final enclosure interface.

All project documentation and GitHub communications are in English.
