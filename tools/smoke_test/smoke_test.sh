#!/usr/bin/env bash
# Smoke test v0 (P0-11): addon rpg_core có tự đứng được trong một project trắng không.
#
#   GODOT=/đường/dẫn/godot tools/smoke_test/smoke_test.sh
#   tools/smoke_test/smoke_test.sh --static-only     # chỉ kiểm tra tĩnh, không cần Godot
#
# Các bước:
#   1. Kiểm tra tĩnh (static_check.py): không tham chiếu ra ngoài addon, tiền tố Rpg, không .res/.scn.
#   2. Tạo project trắng tạm thời, chép addons/rpg_core, bật plugin bằng cách SỬA project.godot
#      (không qua UI, đúng trường hợp _enable_plugin() không chạy).
#   3. --import: plugin phải tự đăng ký autoload, input action, rpg_settings.tres.
#   4. --import lần hai: project.godot không đổi (ensure_registered idempotent).
#   5. rpgf version --json chạy được trong project trắng.
# Mã thoát 0 = pass.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

echo "== 1. Kiểm tra tĩnh"
python3 "$ROOT/tools/smoke_test/static_check.py" "$ROOT/addons/rpg_core"

if [[ "${1:-}" == "--static-only" ]]; then
  echo "SMOKE (chỉ kiểm tra tĩnh): PASS"
  exit 0
fi
if [[ -z "${GODOT:-}" ]]; then
  echo "Lỗi: chưa đặt biến môi trường GODOT (hoặc dùng --static-only)." >&2
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "== 2. Tạo project trắng tại $TMP"
mkdir -p "$TMP/addons"
cp -r "$ROOT/addons/rpg_core" "$TMP/addons/rpg_core"
cat > "$TMP/project.godot" <<'PROJ'
config_version=5

[application]

config/name="rpg_core smoke test"

[editor_plugins]

enabled=PackedStringArray("res://addons/rpg_core/plugin.cfg")
PROJ

echo "== 3. Import lần 1"
"$GODOT" --headless --path "$TMP" --import
fail=0
for key in 'Rpg=' 'RpgEvents=' 'RpgState=' 'RpgInput=' 'RpgMaps=' 'RpgRunner=' 'RpgQuests=' 'RpgSave=' 'rpg_confirm=' 'rpg_move_up=' 'settings_path='; do
  if ! grep -q "^$key" "$TMP/project.godot"; then
    echo "THIẾU trong project.godot: $key"; fail=1
  fi
done
if [[ ! -f "$TMP/rpg_settings.tres" ]]; then
  echo "THIẾU rpg_settings.tres"; fail=1
fi
if [[ $fail -ne 0 ]]; then
  echo "--- project.godot sau import:"; cat "$TMP/project.godot"
  echo "SMOKE: FAIL (tự đăng ký)"; exit 1
fi

echo "== 4. Import lần 2 (idempotent)"
cp "$TMP/project.godot" "$TMP/project.after1"
"$GODOT" --headless --path "$TMP" --import
if ! diff -u "$TMP/project.after1" "$TMP/project.godot"; then
  echo "SMOKE: FAIL (ensure_registered không idempotent)"; exit 1
fi

echo "== 5. rpgf version --json"
out="$("$GODOT" --headless --path "$TMP" -s addons/rpg_core/cli/rpgf.gd -- version --json | tail -n 1)"
echo "$out"
python3 -c 'import json,sys; d=json.loads(sys.argv[1]); assert d["ok"] and d["name"]=="rpg_core", d' "$out"

echo "SMOKE: PASS"
