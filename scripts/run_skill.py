#!/usr/bin/env python3
"""Python runner and input validator for ctr-bcc-business-cooperation."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "110",
  "slug": "ctr-bcc-business-cooperation",
  "title": "Soạn thảo Hợp đồng hợp tác kinh doanh (BCC) phân chia doanh thu/lợi nhuận",
  "description": "Soạn thảo Hợp đồng hợp tác kinh doanh (BCC - Business Cooperation Contract) giữa các doanh nghiệp nhằm cùng đầu tư, khai thác dự án và phân chia doanh thu hoặc lợi nhuận mà không thành lập pháp nhân mới theo Luật Đầu tư 2020.",
  "category": "Hợp đồng B2B & Hành chính Nghị định 30/2020",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Các Bên tham gia BCC",
      "detail": "Thông tin pháp nhân, mã số thuế, tỷ lệ góp vốn/tài sản của từng bên."
    },
    {
      "field": "Mục tiêu & Phạm vi dự án BCC",
      "detail": "Tên dự án, địa điểm, thời hạn hợp tác và phạm vi hoạt động."
    },
    {
      "field": "Tài sản/Vốn đóng góp mỗi bên",
      "detail": "Tiền mặt, quyền sử dụng mặt bằng, trang thiết bị, thương hiệu và giá trị định giá quy đổi."
    },
    {
      "field": "Mô hình phân chia kết quả",
      "detail": "Chia doanh thu (Revenue sharing), chia sản phẩm hay chia lợi nhuận sau thuế (Profit sharing)."
    },
    {
      "field": "Bên đại diện hạch toán & Điều hành",
      "detail": "Bên nào đứng tên xuất hóa đơn cho khách hàng, quản lý tài khoản riêng và cơ cấu Ban điều phối."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xác định mô hình BCC và Nghĩa vụ kê khai thuế",
      "actions": [
        "Chọn mô hình phân chia: (1) Chia doanh thu (mỗi bên tự chịu chi phí của mình và xuất hóa đơn phần doanh thu được chia); hoặc (2) Chia lợi nhuận sau thuế (một bên đại diện ghi nhận toàn bộ doanh thu/chi phí, kê khai thuế TNDN rồi chia phần lợi nhuận ròng).",
        "Lưu ý nếu chia lợi nhuận trước thuế: Cần quy định chặt chẽ chứng từ phân bổ doanh thu/chi phí để từng bên tự kê khai thuế TNDN đúng chuẩn Thông tư 78/96."
      ]
    },
    {
      "stepTitle": "Định giá vốn góp và Lịch trình giải ngân",
      "actions": [
        "Liệt kê chi tiết phần đóng góp của từng bên (tiền, mặt bằng, máy móc, bí quyết công nghệ) và thống nhất giá trị quy đổi ra VNĐ để tính tỷ lệ sở hữu/chia sẻ.",
        "Quy định chế tài nếu một bên chậm góp vốn hoặc không bàn giao tài sản đúng hạn (giảm tỷ lệ hưởng lợi nhuận hoặc chấm dứt BCC)."
      ]
    },
    {
      "stepTitle": "Thiết lập cơ chế Quản trị (Ban điều hành) và Minh bạch tài chính",
      "actions": [
        "Thành lập Ban điều phối dự án (gồm đại diện các bên), quy định các quyết định nào cần đa số và quyết định nào cần 100% đồng thuận (như vay vốn, chi vượt ngân sách > 10%).",
        "Mở tài khoản ngân hàng riêng biệt theo dõi dòng tiền dự án và cấp quyền xem sao kê/báo cáo tài chính hàng tháng cho các bên."
      ]
    },
    {
      "stepTitle": "Quy định Phân chia rủi ro lỗ và Xử lý tài sản chung",
      "actions": [
        "Quy định rõ nguyên tắc bù lỗ (theo tỷ lệ góp vốn hay một bên bảo đảm lợi nhuận tối thiểu - lưu ý không trái quy định pháp luật).",
        "Phân biệt tài sản thuộc sở hữu riêng cho mượn/góp quyền sử dụng và tài sản hình thành chung trong quá trình BCC để chia khi thanh lý."
      ]
    },
    {
      "stepTitle": "Thiết kế điều khoản Thoái vốn (Exit) và Giải quyết bế tắc",
      "actions": [
        "Quy định quyền ưu tiên mua lại phần vốn góp (Right of First Refusal) nếu một bên muốn rút khỏi BCC trước hạn.",
        "Thiết lập cơ chế xử lý khi chấm dứt hợp đồng: Thứ tự thanh toán nợ bên thứ ba -> hoàn trả tài sản riêng -> chia tài sản chung và lợi nhuận/lỗ lũy kế."
      ]
    }
  ],
  "rules": [
    "Hạch toán BCC chia lợi nhuận sau thuế: Bên đại diện xuất hóa đơn đầu ra, tập hợp toàn bộ hóa đơn đầu vào hợp lệ, nộp thuế TNDN của dự án, sau đó chuyển khoản phần lợi nhuận sau thuế cho các bên (kèm Biên bản phân chia, không phải xuất hóa đơn cho khoản chia lãi).",
    "Hạch toán BCC chia doanh thu: Bên thu tiền xuất hóa đơn cho khách hàng; các bên còn lại xuất hóa đơn GTGT cho Bên thu tiền tương ứng phần doanh thu được chia.",
    "Nếu có nhà đầu tư nước ngoài tham gia BCC: Bắt buộc làm thủ tục xin cấp Giấy chứng nhận đăng ký đầu tư (IRC) theo Điều 27 Luật Đầu tư 2020."
  ],
  "pitfalls": [
    "Không tách bạch tài khoản ngân hàng và sổ sách kế toán của dự án BCC với hoạt động riêng của bên đại diện, dẫn đến lẫn lộn chi phí và thuế.",
    "Ghi chung chung 'chia lợi nhuận' mà không định nghĩa rõ chi phí được trừ (khấu hao, lương quản lý, chi phí vận hành) và cách xuất hóa đơn.",
    "Quên quy định cách xử lý tài sản đầu tư cố định (nội thất, máy móc) khi dự án chấm dứt sớm."
  ],
  "checklist": [
    "Hợp đồng hợp tác kinh doanh (BCC) chuẩn Luật Đầu tư 2020 và BLDS 2015.",
    "Phụ lục Bảng định giá vốn góp, dự toán ngân sách và cơ chế phân chia doanh thu/lợi nhuận.",
    "Quy chế hoạt động Ban điều phối và kiểm soát tài chính minh bạch.",
    "Hướng dẫn xuất hóa đơn và kê khai thuế tương ứng với mô hình BCC đã chọn."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
