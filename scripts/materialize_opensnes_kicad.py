from pathlib import Path
import re, shutil, tarfile, tempfile, csv

repo = Path(".")
hardware = repo / "hardware"
archive_path = hardware / "OpenSNESJoystick_KiCad_R0.2_P0.4.tar.xz"
dest = hardware / "OpenSNESJoystick"
workflow_path = repo / ".github/workflows/materialize-kicad.yml"
self_path = repo / "scripts/materialize_opensnes_kicad.py"
if not archive_path.exists() or dest.exists():
    raise SystemExit("Source archive missing or native project directory already exists.")

def block_end(text, start):
    depth = 0
    quoted = escaped = False
    for i in range(start, len(text)):
        c = text[i]
        if quoted:
            if escaped: escaped = False
            elif c == "\\": escaped = True
            elif c == '"': quoted = False
        else:
            if c == '"': quoted = True
            elif c == "(": depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0: return i + 1
    raise ValueError("Unbalanced KiCad S-expression")

def blocks(text, token):
    out, pos = [], 0
    while True:
        start = text.find(token, pos)
        if start < 0: break
        end = block_end(text, start)
        out.append((start, end, text[start:end]))
        pos = end
    return out

def rect(x0, y0, x1, y1, layer, width):
    pts = [(x0,y0,x1,y0),(x1,y0,x1,y1),(x1,y1,x0,y1),(x0,y1,x0,y0)]
    return [
        '(fp_line (start %.3f %.3f) (end %.3f %.3f) (stroke (width %.3f) (type default)) (layer "%s"))'
        % (a,b,c,d,width,layer) for a,b,c,d in pts
    ]

def vertical_jst(block):
    rm = re.search(r'\(property "Reference" "([^"]+)"', block)
    am = re.search(r'\(at ([0-9.\-]+) ([0-9.\-]+) ([0-9.\-]+)\)', block)
    if not rm or not am: raise ValueError("JST footprint missing ref/position")
    ref = rm.group(1)
    x, y, angle = map(float, am.groups())
    if ref not in ("J2","J3","J4","J5","J6","J7","J8","J9","J10"):
        raise ValueError("Unexpected JST ref " + ref)
    count = 5 if ref == "J2" else 2
    name = ("Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical" if count == 5
            else "Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical")
    pads = [b for _,_,b in blocks(block, '(pad "')]
    if len(pads) != count: raise ValueError("%s has %d pads, expected %d" % (ref,len(pads),count))
    pads = [re.sub(r'\(size [0-9.]+ [0-9.]+\)', '(size 1.700 2.000)', p) for p in pads]
    pads = [re.sub(r'\(drill [0-9.]+\)', '(drill 1.000)', p) for p in pads]
    starts = [block.find(t) for t in ('\n(fp_line ','\n(fp_arc ','\n(fp_poly ','\n(fp_text ','\n(pad "')]
    starts = [v for v in starts if v >= 0]
    if not starts: raise ValueError(ref + " has no graphics")
    head = re.sub(r'^\(footprint "[^"]+"', '(footprint "%s"' % name, block[:min(starts)].rstrip(), count=1)
    out = []
    for line in head.splitlines():
        st = line.strip()
        if st.startswith('(property "Reference"'):
            out.append('(property "Reference" "%s" (at %.3f 7.500 0) (layer "F.SilkS") (effects (font (size 0.800 0.800) (thickness 0.120))))' % (ref,x))
        elif st.startswith('(property "Value"'):
            vm = re.search(r'\(property "Value" "([^"]+)"', line)
            value = vm.group(1) if vm else ("Joystick JST-XH 5-pin" if count == 5 else "Button JST-XH 2-pin")
            out.append('(property "Value" "%s" (at %.3f 21.000 0) (layer "F.Fab") (effects (font (size 0.700 0.700) (thickness 0.100))))' % (value,x))
        else: out.append(line)
    xmax = (count - 1) * 2.5 + 2.56
    geom = rect(-2.56,-2.46,xmax,3.51,"F.SilkS",0.12)
    geom += rect(-2.45,-2.35,(count - 1)*2.5+2.45,3.40,"F.Fab",0.10)
    geom += [
        '(fp_line (start -0.625 -2.350) (end 0.000 -1.350) (stroke (width 0.100) (type default)) (layer "F.Fab"))',
        '(fp_line (start 0.000 -1.350) (end 0.625 -2.350) (stroke (width 0.100) (type default)) (layer "F.Fab"))'
    ]
    geom += rect(-2.95,-2.85,(count - 1)*2.5+2.95,3.90,"F.CrtYd",0.05)
    return "\n".join(out) + "\n" + "\n".join(geom + pads) + "\n)"

