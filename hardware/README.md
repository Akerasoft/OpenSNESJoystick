# OpenSNESJoystick Hardware

Copyright (c) 2016 Akerasoft. Original project-authored hardware design materials are licensed under CC BY 4.0; see the repository-root `LICENSE` and `COPYRIGHT.txt`.

## KiCad project archive

- `OpenSNESJoystick_KiCad_R0.2_P0.4.tar.xz` — complete KiCad project source archive.
- Extract the archive, then open `OpenSNESJoystick/OpenSNESJoystick.kicad_pro` in KiCad Project Manager.
- Includes the native project, reconstructed schematic, P0.4 PCB placement draft, local symbol and footprint libraries, pin-to-net audit, BOM, placement audit, validation notes, requirements snapshot, and license notices.

## Design summary

- Two TI CD4021BE 16-pin PDIP/N shift registers, soldered directly without sockets.
- Twelve 10 kΩ pull-up resistors and two 100 nF bypass capacitors.
- Eight two-pin JST-XH button headers and one five-pin joystick header.
- Five SNES cable solder holes only: +5V, CLOCK, LATCH, DATA, GND.
- Four M3 mounting holes.
- Provisional 105 × 75 mm rounded-rectangle PCB outline.
- Back silkscreen includes Copyright (c) 2016 Akerasoft, CC BY 4.0, and the license URL.

## Validation and limitations

Engineering draft only, not a fabrication release. The schematic is reconstructed from the canonical requirements because the exact native schematic file from the earlier user-approved review was not available in the repository. Review it against the previously approved schematic.

The PCB is placement-only and unrouted. KiCad ERC, DRC, native netlist comparison, silkscreen clearance checks, actual connector/harness fit, and FreeCAD enclosure interference checks remain pending. The 105 × 75 mm board outline and component package assumptions are provisional. Do not fabricate from this draft.

All project documentation and GitHub communications are maintained in English.
