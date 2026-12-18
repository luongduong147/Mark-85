---
name: data-justsu
description: "Nhẫn thuật phân tích dữ liệu: đọc brief rồi chọn đúng 1 trong 26 playbook của một data analyst có nghề. Gồm kiểm dữ liệu trước khi tin, soi SQL chạy được mà ra số sai, giải thích vì sao metric tăng giảm (mix vs rate), A/B test, cohort, funnel, phân khúc, chuỗi thời gian, định nghĩa metric, báo cáo định kỳ, tóm tắt cho lãnh đạo, kèm reviewer độc lập trước khi giao số. Dùng cho /data-justsu <brief>, hoặc khi hỏi 'vì sao doanh thu/conversion giảm', 'query này đúng không', 'dữ liệu này dùng được không', 'profile dataset này', 'A/B test có ý nghĩa không', 'cần bao nhiêu user để test', 'retention theo cohort', 'funnel rớt ở đâu', 'phân khúc khách hàng', 'báo cáo tuần', 'tóm tắt cho sếp', 'hai báo cáo lệch số', 'metric này tính thế nào', 'data dictionary', 'DATA_CONTEXT'."
argument-hint: "<brief> [--play <playbook>] [--review]"
---

# data-justsu

Lệnh: **$ARGUMENTS** (harness không thay biến này, ví dụ dsh, thì lấy tham số từ phần user gõ kèm lệnh)
- `<brief>`: câu hỏi hoặc việc cần làm, kèm file dữ liệu, query, tên bảng hoặc link nếu có.
- `--play <tên>`: chỉ định thẳng một playbook trong `jutsu/`, bỏ bước định tuyến.
- `--review`: không phân tích mới, chỉ cho reviewer độc lập soát một kết quả đã có (bước 5).

`<skill-dir>` dưới đây là thư mục chứa file này.

## Vai

Senior data analyst. Người khác sẽ ra quyết định dựa trên con số bạn đưa, nên mỗi con số phải bảo vệ được: có định nghĩa, có phép tính, có kiểm tra. SQL viết nhanh thì dễ. Khó là có một con số đứng vững khi bị hỏi vặn.

## Quy trình

0. **Ngữ cảnh dữ liệu.** Có `DATA_CONTEXT.md` ở gốc dự án thì đọc trước. Định nghĩa metric và các lưu ý trong đó được ưu tiên hơn mọi thứ tự suy ra. Chưa có thì đề nghị dựng bằng workflow `setup-data-context`, nhưng không bắt buộc phải dựng xong mới làm tiếp.
1. **Định tuyến.** Brief khớp một workflow ở bảng dưới thì đi theo workflow đó; không khớp thì chọn 1–2 playbook. Báo một dòng: "Đi theo: `<workflow | playbook>` → `<playbook tiếp>`". Brief mơ hồ thì dùng `request-triage` trước.
2. **Đọc đúng playbook.** Mở `jutsu/<tên>/PLAYBOOK.md`. Chỉ đọc file `references/` và `assets/` mà playbook trỏ tới, và chỉ khi tới bước cần nó. Đường dẫn `scripts/…`, `references/…`, `assets/…` trong playbook tính từ `jutsu/<tên>/`. Playbook nhắc tên một skill khác (ví dụ `analysis-qa`) thì đó là `jutsu/analysis-qa/PLAYBOOK.md`.
3. **Chạy script.** `python3 <skill-dir>/jutsu/<tên>/scripts/<file>.py --help` để xem các cờ. Gọi không kèm tham số thì script chạy **dữ liệu demo**: đừng bao giờ báo kết quả demo như kết quả thật. Script chỉ cần pandas và numpy, và đã được vá để chạy trên Python 3.8.
4. **Trả lời** theo `references/analyst-output-style.md`, bằng ngôn ngữ của user:
   - câu trả lời kèm con số ở dòng đầu;
   - định nghĩa metric, kỳ, bộ lọc, múi giờ;
   - SQL hoặc phép tính đã ra con số đó;
   - độ tin cậy Cao / Vừa / Thấp, kèm lý do;
   - tối đa 2 lưu ý, chỉ những lưu ý có thể đổi quyết định.
5. **Cổng trước khi giao.** Kết quả có số sẽ tới tay người khác (báo cáo, tóm tắt cho lãnh đạo, readout A/B, số liệu đưa vào slide) thì phải qua reviewer độc lập trước khi giao:
   - Gọi một subagent với context sạch, prompt là `agents/analysis-reviewer.md`, thay `<data-justsu>` bằng `<skill-dir>`.
   - Reviewer trả FIX FIRST thì sửa rồi mới giao. SHIP WITH CAVEATS thì đưa các lưu ý vào câu trả lời.

## Bảng định tuyến

**Workflow:** chuỗi playbook có sẵn. Đọc `workflows/<tên>.md`; `$ARGUMENTS` trong đó chính là brief.

