# OpenSNESJoystick Hardware

Copyright (c) 2016 Akerasoft. Original project-authored hardware materials are licensed under CC BY 4.0; see the repository-root `LICENSE` and `COPYRIGHT.txt`.

## Native KiCad project

The editable KiCad project is committed as individual source files in this directory:

- `OpenSNESJoystick.kicad_pro` — project settings
- `OpenSNESJoystick.kicad_sch` — reconstructed editable schematic
- `OpenSNESJoystick.kicad_pcb` — compact P0.6 placement-only PCB
- `OpenSNESJoystick.kicad_sym`, `sym-lib-table`, and `fp-lib-table` — local symbols and project footprint-library configuration
- `OpenSNESJoystick.pretty/` — custom five-hole SNES cable and M3 mounting-hole footprints
- BOM, pin-to-net audit, placement audit, requirements snapshot, connector selection, and validation records

Open `hardware/OpenSNESJoystick/OpenSNESJoystick.kicad_pro` in KiCad Project Manager. **No archive is required**; the native files are directly browseable and editable in GitHub.

## JST-XH connector selection

- J2: JST XH B5B-XH-A, 5-position, 2.50 mm pitch, top-entry/vertical through-hole
- J3-J19: JST XH B2B-XH-A, 2-position, 2.50 mm pitch, top-entry/vertical through-hole
- All eighteen headers are placed at 0 degrees; pin 1 is leftmost in the PCB top view
- No side-entry or right-angle PCB headers are used; plugs insert from above the PCB
- The eight button connectors remain 2-wire / 2-pin only
- The SNES cable remains five direct-solder through-holes, not a JST connector

See `OpenSNESJoystick/connector-selection.md` for the selected models and outstanding harness checks.

## Design summary

- Two TI CD4021BE 16-pin plastic PDIP/N shift registers, soldered directly without sockets
- Twelve 10 kΩ active-input pull-ups and two 100 nF bypass capacitors
- Eight 2-pin button headers and one 5-pin joystick header
- Five SNES cable solder holes only: +5V, CLOCK, LATCH, DATA, GND
- Four M3 mounting holes
- Provisional 105 × 75 mm rounded-rectangle PCB outline
- Back silkscreen includes Copyright (c) 2016 Akerasoft, CC BY 4.0, and the license URL

## Validation and limitations

The schematic is reconstructed from the canonical requirements because the exact native schematic file from the earlier user-approved review was not available in the repository. Review it against that previously approved schematic.

The PCB is placement-only and unrouted. Structural S-expression checks, UUID checks, and the 104-row PCB pad-to-net comparison passed. KiCad ERC, KiCad DRC, a native KiCad netlist comparison, top-entry plug insertion clearance, physical mating-housing/crimp fit, and FreeCAD enclosure interference checks remain pending. The board outline and passive package assumptions are provisional. **Do not fabricate from this draft.**

All project documentation and GitHub communications are in English.

## R0.4 / P0.6 — Separate accessory power outputs

Nine separate optional power outputs J11-J19, each JST-XH B2B-XH-A, vertical 2.50 mm through-hole, pin 1 = SNES VCC (+5 V), pin 2 = GND. J11 joystick; J12 B; J13 Y; J14 Select; J15 Start; J16 A; J17 X; J18 L; J19 R. The existing switch connectors J2-J10 remain unchanged. No third switch pin, separate supply, or additional protection is introduced. Leave accessory loads unplugged until their voltage, polarity, current limiting where required, and total SNES controller-port current budget (including cable voltage drop) are verified. Identical two-pin switch and power housings are not electrically interchangeable; label both harness ends and verify before plugging in.

The nine headers occupy a second front row at y = 5.8 mm, x = 12.0 to 91.2 mm (9.9 mm pitch). The signal row remains at y = 13.5 mm. Board dimensions remain provisional 105 × 75 mm. The source has 35 electrical footprints plus four board-only mounting holes; 104 numbered pads (100 connected, four NC) match the manual pin-to-net CSV. The original 86 pad assignments are unchanged. Generated PCB reference/value coordinates were converted from board-absolute to footprint-local; signal reference labels were moved below the signal row. Structural checks are not KiCad ERC/DRC, native netlist export or fabrication validation. Board remains unrouted.
