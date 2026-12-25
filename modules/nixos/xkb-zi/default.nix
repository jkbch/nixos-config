{
  pkgs,
  ...
}:

let
  xkbZi =
    pkgs.runCommand "xkeyboard-config-zi"
      {
        nativeBuildInputs = [
          pkgs.python3
          pkgs.xkbvalidate
        ];
      }
      ''
        mkdir -p "$out/share/X11/xkb"
        cp -a "${pkgs.xkeyboard_config}/share/X11/xkb/." "$out/share/X11/xkb/"
        chmod -R u+w "$out/share/X11/xkb"

        # Install custom zi symbols and types
        cp "${./symbols/zi}" "$out/share/X11/xkb/symbols/zi"
        cp "${./types/zi}" "$out/share/X11/xkb/types/zi"

        # Patch types/complete, rules/{base,evdev}.xml, and rules/{base,evdev}.lst
        python3 - "$out/share/X11/xkb" <<'EOF'
        import os
        import sys
        import xml.etree.ElementTree as ET

        xkb_dir = sys.argv[1]

        # 1. Include "zi" in types/complete so libxkbcommon resolves custom key types
        types_complete = os.path.join(xkb_dir, "types", "complete")
        with open(types_complete, "r", encoding="utf-8") as f:
            content = f.read()
        if 'include "zi"' not in content:
            idx = content.rfind("};")
            assert idx != -1, "Unexpected types/complete format"
            content = content[:idx] + '    include "zi"\n' + content[idx:]
            with open(types_complete, "w", encoding="utf-8") as f:
                f.write(content)

        # 2. Register zi in rules/base.xml and rules/evdev.xml (skipping symlinks to avoid double-patching)
        for name in ("base.xml", "evdev.xml"):
            path = os.path.join(xkb_dir, "rules", name)
            if not os.path.exists(path) or os.path.islink(path):
                continue
            tree = ET.parse(path)
            root = tree.getroot()
            layout_list = root.find("layoutList")
            assert layout_list is not None, f"Missing layoutList in {name}"
            existing = [
                el.findtext("configItem/name")
                for el in layout_list.findall("layout")
            ]
            if "zi" not in existing:
                layout_el = ET.fromstring("""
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
                """.strip())
                layout_list.append(layout_el)
                ET.indent(tree, space="  ")
                tree.write(path, encoding="utf-8", xml_declaration=True)

        # 3. Register zi in rules/base.lst and rules/evdev.lst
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
        EOF

        # Verify libxkbcommon compiles zi + dk(nodeadkeys) + grp:ctrls_toggle cleanly
        XKB_CONFIG_ROOT="$out/share/X11/xkb" xkbvalidate pc105 "zi,dk" ",nodeadkeys" "grp:ctrls_toggle"
      '';

  xkbDir = "${xkbZi}/share/X11/xkb";

  greeterXkbConfig = pkgs.writeText "cosmic-greeter-xkb-config" ''
    (
        rules: "",
        model: "",
        layout: "zi,dk",
        variant: ",nodeadkeys",
        options: Some("grp:ctrls_toggle"),
        repeat_delay: 600,
        repeat_rate: 25,
    )
  '';
in
{
  # Point NixOS & COSMIC (X11_BASE_RULES_XML) to our custom XKB root
  services.xserver.xkb = {
    dir = xkbDir;
    layout = "zi,dk";
    variant = ",nodeadkeys";
    options = "grp:ctrls_toggle";
  };

  # Ensure libxkbcommon finds zi in both desktop sessions and system services
  environment.variables.XKB_CONFIG_ROOT = xkbDir;
  environment.sessionVariables.XKB_CONFIG_ROOT = xkbDir;
  environment.etc."X11/xkb".source = xkbDir;

  # Ensure cosmic-greeter (greetd) has zi available at login
  systemd.services.greetd.environment = {
    XKB_CONFIG_ROOT = xkbDir;
    X11_BASE_RULES_XML = "${xkbDir}/rules/base.xml";
    X11_EXTRA_RULES_XML = "${xkbDir}/rules/base.extras.xml";
  };

  # Configure cosmic-greeter to default to zi + dk(nodeadkeys) with grp:ctrls_toggle
  systemd.tmpfiles.rules = [
    "d /var/lib/cosmic-greeter/.config 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.config/cosmic 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1 0755 cosmic-greeter cosmic-greeter -"
    "L+ /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1/xkb_config - - - - ${greeterXkbConfig}"
  ];
}
