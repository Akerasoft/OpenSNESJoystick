# Validation status — OpenSNESJoystick KiCad project

## Structural checks completed

- KiCad S-expression parentheses and quoted-string balance checked for the schematic, PCB, and custom symbol library.
- UUID uniqueness checked for the schematic and PCB source.
- Schematic component references checked: U1/U2, J1-J19, R1-R12, C1/C2.
- PCB footprint references checked: 35 electrical components plus four board-only M3 mounting holes.
- All 104 component pin rows in `pin-net-audit.csv` compared against the 104 numbered PCB pads; all expected pad-to-net assignments matched. Four explicitly unused CD4021BE pins have no net.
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


## R0.3 / P0.5 (historical) — JST-XH connector correction

- Replaced the side-entry S-series footprints with top-entry B-series footprints: B5B-XH-A for the 5-pin joystick header and B2B-XH-A for each 2-pin button header.
- All eighteen connectors are at 0 degrees; pin 1 is leftmost in the PCB top view.
- Repositioned the connector row to respect the official footprint courtyard extents with a nominal 1.5 mm adjacent courtyard gap.
- The project references KiCad's standard `Connector_JST` library.
- KiCad ERC/DRC, board opening in KiCad, harness mating, vertical insertion clearance, and enclosure fit remain unverified. The board remains unrouted and is not a fabrication release.

## R0.4 / P0.6 — Separate accessory power outputs

Nine separate optional power outputs J11-J19, each JST-XH B2B-XH-A, vertical 2.50 mm through-hole, pin 1 = SNES VCC (+5 V), pin 2 = GND. J11 joystick; J12 B; J13 Y; J14 Select; J15 Start; J16 A; J17 X; J18 L; J19 R. The existing switch connectors J2-J10 remain unchanged. No third switch pin, separate supply, or additional protection is introduced. Leave accessory loads unplugged until their voltage, polarity, current limiting where required, and total SNES controller-port current budget (including cable voltage drop) are verified. Identical two-pin switch and power housings are not electrically interchangeable; label both harness ends and verify before plugging in.

The nine headers occupy a second front row at y = 5.8 mm, x = 12.0 to 91.2 mm (9.9 mm pitch). The signal row remains at y = 13.5 mm. Board dimensions remain provisional 105 × 75 mm. The source has 35 electrical footprints plus four board-only mounting holes; 104 numbered pads (100 connected, four NC) match the manual pin-to-net CSV. The original 86 pad assignments are unchanged. Generated PCB reference/value coordinates were converted from board-absolute to footprint-local; signal reference labels were moved below the signal row. Structural checks are not KiCad ERC/DRC, native netlist export or fabrication validation. Board remains unrouted.


## Run 2 / P0.8 correction candidate

# Native KiCad verification run 2 — 2026-12-07

Evidence supplied by user: 20261207-173005-eaf04849.zip, KiCad 10.0.8. All eleven SHA-256 output manifest entries independently matched the uploaded bytes. Input source unchanged check passed; input manifest not independently compared to Git blobs.

| Check | Run 1 | Run 2 |
|---|---:|---:|
| ERC messages | 61 | 0 |
| DRC warnings | 62 | 39 |
| Unconnected items (errors) | 82 | 82 |
| Schematic parity issues | 127 | 0 |
| Native pin/net comparison | 104/104 | 104/104 |

ERC exit 0; DRC exit 5; native netlist export exit 0. Run 2 remaining warnings: 35 lib_footprint_mismatch (U1/U2, J1-J19, R1-R12, C1/C2), 4 silk_over_copper (two on each capacitor). No other DRC warning categories remain. The PCB is still unrouted. No verification pass claimed for ignored checks: four ERC and five DRC checks are listed as ignored in the reports. No rule severity or exclusion settings changed.

## P0.8 correction candidate and evidence collection
- Reconcile custom J1 library geometry with its board instance and add matching courtyard to both; preserve pin numbers 1,2,3,4,7, 4 mm pitch, 1.2 mm drills, 2.2 mm pads, board position, all nets, and existing board-level pin markings.
- Add read-only capture of the five standard footprint definitions from the installed KiCad library to validate.ps1, with recursive output hashing and optional -FootprintDir override. The exact installed library contents are needed for native-version synchronization; the public GitHub mirror did not resolve tag 10.0.8. No guessed replacement library is used.
- Leave the 34 standard-library instances unchanged until exact files are available. The four capacitor silk warnings will be addressed using the actual capacitor footprint. Routing, ignored checks, power budget, and mechanical verification remain pending.
- R0.5 schematic and pin audit unchanged. Native revalidation of P0.8 and the modified PowerShell script has not been performed.


## Native KiCad run 3 — 2026-12-07

ERC 0; DRC 38 warnings (34 library mismatches, four capacitor silk-over-copper), 82 unconnected items, zero footprint errors, zero schematic parity issues; native netlist 104/104. All report hashes and source hashes verified. The report identifies the exact 34 mismatched instances and the four capacitor silkscreen segments. The PCB remains unrouted; do not fabricate.


## PCB P0.9 — source-level footprint synchronization

- Updated U1/U2, J2-J19 and R1-R12 to the exact captured KiCad 10.0.8 footprint graphics and pad shapes.
- Preserved pad numbers, local pad centers, pad sizes, drill sizes, net assignments and UUIDs. All 104 numbered pads match `pin-net-audit.csv`.
- Replaced C1/C2 with project-local `OpenSNESJoystick:C_Disc_5mmPitch_D5x2p5`, using 1.10 mm minimum silk segment approach to the 1.6 mm pads; calculated nominal silk-to-mask gap is 0.24 mm with 0.12 mm line width.
- Updated schematic footprint fields, BOM and placement audit.
- **Pending:** open/save in KiCad 10.0.8, run ERC/DRC and native netlist comparison, confirm zero library mismatch and capacitor silk warnings, inspect courtyard/clearance and 3D placement, route the PCB, then repeat DRC. Source-level verification is not native KiCad verification.
