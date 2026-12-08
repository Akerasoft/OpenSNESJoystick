# PCB P0.9 footprint synchronization — preparation record

## Source basis

- Exact KiCad 10.0.8 installed standard-footprint definitions captured in user report archive `20261207-174047-e34d8af8.zip`.
- Run 3 DRC identified 34 `lib_footprint_mismatch` warnings (U1/U2, J2-J19, R1-R12, C1/C2) and four capacitor `silk_over_copper` warnings.
- The five captured library files were used for the 32 standard library-backed PCB footprints. Their SHA-256 values are recorded in `validation/run-03-review.md`.

## Changes prepared

1. Replaced graphics and pad-shape definitions for 32 standard instances: U1/U2, J2-J19 and R1-R12, using the captured KiCad 10.0.8 definitions. The old board instances had simplified graphics (e.g. 34 lines for each JST footprint instead of the library's line/rectangle composition).
2. For every updated standard footprint, verified pad number set and local pad center, size and drill against the captured library. All match. The original board's pad net and UUID child records were retained when copying the library pad geometry.
3. C1/C2 now use a project-local original footprint `OpenSNESJoystick:C_Disc_5mmPitch_D5x2p5`. The footprint retains 5.00 mm pad pitch, 1.6 mm pads and 0.8 mm drills. Its body outline uses shortened side segments; the nearest line point is 1.10 mm from the pad center, giving a calculated nominal 0.24 mm gap after a 0.8 mm pad radius and 0.06 mm half line width. This is intended to clear the 0.2 mm silk-to-mask rule.
4. Updated the schematic footprint properties for C1/C2, BOM and placement audit. The local library alias already exists in `fp-lib-table`.

## Source-level verification

- 34 standard/local footprints updated.
- All 104 numbered PCB pads match `pin-net-audit.csv`; all net assignments retained.
- Pad centers, pad sizes and drill diameters are unchanged for every updated instance.
- Board outline, connector positions/rotations, four mounting holes, five SNES cable pads, JST vertical top-entry selection and the nine separate power headers are unchanged.
- PCB source revision advanced to P0.9.

## Not yet verified

No KiCad 10.0.8 process was run after these changes. The 34 library warnings and four capacitor silk warnings are expected to be resolved but must be confirmed by a fresh native DRC. ERC, native netlist comparison, ignored-rule review, courtyard/clearance review and routing remain pending. The board is still unrouted with expected unconnected items. Do not fabricate.