with tempfile.TemporaryDirectory() as td:
    stage = Path(td).resolve()
    with tarfile.open(archive_path, "r:xz") as tf:
        for member in tf.getmembers():
            if not (member.name == "OpenSNESJoystick" or member.name.startswith("OpenSNESJoystick/")):
                raise ValueError("Unexpected archive path")
            if not (stage / member.name).resolve().is_relative_to(stage):
                raise ValueError("Unsafe archive path")
        tf.extractall(stage)
    shutil.copytree(stage / "OpenSNESJoystick", dest)

pcb_path = dest / "OpenSNESJoystick.kicad_pcb"
board = pcb_path.read_text()
old = [
    '(footprint "Connector_JST:JST_XH_S5B-XH-A_1x05_P2.50mm_Horizontal"',
    '(footprint "Connector_JST:JST_XH_S2B-XH-A_1x02_P2.50mm_Horizontal"',
]
found = []
for token in old: found.extend(blocks(board, token))
if len(found) != 9: raise ValueError("Expected nine right-angle JST footprints; found %d" % len(found))
for start,end,block in sorted(found, reverse=True):
    board = board[:start] + vertical_jst(block) + board[end:]
board = board.replace('(rev "P0.4")','(rev "P0.5")').replace("PLACEMENT DRAFT P0.4 - UNROUTED","PLACEMENT DRAFT P0.5 - UNROUTED")
if "P2.50mm_Horizontal" in board: raise ValueError("Horizontal JST footprint remains")
pcb_path.write_text(board)

for filename in ("OpenSNESJoystick.kicad_sch","OpenSNESJoystick.kicad_sym"):
    p = dest / filename
    s = p.read_text()
    s = s.replace("Connector_JST:JST_XH_S5B-XH-A_1x05_P2.50mm_Horizontal","Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical")
    s = s.replace("Connector_JST:JST_XH_S2B-XH-A_1x02_P2.50mm_Horizontal","Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical")
    p.write_text(s)

for filename in ("bom-draft.csv","placement-audit.csv","placement-audit.txt","structural-audit.txt"):
    p = dest / filename
    if not p.exists(): continue
    s = p.read_text()
    s = s.replace("JST_XH_S5B-XH-A_1x05_P2.50mm_Horizontal","JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical")
    s = s.replace("JST_XH_S2B-XH-A_1x02_P2.50mm_Horizontal","JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical")
    s = s.replace("P0.4","P0.5")
    p.write_text(s)

p = dest / "bom-draft.csv"
s = p.read_text().replace("JST-XH 5-position, 2.50 mm, horizontal","JST-XH 5-position, 2.50 mm, vertical/top-entry")
s = s.replace("JST-XH 2-position, 2.50 mm, horizontal","JST-XH 2-position, 2.50 mm, vertical/top-entry")
s = s.replace("Mating opening oriented toward enclosure front","Vertical/top-entry through-hole header; mating housing inserts perpendicular to PCB plane")
s = s.replace("Two conductors per button; mating openings toward enclosure front","Two conductors per button; vertical/top-entry; exact mating-housing fit remains to verify")
p.write_text(s)

p = dest / "placement-audit.txt"
s = p.read_text().replace("J2 and J3-J10 remain horizontal/vertical/top-entry JST-XH footprints rotated 180 degrees so mating openings face the enclosure front.",
"J2 and J3-J10 use vertical/top-entry JST-XH through-hole footprints. No right-angle or side-entry headers are used; mating housings insert perpendicular to the PCB plane.")
p.write_text(s)

p = dest / "structural-audit.txt"
p.write_text(p.read_text() + "\nPASS: J2 uses the vertical/top-entry 5-position JST-XH footprint; J3-J10 use vertical/top-entry 2-position JST-XH footprints. No right-angle/side-entry JST headers remain.\n")

p = dest / "requirements.md"
s = p.read_text().replace("**Revision:** 8.13","**Revision:** 8.14").replace("P0.4","P0.5")
s = s.replace("horizontal/right-angle footprints rotated to face the enclosure front","vertical/top-entry through-hole footprints; right-angle headers are prohibited")
s = s.replace("right-angle footprints","vertical/top-entry footprints")
s = s.replace("Packaged the native KiCad project","Committed the native KiCad project files individually")
s += "\n- 8.14 — User explicitly rejected right-angle PCB headers. Updated the joystick and eight button connectors to vertical/top-entry JST-XH through-hole footprints; exact mating-housing fit remains to be verified.\n"
p.write_text(s)

