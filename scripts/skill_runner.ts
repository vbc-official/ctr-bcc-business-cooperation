import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
