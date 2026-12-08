# OpenSNESJoystick — Requirements snapshot

**Revision:** 8.22
**Status:** R0.5/P0.9; native run 4 reviewed; PowerShell review-copy routing workflow committed but not yet run
**Canonical source:** https://github.com/Akerasoft/OpenSNESJoystick/blob/feature/prerelease1/requirements.md

The user previously approved a schematic review. The exact native source from that review was not present in GitHub, so the included KiCad schematic is reconstructed from the canonical requirements and pin assignments and requires review. This snapshot accompanies the KiCad source package. The canonical GitHub file above remains the complete source of truth and includes the full requirement register, decision history, and open issues.

## Confirmed electrical requirements

- Original SNES controller interface; discrete logic only, no microcontroller.
- Two TI CD4021BE 16-pin plastic PDIP/N shift registers, directly soldered (no sockets).
- Serial order: B, Y, Select, Start, Up, Down, Left, Right, A, X, L, R, HIGH, HIGH, HIGH, HIGH.
- U2 is first byte: B/Y/Select/Start/Up/Down/Left/Right on P8/P7/P6/P5/P4/P3/P2/P1.
- U1 is second byte: A/X/L/R on P8/P7/P6/P5; U1 P4/P3/P2/P1 tied directly HIGH.
- U1 pin 3 (Q8) to U2 pin 11 (SERIAL IN); U2 pin 3 (Q8) to SNES DATA.
- Both IC pin 9 to SNES LATCH; both IC pin 10 to SNES CLOCK. CLOCK, LATCH, and GND are distinct nets.
- U1 pin 11 to GND; both pin 8 to GND; both pin 16 to VCC.
- Pins 2 (Q6) and 12 (Q7) on both ICs are not used.
- Twelve active control inputs each use a 10 kΩ pull-up to VCC and switch to GND.
- Two local 100 nF, 50 V ceramic bypass capacitors, one per CD4021BE; X7R or X5R selected by availability.
- Eight individual 2-pin JST-XH 2.50 mm button headers; two wires per button, no LED/third terminal.
- One 5-pin JST-XH 2.50 mm joystick header: 1 GND, 2 UP, 3 DOWN, 4 LEFT, 5 RIGHT.
- Permanently attached 3 m SNES cable with exactly five conductors: +5V, CLOCK, LATCH, DATA, GND.
- Five plated through-hole cable solder pads in one straight row, 4.0 mm pitch, ordered +5V/CLOCK/LATCH/DATA/GND; 1.2 mm finished holes and 2.2 mm pads are provisional estimates. No holes for NC positions 5 or 6.

## PCB and mechanical requirements

- One rectangular two-layer PCB, 1 oz copper, 1.6 mm thickness, green solder mask, white silkscreen, lead-free HASL.
- Four corner M3 mounting holes; PCB mounted horizontally on printed standoffs.
- Superseded in v8.14: JST-XH plugs insert vertically from above the PCB; connector row remains along the front edge.
- Two-piece ABS/ASA enclosure, nominal 400 × 300 mm footprint; 5 mm top, walls and floor; approximately 10 mm exterior corner radius; six M3 perimeter screws.
- Rear-centre cable exit and strain relief.
- Eight identical arcade pushbuttons, 33 mm cap, 28 mm lower body, 40 mm overall height; nominal 28 mm panel cutouts pending physical fit check.
- Joystick on left, six action buttons right; top row Y/X/L and bottom row B/A/R; Start/Select horizontally above. Action-button spacing 40 mm horizontally and vertically.
- Joystick centre 80 mm from left enclosure edge and 150 mm from front edge.

## Current verification status

- Native KiCad 10.0.8 run 4 on P0.9: ERC 0; schematic parity 0; native netlist 104/104; DRC report 0 ordinary violations and 0 footprint errors; 82 unconnected items remain and the DRC CLI exits 5.
- The 34 prior footprint-library mismatch findings and four capacitor silk-over-copper findings are absent from run 4.
- All 17 output hashes, five installed-footprint hashes, and 11 input hashes after Windows CRLF normalization match. The script's source-unchanged check passed.
- ERC and DRC ignored-check lists still require manual review and documented disposition.
- The PCB remains placement-only and unrouted, with no tracks, vias, or copper zones. The PowerShell route-review.ps1 workflow is committed but has not yet been executed. Routing and a fresh zero-unconnected native validation run are pending.
- No editable FreeCAD enclosure document is currently committed in this repository branch. The enclosure and PCB-to-enclosure fit verification remain outstanding.
- Physical connector/harness fit, cable-wire fit, SNES port current budget, signal levels, and bench operation remain unverified. Do not fabricate.