p = dest / "README.md"
s = p.read_text().replace("P0.4","P0.5")
s = s.replace("Nine front-facing JST-XH right-angle headers: joystick 5-pin plus eight button 2-pin headers.",
"Nine vertical/top-entry JST-XH through-hole headers: one 5-pin joystick header plus eight 2-pin button headers. Right-angle/side-entry headers are not used.")
s = s.replace("all JST-XH mating openings face the enclosure front","all JST-XH headers are vertical/top-entry; mating housings plug in perpendicular to the PCB plane")
s += """

## JST-XH connector orientation — P0.5

The joystick and button connectors use vertical/top-entry through-hole JST-XH footprints. No right-angle or side-entry PCB headers are used.

- J2: 5-position JST-XH, 2.50 mm pitch, vertical footprint Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical.
- J3-J10: 2-position JST-XH, 2.50 mm pitch, vertical footprint Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical.

The pin counts and pitch are confirmed project requirements. Exact mating housings, cable orientation, manufacturer part numbers, and enclosure clearance still require physical verification.
"""
p.write_text(s)

p = dest / "validation-status.md"
p.write_text(p.read_text() + """

## Revision P0.5 — vertical JST-XH headers

Replaced all nine right-angle/side-entry JST-XH footprints with vertical/top-entry through-hole JST-XH footprints: one 5-position joystick header and eight 2-position button headers, all 2.50 mm pitch. Connector pad numbers, nets, and board placement coordinates are preserved. Reference designators were moved to the front of the connector row. The board remains unrouted. KiCad ERC/DRC, silkscreen clearance, mating-housing compatibility, cable insertion clearance, and enclosure fit remain unverified. Do not fabricate from this draft.
""")

(dest / "connector-selection.md").write_text("""# JST-XH connector selection — PCB P0.5

- J2: one 5-position JST-XH-compatible header, 2.50 mm pitch, vertical/top-entry through-hole footprint Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical. Pin order: 1 GND, 2 UP, 3 DOWN, 4 LEFT, 5 RIGHT.
- J3-J10: eight individual 2-position JST-XH-compatible headers, 2.50 mm pitch, vertical/top-entry through-hole footprint Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical. Each button uses only its two switch contacts.
- No right-angle or side-entry PCB headers are used.
- The five SNES cable conductors remain direct-soldered to five plated through-holes; no removable SNES cable connector is added.

The pin counts, JST-XH series, and 2.50 mm pitch are confirmed requirements. The vertical/top-entry orientation implements the user's explicit rejection of right-angle PCB headers. Exact mating housings, cable-side pin orientation, manufacturer part numbers, physical fit, and enclosure clearance remain open verification items. The footprint names identify the KiCad standard-library footprints used in this draft; they do not establish that the user's cable housings have been physically verified to mate.
""")

# Ensure all connected pad nets are unchanged.
expected = {}
with (dest / "pin-net-audit.csv").open(newline="") as f:
    for row in csv.DictReader(f):
        if row["Net"] != "NC": expected[(row["Reference"],row["Pin"])] = row["Net"]
actual = {}
for _,_,fp in blocks(board, '(footprint "'):
    rm = re.search(r'\(property "Reference" "([^"]+)"', fp)
    if not rm: continue
    for _,_,pad in blocks(fp, '(pad "'):
        pm = re.search(r'\(pad "([^"]+)"', pad)
        nm = re.search(r'\(net \d+ "([^"]+)"\)', pad)
        if pm and nm: actual[(rm.group(1),pm.group(1))] = nm.group(1)
if any(actual.get(k) != v for k,v in expected.items()) or len(expected) != 82:
    raise ValueError("Pad-to-net audit changed during connector conversion")
if board.count("JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical") != 1 or board.count("JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical") != 8:
    raise ValueError("Wrong vertical JST footprint counts")

# Root requirements register.
p = repo / "requirements.md"
root_req = p.read_text()
if "Revision 8.13 | Status:" not in root_req: raise ValueError("Unexpected root requirements revision")
root_req = root_req.replace(
"Revision 8.13 | Status: KiCad R0.2/P0.4 project archive committed under hardware; reconstructed schematic and unrouted placement draft; KiCad ERC/DRC pending",
"Revision 8.14 | Status: native KiCad project files committed individually under hardware/OpenSNESJoystick; vertical JST-XH headers selected; unrouted placement draft; KiCad ERC/DRC pending")
hw030 = next((x for x in root_req.splitlines() if x.startswith("| HW-030 |")), None)
if not hw030: raise ValueError("HW-030 not found")
if "| HW-031 |" not in root_req:
    root_req = root_req.replace(hw030, hw030 + "\n| HW-031 | Use vertical/top-entry through-hole JST-XH PCB headers; do not use right-angle or side-entry headers | Confirmed | The joystick connector and all eight button connectors are vertical/top-entry JST-XH-compatible through-hole headers at 2.50 mm pitch; no right-angle/side-entry PCB headers are used. Exact mating housings, connector manufacturer part numbers, cable orientation, and physical fit remain to be verified |")
