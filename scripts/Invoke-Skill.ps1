<#
.SYNOPSIS
PowerShell runner for standalone skill repository ctr-bcc-business-cooperation.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ctr-bcc-business-cooperation'
)

$ErrorActionPreference = 'Stop'
$SkillId = '110'
$SkillSlug = 'ctr-bcc-business-cooperation'
$RepoUrl = 'https://github.com/vbc-official/ctr-bcc-business-cooperation.git'

$RequiredInputs = @(
    @{ Field = 'Các Bên tham gia BCC'; Detail = 'Thông tin pháp nhân, mã số thuế, tỷ lệ góp vốn/tài sản của từng bên.' },
    @{ Field = 'Mục tiêu & Phạm vi dự án BCC'; Detail = 'Tên dự án, địa điểm, thời hạn hợp tác và phạm vi hoạt động.' },
    @{ Field = 'Tài sản/Vốn đóng góp mỗi bên'; Detail = 'Tiền mặt, quyền sử dụng mặt bằng, trang thiết bị, thương hiệu và giá trị định giá quy đổi.' },
    @{ Field = 'Mô hình phân chia kết quả'; Detail = 'Chia doanh thu (Revenue sharing), chia sản phẩm hay chia lợi nhuận sau thuế (Profit sharing).' },
    @{ Field = 'Bên đại diện hạch toán & Điều hành'; Detail = 'Bên nào đứng tên xuất hóa đơn cho khách hàng, quản lý tài khoản riêng và cơ cấu Ban điều phối.' }
)
$Checklist = @(
    'Hợp đồng hợp tác kinh doanh (BCC) chuẩn Luật Đầu tư 2020 và BLDS 2015.',
    'Phụ lục Bảng định giá vốn góp, dự toán ngân sách và cơ chế phân chia doanh thu/lợi nhuận.',
    'Quy chế hoạt động Ban điều phối và kiểm soát tài chính minh bạch.',
    'Hướng dẫn xuất hóa đơn và kê khai thuế tương ứng với mô hình BCC đã chọn.'
)

$WorkflowSteps = @(
    @{ Step = 'Xác định mô hình BCC và Nghĩa vụ kê khai thuế'; Actions = @('Chọn mô hình phân chia: (1) Chia doanh thu (mỗi bên tự chịu chi phí của mình và xuất hóa đơn phần doanh thu được chia); hoặc (2) Chia lợi nhuận sau thuế (một bên đại diện ghi nhận toàn bộ doanh thu/chi phí, kê khai thuế TNDN rồi chia phần lợi nhuận ròng).', 'Lưu ý nếu chia lợi nhuận trước thuế: Cần quy định chặt chẽ chứng từ phân bổ doanh thu/chi phí để từng bên tự kê khai thuế TNDN đúng chuẩn Thông tư 78/96.') },
    @{ Step = 'Định giá vốn góp và Lịch trình giải ngân'; Actions = @('Liệt kê chi tiết phần đóng góp của từng bên (tiền, mặt bằng, máy móc, bí quyết công nghệ) và thống nhất giá trị quy đổi ra VNĐ để tính tỷ lệ sở hữu/chia sẻ.', 'Quy định chế tài nếu một bên chậm góp vốn hoặc không bàn giao tài sản đúng hạn (giảm tỷ lệ hưởng lợi nhuận hoặc chấm dứt BCC).') },
    @{ Step = 'Thiết lập cơ chế Quản trị (Ban điều hành) và Minh bạch tài chính'; Actions = @('Thành lập Ban điều phối dự án (gồm đại diện các bên), quy định các quyết định nào cần đa số và quyết định nào cần 100% đồng thuận (như vay vốn, chi vượt ngân sách > 10%).', 'Mở tài khoản ngân hàng riêng biệt theo dõi dòng tiền dự án và cấp quyền xem sao kê/báo cáo tài chính hàng tháng cho các bên.') },
    @{ Step = 'Quy định Phân chia rủi ro lỗ và Xử lý tài sản chung'; Actions = @('Quy định rõ nguyên tắc bù lỗ (theo tỷ lệ góp vốn hay một bên bảo đảm lợi nhuận tối thiểu - lưu ý không trái quy định pháp luật).', 'Phân biệt tài sản thuộc sở hữu riêng cho mượn/góp quyền sử dụng và tài sản hình thành chung trong quá trình BCC để chia khi thanh lý.') },
    @{ Step = 'Thiết kế điều khoản Thoái vốn (Exit) và Giải quyết bế tắc'; Actions = @('Quy định quyền ưu tiên mua lại phần vốn góp (Right of First Refusal) nếu một bên muốn rút khỏi BCC trước hạn.', 'Thiết lập cơ chế xử lý khi chấm dứt hợp đồng: Thứ tự thanh toán nợ bên thứ ba -> hoàn trả tài sản riêng -> chia tài sản chung và lợi nhuận/lỗ lũy kế.') }
)
$Rules = @(
    'Hạch toán BCC chia lợi nhuận sau thuế: Bên đại diện xuất hóa đơn đầu ra, tập hợp toàn bộ hóa đơn đầu vào hợp lệ, nộp thuế TNDN của dự án, sau đó chuyển khoản phần lợi nhuận sau thuế cho các bên (kèm Biên bản phân chia, không phải xuất hóa đơn cho khoản chia lãi).',
    'Hạch toán BCC chia doanh thu: Bên thu tiền xuất hóa đơn cho khách hàng; các bên còn lại xuất hóa đơn GTGT cho Bên thu tiền tương ứng phần doanh thu được chia.',
    'Nếu có nhà đầu tư nước ngoài tham gia BCC: Bắt buộc làm thủ tục xin cấp Giấy chứng nhận đăng ký đầu tư (IRC) theo Điều 27 Luật Đầu tư 2020.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Soạn thảo Hợp đồng hợp tác kinh doanh (BCC) phân chia doanh thu/lợi nhuận'
            Category = 'Hợp đồng B2B & Hành chính Nghị định 30/2020'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
