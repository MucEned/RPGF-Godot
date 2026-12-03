#!/usr/bin/env python3
"""Kiểm tra tĩnh addon rpg_core (ADR-16, ADR-12). Không cần Godot.

1. Mọi `res://` trong addon phải trỏ vào `res://addons/rpg_core/`, trừ dòng có
   dấu `rpg:allow-external-path` (ví dụ vị trí mặc định của rpg_settings.tres).
2. Mọi `class_name` phải có tiền tố `Rpg`.
3. Không có file nhị phân `.res` / `.scn`.

Cách dùng: python3 tools/smoke_test/static_check.py addons/rpg_core
Mã thoát 0 = sạch, 1 = có lỗi.
"""
import pathlib
import re
import sys

TEXT_EXT = {".gd", ".tscn", ".tres", ".cfg", ".gdshader", ".json"}
RES_RE = re.compile(r"res://[^\s\"')]*")
CLASS_RE = re.compile(r"^\s*class_name\s+(\w+)", re.M)
ALLOW = "rpg:allow-external-path"
PREFIX = "res://addons/rpg_core/"


def main(addon_dir: str) -> int:
    root = pathlib.Path(addon_dir)
    if not root.is_dir():
        print(f"Không tìm thấy thư mục {addon_dir}")
        return 1
    errors = []
    for path in sorted(root.rglob("*")):
        if not path.is_file():
            continue
        if path.suffix in {".res", ".scn"}:
            errors.append(f"{path}: file nhị phân {path.suffix} bị cấm (ADR-12)")
            continue
        if path.suffix not in TEXT_EXT:
            continue
        text = path.read_text(encoding="utf-8")
        for lineno, line in enumerate(text.splitlines(), 1):
            if ALLOW in line:
                continue
            for ref in RES_RE.findall(line):
                if not ref.startswith(PREFIX):
                    errors.append(f"{path}:{lineno}: tham chiếu ra ngoài addon: {ref} (ADR-16)")
        for name in CLASS_RE.findall(text):
            if not name.startswith("Rpg"):
                errors.append(f"{path}: class_name {name} thiếu tiền tố Rpg (ADR-16)")
    for e in errors:
        print(e)
    print(f"static_check: {len(errors)} lỗi")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "addons/rpg_core"))