open8 = next((x for x in root_req.splitlines() if x.startswith("| OPEN-008 |")), None)
if not open8: raise ValueError("OPEN-008 not found")
root_req = root_req.replace(open8, "| OPEN-008 | Verify exact JST-XH mating housings, cable-side pin orientation, and physical connector fit | Open; vertical/top-entry 2.50 mm through-hole footprints are selected and right-angle/side-entry headers are explicitly rejected. Confirm exact mating housings, pin orientation, cable bend/plug clearance, and enclosure fit before PCB release |")
open13 = next((x for x in root_req.splitlines() if x.startswith("| OPEN-013 |")), None)
if open13:
    root_req = root_req.replace(open13, "| OPEN-013 | Finalize the exact PCB width and height after schematic capture, component placement, routing, and enclosure fit review | Open; 105 × 75 mm remains provisional. Preserve four mounting holes, the front-side vertical/top-entry JST-XH connector row, and the rear five-hole cable entry while keeping the board compact |")
open16 = next((x for x in root_req.splitlines() if x.startswith("| OPEN-016 |")), None)
if not open16: raise ValueError("OPEN-016 not found")
root_req = root_req.replace(open16, "| OPEN-016 | Create the two-layer KiCad PCB layout from the user-approved schematic; assign and verify through-hole footprints, place the ICs, resistors, capacitors, eight button headers, joystick header, five cable solder holes, and four M3 mounting holes; then route and run PCB design checks | P0.5 native PCB source is committed in hardware/OpenSNESJoystick/OpenSNESJoystick.kicad_pcb at a provisional 105 × 75 mm. All nine JST-XH PCB headers are vertical/top-entry, not right-angle. Preserve approved electrical connectivity, rear cable entry, five-hole cable row, four corner mounting holes, and enclosure/joystick clearances. Routing, KiCad ERC/DRC, exact mating-housing verification, and enclosure interference checks remain open; do not fabricate |")
root_req = root_req.replace("hardware/OpenSNESJoystick_KiCad_R0.2_P0.4.tar.xz","hardware/OpenSNESJoystick/")
root_req = root_req.replace("The editable KiCad project source archive is committed as hardware/OpenSNESJoystick/.","The editable native KiCad project files are committed individually under hardware/OpenSNESJoystick; no archive is required to open the project.")
root_req = root_req.replace("P0.4 compact placement draft is archived in hardware/OpenSNESJoystick/ at a provisional 105 × 75 mm.","P0.5 compact placement draft is committed as hardware/OpenSNESJoystick/OpenSNESJoystick.kicad_pcb at a provisional 105 × 75 mm; all JST-XH headers are vertical/top-entry, not right-angle.")
root_req = root_req.replace("PCB revision P0.4 also carries","PCB revision P0.5 carries")
old = next((x for x in root_req.splitlines() if x.startswith("- 8.13 —")), None)
new = "- 8.14 — Replaced all nine right-angle JST-XH headers with vertical/top-entry through-hole footprints; committed the native KiCad project files individually under hardware/OpenSNESJoystick and removed the archive from the current hardware directory. The 105 × 75 mm PCB remains provisional and unrouted; exact mating-housing fit and KiCad ERC/DRC remain pending."
if old: root_req = root_req.replace(old,new)
else: root_req += "\n" + new + "\n"
p.write_text(root_req)

(hardware / "README.md").write_text("""# OpenSNESJoystick hardware

The editable native KiCad project is stored directly in OpenSNESJoystick/. Open OpenSNESJoystick/OpenSNESJoystick.kicad_pro in KiCad Project Manager. No archive is needed.

The current PCB is P0.5, a provisional 105 × 75 mm placement-only draft. It uses vertical/top-entry JST-XH through-hole headers only; no right-angle/side-entry headers are used. Routing, KiCad ERC/DRC, exact mating-housing verification, and enclosure-fit checks remain pending.

Copyright (c) 2016 Akerasoft. Original project-authored materials are licensed under CC BY 4.0; see the repository-root LICENSE and COPYRIGHT.txt.
""")

archive_path.unlink()
if workflow_path.exists(): workflow_path.unlink()
if self_path.exists(): self_path.unlink()
print("Materialized native KiCad files; 9 JST-XH headers are vertical/top-entry; 82 connected pad nets preserved.")