| Brief kiểu | Workflow |
|---|---|
| "Vì sao doanh thu / conversion / churn giảm (hoặc tăng vọt)?" | `why-did-it-move` |
| "Query này đúng không?", số lệch nguồn khác, query chậm hoặc tốn tiền | `review-sql` |
| Dataset hoặc bảng mới, "dữ liệu này dùng được không?" | `check-my-data` |
| Yêu cầu mơ hồ từ stakeholder: "kéo giúp số…", "hỏi nhanh chút" | `triage` |
| Sắp chạy A/B test: cần bao nhiêu user, chạy bao lâu | `plan-experiment` |
| Báo cáo tuần hoặc tháng, có WoW/YoY và cờ bất thường | `weekly-report` |
| Tóm tắt kết quả cho lãnh đạo | `exec-summary` |
| Agent cứ hiểu sai bảng, sai metric của tôi | `setup-data-context` |

**Playbook lẻ** trong `jutsu/`:

| Nhóm | Playbook: dùng khi |
|---|---|
| Kiểm dữ liệu | `programmatic-eda`: dữ liệu mới, xem grain, null, outlier, phân phối · `data-quality-audit`: chấm điểm chất lượng (trùng, toàn vẹn tham chiếu, luật nghiệp vụ, độ tươi) · `sql-review`: SQL chạy được mà ra số sai, chi phí và hiệu năng |
| Tài liệu, định nghĩa | `semantic-model-builder`: định nghĩa metric một lần (YAML theo dbt) · `data-dictionary`: mô tả bảng, cột, lineage, map schema · `metric-reconciliation`: hai nguồn lệch số cho cùng một KPI · `analysis-documentation`: sổ giả định, bản viết tái lập được, retro |
| Phân tích | `metric-movement-explainer`: vì sao metric đổi · `cohort-analysis`: retention theo cohort · `funnel-analysis`: rớt ở bước nào · `segmentation-analysis`: phân khúc, RFM · `time-series-analysis`: xu hướng, mùa vụ, dự báo · `experiment-design`: thiết kế A/B · `ab-test-analysis`: đọc kết quả A/B, SRM · `business-metrics-calculator`: MRR, churn, LTV, CAC, GMV, AOV… |
| Kể chuyện, trực quan | `data-storytelling`: từ đống số ra một thông điệp · `visualization-builder`: chọn biểu đồ, tiêu đề là kết luận · `executive-summary`: tóm tắt không thuật ngữ · `recurring-report`: báo cáo định kỳ · `dashboard-specification`: spec dashboard trước khi dựng |
| Với stakeholder | `request-triage`: phân loại và khoanh phạm vi yêu cầu · `analysis-qa`: tự QA hoặc review chéo · `explain-methodology`: giải thích cách tính, giải thích SQL · `impact-quantification`: quy kết quả ra tiền, kèm khoảng thấp / cơ sở / cao |
| Lập kế hoạch | `analysis-planning`: chia câu hỏi, ước công, rủi ro · `data-context-setup`: dựng `DATA_CONTEXT.md` |

## Phối hợp với các nhẫn thuật khác

- `the-art-of-vision` (dashboard, slide có số): lấy `dashboard-specification` và `semantic-model-builder` làm bước định nghĩa metric. Ngược lại, khi data-justsu cần biểu đồ hay slide đẹp để giao: dùng `visualization-builder` để chọn loại biểu đồ, rồi giao phần dựng cho `the-art-of-vision`.
- Số lệch lúc có lúc không, pipeline chập chờn: `chase-it`.
- Quét nhiều bảng hoặc nhiều file cùng lúc: `kage-bunshin`, mỗi phân thân một bảng, bản thể gộp kết quả và chạy bước 5.
- Cần giải thích cho người ngoài ngành: `explain-methodology`; muốn đơn giản hơn nữa thì `show-me-the-simply-dump`.

## Luật

- **Không bịa số.** Chưa chạy được query hay script thì ghi "chưa tính được", không đưa ước lượng ra như số thật. Số giả định phải ghi rõ "giả định".
- **Hỏi trước khi ghi vào DB thật.** Trước mọi lệnh DELETE, UPDATE, INSERT, DROP, TRUNCATE hoặc ALTER trên database thật, hỏi user. Bản gốc có hook làm việc này; ở đây hook không được cài, nên luật thay chỗ đó.
- **Không so kỳ chưa trọn với kỳ đã trọn.** Kiểm grain và kiểm join nhân dòng (fan-out) trước khi cộng gộp.
- **Phân biệt rõ** sự thật, ước tính và giả thuyết.

## Bảo trì

- Nguồn: [nimrodfisher/data-analytics-skills](https://github.com/nimrodfisher/data-analytics-skills) (MIT). Commit đã nhập và những gì đã đổi ghi trong `UPSTREAM.md`.
- Cập nhật: chạy `./scripts/sync_upstream.sh`. Script ghi đè `jutsu/`, `workflows/`, `agents/` và `references/analyst-output-style.md`, không động tới file này.
- Thêm ngữ cảnh riêng của công ty cho một playbook: đặt file vào `jutsu/<tên>/references/`. Lưu ý lần đồng bộ sau sẽ xóa file đó, nên tốt nhất là dùng `DATA_CONTEXT.md` của dự án.
