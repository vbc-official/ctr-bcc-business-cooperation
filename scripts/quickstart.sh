#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="110"
SKILL_SLUG="ctr-bcc-business-cooperation"
REPO_URL="https://github.com/vbc-official/ctr-bcc-business-cooperation.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Các Bên tham gia BCC" "Thông tin pháp nhân, mã số thuế, tỷ lệ góp vốn/tài sản của từng bên."
  printf '  - %s: %s\n' "Mục tiêu & Phạm vi dự án BCC" "Tên dự án, địa điểm, thời hạn hợp tác và phạm vi hoạt động."
  printf '  - %s: %s\n' "Tài sản/Vốn đóng góp mỗi bên" "Tiền mặt, quyền sử dụng mặt bằng, trang thiết bị, thương hiệu và giá trị định giá quy đổi."
  printf '  - %s: %s\n' "Mô hình phân chia kết quả" "Chia doanh thu (Revenue sharing), chia sản phẩm hay chia lợi nhuận sau thuế (Profit sharing)."
  printf '  - %s: %s\n' "Bên đại diện hạch toán & Điều hành" "Bên nào đứng tên xuất hóa đơn cho khách hàng, quản lý tài khoản riêng và cơ cấu Ban điều phối."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Hợp đồng hợp tác kinh doanh (BCC) chuẩn Luật Đầu tư 2020 và BLDS 2015."
  printf '%s\n' "2. [ ] Phụ lục Bảng định giá vốn góp, dự toán ngân sách và cơ chế phân chia doanh thu/lợi nhuận."
  printf '%s\n' "3. [ ] Quy chế hoạt động Ban điều phối và kiểm soát tài chính minh bạch."
  printf '%s\n' "4. [ ] Hướng dẫn xuất hóa đơn và kê khai thuế tương ứng với mô hình BCC đã chọn."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
