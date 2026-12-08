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
