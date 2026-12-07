# Validation status — OpenSNESJoystick KiCad project

## Structural checks completed

- KiCad S-expression parentheses and quoted-string balance checked for the schematic, PCB, and custom symbol library.
- UUID uniqueness checked for the schematic and PCB source.
- Schematic component references checked: U1/U2, J1-J10, R1-R12, C1/C2.
- PCB footprint references checked: 26 electrical components plus four board-only M3 mounting holes.
- All 86 component pin rows in `pin-net-audit.csv` compared against the 86 numbered PCB pads; all expected pad-to-net assignments matched. Four explicitly unused CD4021BE pins have no net.
- Five SNES cable holes are numbered 1, 2, 3, 4, and 7 only; no NC cable holes are provided.
- The shared LATCH, CLOCK, and GND identities remain distinct in the pin-to-net audit.

## Not yet verified in KiCad

- The native schematic has not been opened in Eeschema.
- KiCad Electrical Rules Checker (ERC) has not been run.
- A KiCad-exported native netlist has not been produced.
- The PCB has not been opened in Pcbnew and KiCad DRC has not been run.
- The PCB has no copper tracks, vias, or filled zones.
- No FreeCAD enclosure interference check or physical fit check has been completed.
- The exact user-approved native schematic was not available in the repository; this schematic is reconstructed from the canonical requirements and must be reviewed against the previously approved schematic.

## Release status

**Engineering draft only — not approved for fabrication.**


## Revision R0.2 — license attribution silkscreen

Added three back-silkscreen text items (`B.SilkS`) for the 2016 Akerasoft
copyright, CC BY 4.0 identifier, and license URL. The text is positioned in
an unused area of the provisional placement, away from the placed through-hole
pads. This is a source-file edit only; KiCad DRC, silkscreen clearance, and
fabrication checks have not been run. The board remains unrouted and
provisional, not manufacturing-ready.


## R0.3 / P0.5 — JST-XH connector correction

- Replaced the side-entry S-series footprints with top-entry B-series footprints: B5B-XH-A for the 5-pin joystick header and B2B-XH-A for each 2-pin button header.
- All nine connectors are at 0 degrees; pin 1 is leftmost in the PCB top view.
- Repositioned the connector row to respect the official footprint courtyard extents with a nominal 1.5 mm adjacent courtyard gap.
- The project references KiCad's standard `Connector_JST` library.
- KiCad ERC/DRC, board opening in KiCad, harness mating, vertical insertion clearance, and enclosure fit remain unverified. The board remains unrouted and is not a fabrication release.