## Latest changes

- v8.3: Approved five-hole straight-row cable solder-pad layout at 4.0 mm pitch.
- v8.4: First KiCad schematic draft and supporting files created; KiCad ERC and native netlist validation remain open.


## Package status

The KiCad project settings, reconstructed editable schematic, and placement-only PCB are included. The exact prior approved native schematic was not available; KiCad ERC, native netlist export, PCB DRC, copper routing, and FreeCAD enclosure interference checks remain pending.


## PCB placement draft P0.1 (2026-12-06)
- Provisional rectangular board outline: 160 × 110 mm.
- Four 3.2 mm NPTH M3 clearance holes at 5 mm corner insets.
- Superseded by v8.14: earlier draft used side-entry/right-angle JST-XH footprints; current layout uses top-entry/vertical B-series footprints at 0 degrees.
- J2 joystick header is leftmost in the front connector row; eight button headers J3–J10 continue across the front.
- Five SNES cable solder holes remain in the approved straight row at 4.0 mm pitch near the rear edge.
- R1–R12 use a provisional DIN0207 axial footprint, 10.16 mm pitch; C1/C2 use a provisional 5 mm pitch ceramic-disc footprint.
- Placement only: no routing, vias, copper zones, or DRC result. Board outline and passive package assumptions require review.


## PCB placement draft P0.1 (2026-12-06)
- Provisional rectangular board outline: 160 × 110 mm.
- Four 3.2 mm NPTH M3 clearance holes at 5 mm corner insets.
- Superseded by v8.14: earlier draft used side-entry/right-angle JST-XH footprints; current layout uses top-entry/vertical B-series footprints at 0 degrees.
- J2 joystick header is leftmost in the front connector row; eight button headers J3–J10 continue across the front.
- Five SNES cable solder holes remain in the approved straight row at 4.0 mm pitch near the rear edge.
- R1–R12 use a provisional DIN0207 axial footprint, 10.16 mm pitch; C1/C2 use a provisional 5 mm pitch ceramic-disc footprint.
- Placement only: no routing, vias, copper zones, or DRC result. Board outline and passive package assumptions require review.


## PCB placement draft P0.1 (2026-12-06)
- Provisional rounded-rectangle board outline: 160 × 110 mm with 5 mm corner radius.
- Four 3.2 mm NPTH M3 clearance holes at 5 mm corner insets.
- Superseded by v8.14: earlier draft used side-entry/right-angle JST-XH footprints; current layout uses top-entry/vertical B-series footprints at 0 degrees.
- J2 joystick header is leftmost in the front connector row; eight button headers J3–J10 continue across the front.
- Five SNES cable solder holes remain in the approved straight row at 4.0 mm pitch near the rear edge.
- R1–R12 use a provisional DIN0207 axial footprint, 10.16 mm pitch; C1/C2 use a provisional 5 mm pitch ceramic-disc footprint.
- Placement only: no routing, vias, copper zones, or DRC result. Board outline and passive package assumptions require review.

## Language requirement
- English is the official language for all project files, documentation, labels, and GitHub communications.


## PCB placement draft P0.6 (2026-12-07)
- User requested a smaller PCB after reviewing the 160 × 110 mm P0.2 placement.
- P0.6 uses a provisional 105 × 75 mm rounded-rectangle outline with 5 mm corner radii, reducing board area by approximately 55.3%.
- Four 3.2 mm NPTH M3 holes remain at 5 mm corner insets.
- All nine top-entry/vertical JST-XH headers (plugs insert from above the PCB), both CD4021BE DIP-16 packages, twelve axial pull-ups, two bypass capacitors, and the five 4 mm-pitch SNES cable solder holes are retained.
- The five cable conductors remain +5V, CLOCK, LATCH, DATA, GND; no NC holes are added.
- All pad-to-net assignments are unchanged.
- P0.6 is placement only: unrouted, no DRC result, no enclosure interference verification, and not approved for fabrication.

## Language and licensing
- English remains the official language for all project materials and GitHub communications.
- Original project-authored design and documentation materials are licensed under CC BY 4.0; third-party assets remain subject to their own terms.


## v8.12 — PCB license silkscreen

- Added `Copyright (c) 2016 Akerasoft`, `CC BY 4.0`, and the CC BY 4.0 license URL to the PCB back silkscreen (`B.SilkS`).
- Full license and copyright terms remain in `LICENSE` and `COPYRIGHT.txt`.
- KiCad DRC and silkscreen clearance checks remain pending.

