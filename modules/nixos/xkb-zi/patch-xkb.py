"""Register custom 'zi' XKB layout and key types in a writable xkeyboard-config tree."""

import os
import sys
import xml.etree.ElementTree as ET


def patch_types_complete(xkb_dir: str) -> None:
    """Include 'zi' in types/complete so libxkbcommon resolves custom key types."""
    types_complete = os.path.join(xkb_dir, "types", "complete")
    with open(types_complete, "r", encoding="utf-8") as f:
        content = f.read()
    if 'include "zi"' not in content:
        idx = content.rfind("};")
        assert idx != -1, "Unexpected types/complete format"
        content = content[:idx] + '    include "zi"\n' + content[idx:]
        with open(types_complete, "w", encoding="utf-8") as f:
            f.write(content)


def patch_rules_xml(xkb_dir: str) -> None:
    """Register 'zi' in rules/base.xml and rules/evdev.xml (skipping symlinks)."""
    for name in ("base.xml", "evdev.xml"):
        path = os.path.join(xkb_dir, "rules", name)
        if not os.path.exists(path) or os.path.islink(path):
            continue
        tree = ET.parse(path)
        root = tree.getroot()
        layout_list = root.find("layoutList")
        assert layout_list is not None, f"Missing layoutList in {name}"
        existing = [
            el.findtext("configItem/name") for el in layout_list.findall("layout")
        ]
        if "zi" not in existing:
            layout_el = ET.fromstring(
                """
                <layout>
                  <configItem>
                    <name>zi</name>
                    <shortDescription>zi</shortDescription>
                    <description>Cetti's layout</description>
                    <languageList>
                      <iso639Id>eng</iso639Id>
                      <iso639Id>dan</iso639Id>
                    </languageList>
                  </configItem>
                  <variantList />
                </layout>
                """.strip()
            )
            layout_list.append(layout_el)
            ET.indent(tree, space="  ")
            tree.write(path, encoding="utf-8", xml_declaration=True)


def patch_rules_lst(xkb_dir: str) -> None:
    """Register 'zi' in rules/base.lst and rules/evdev.lst (skipping symlinks)."""
    for name in ("base.lst", "evdev.lst"):
        path = os.path.join(xkb_dir, "rules", name)
        if not os.path.exists(path) or os.path.islink(path):
            continue
        with open(path, "r", encoding="utf-8") as f:
            lines = f.readlines()
        if not any(line.startswith("  zi ") for line in lines):
            out_lines = []
            inserted = False
            for line in lines:
                out_lines.append(line)
                if not inserted and line.strip() == "! layout":
                    out_lines.append("  zi              Cetti's layout\n")
                    inserted = True
            assert inserted, f"Missing '! layout' section in {name}"
            with open(path, "w", encoding="utf-8") as f:
                f.writelines(out_lines)


def main() -> None:
    xkb_dir = sys.argv[1]
    patch_types_complete(xkb_dir)
    patch_rules_xml(xkb_dir)
    patch_rules_lst(xkb_dir)


if __name__ == "__main__":
    main()