## v8.13 — GitHub hardware package

- Packaged the native KiCad project, reconstructed schematic, compact P0.6 PCB placement draft, custom symbol/footprint libraries, pin-to-net audit, BOM, and validation documentation for commit under the repository `hardware/` directory.
- The schematic is reconstructed from the canonical requirements because the exact previously approved native schematic source was not available in the repository.
- PCB is unrouted and the board outline is provisional; no fabrication release.


## v8.14 — Correct JST-XH header selection

- Replaced side-entry/right-angle S-series PCB footprints with JST XH top-entry B-series: B5B-XH-A for the 5-position joystick connector and B2B-XH-A for the eight 2-position button connectors.
- All nine footprints use 0-degree rotation and pad 1 leftmost in the PCB top view.
- Re-spaced connector row to provide 1.5 mm nominal gaps between official KiCad footprint courtyard outlines.
- Mating housings/crimp terminals and enclosure insertion clearance still require physical verification.

The v8.14 connector choice supersedes earlier front-facing/side-entry connector-orientation notes: all JST-XH PCB headers are now top-entry/vertical B-series at 0 degrees, with plugs inserted from above the PCB.

## R0.4 / P0.6 — Separate accessory power outputs

Nine separate optional power outputs J11-J19, each JST-XH B2B-XH-A, vertical 2.50 mm through-hole, pin 1 = SNES VCC (+5 V), pin 2 = GND. J11 joystick; J12 B; J13 Y; J14 Select; J15 Start; J16 A; J17 X; J18 L; J19 R. The existing switch connectors J2-J10 remain unchanged. No third switch pin, separate supply, or additional protection is introduced. Leave accessory loads unplugged until their voltage, polarity, current limiting where required, and total SNES controller-port current budget (including cable voltage drop) are verified. Identical two-pin switch and power housings are not electrically interchangeable; label both harness ends and verify before plugging in.

The nine headers occupy a second front row at y = 5.8 mm, x = 12.0 to 91.2 mm (9.9 mm pitch). The signal row remains at y = 13.5 mm. Board dimensions remain provisional 105 × 75 mm. The source has 35 electrical footprints plus four board-only mounting holes; 104 numbered pads (100 connected, four NC) match the manual pin-to-net CSV. The original 86 pad assignments are unchanged. Generated PCB reference/value coordinates were converted from board-absolute to footprint-local; signal reference labels were moved below the signal row. Structural checks are not KiCad ERC/DRC, native netlist export or fabrication validation. Board remains unrouted.

## v8.16 — Verification

SNEStoUSB hardware verification workflow adopted; see repository-root `validate.ps1` and `verification.md`. No native KiCad execution yet; PCB remains unrouted.


## v8.18 — Second native validation

See repository-root `validation/run-02-review.md`. P0.8 custom J1 footprint sync candidate, exact standard footprint collection, routing and native rerun pending.


## v8.19 — Native KiCad run 3

KiCad 10.0.8: ERC 0; schematic parity 0; native netlist 104/104; DRC 38 warnings (34 footprint library mismatches and four capacitor silk-over-copper); 82 unconnected items; zero footprint errors. All 17 output hashes, five installed footprint hashes and 11 input hashes matched. See repository-root `validation/run-03-review.md`. Do not fabricate.


## P0.9 footprint synchronization

The 32 standard footprints were updated from the exact five KiCad 10.0.8 definitions captured in verification run 3. Pad numbers, centers, sizes, drills, nets and UUIDs were retained; source-level audit matches all 104 numbered pads. C1/C2 use the project-local `OpenSNESJoystick:C_Disc_5mmPitch_D5x2p5` footprint with shortened side silkscreen segments to maintain pad clearance. Native ERC/DRC has not yet been rerun. Do not fabricate.


## PowerShell routing workflow (v8.22)

- Added the repository-root route-review.ps1 and validation/kicad-specctra.py, modeled on SNEStoUSB's review-copy scripts.
- The workflow exports DSN and imports SES with KiCad 10 pcbnew Python bindings, runs FreeRouting headless, then validates a staged copy with native ERC, netlist comparison, DRC and schematic parity.
- The active PCB is never overwritten. Logs, candidate board, session file, reports and SHA-256 manifests are retained under validation/route-review-*.
- The script is committed but has not yet been executed. No routed result or post-routing DRC pass is claimed.
- See the canonical repository-root validation/ROUTING_WORKFLOW.md.
