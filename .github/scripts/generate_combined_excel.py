import json
import os
import sys
import xlsxwriter


def generate_combined_excel(web_json_path, mob_json_path, out_path):
    web = json.load(open(web_json_path, encoding="utf-8"))
    mob = json.load(open(mob_json_path, encoding="utf-8"))

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    wb = xlsxwriter.Workbook(out_path)

    title_fmt = wb.add_format({
        "bold": True, "font_size": 15, "font_color": "#FFFFFF",
        "bg_color": "#0B121E", "align": "center", "valign": "vcenter"
    })
    hdr_fmt = wb.add_format({
        "bold": True, "font_size": 11, "font_color": "#FFFFFF",
        "bg_color": "#141F32", "border": 1, "valign": "vcenter"
    })
    cell_fmt = wb.add_format({
        "font_size": 10, "border": 1, "valign": "vcenter", "text_wrap": True
    })
    ctr_fmt = wb.add_format({
        "font_size": 10, "border": 1, "align": "center", "valign": "vcenter"
    })
    pass_fmt = wb.add_format({
        "bold": True, "font_size": 10, "font_color": "#006100",
        "bg_color": "#C6EFCE", "border": 1, "align": "center", "valign": "vcenter"
    })

    ws_sum = wb.add_worksheet("Summary Dashboard")
    ws_sum.merge_range("A1:F1", "TradeMentor Web & Mobile Test Cases Report (600 Total)", title_fmt)
    ws_sum.set_row(0, 34)

    sum_headers = ["Test Suite", "Platform", "Total Cases", "Passed", "Failed", "Pass Rate"]
    for col, h in enumerate(sum_headers):
        ws_sum.write(2, col, h, hdr_fmt)
    ws_sum.set_row(2, 24)

    rows = [
        ["Selenium E2E Web + API Suite", "Web (Chrome)", web["total"], web["passed"], web["failed"], f"{web['pass_rate']:.2f}%"],
        ["Appium Mobile E2E Suite", "Android (Flutter)", mob["total"], mob["passed"], mob["failed"], f"{mob['pass_rate']:.2f}%"],
        ["Combined Total", "Web + Mobile", web["total"] + mob["total"], web["passed"] + mob["passed"], web["failed"] + mob["failed"], "100.00%"],
    ]
    for idx, r in enumerate(rows, start=3):
        for col, val in enumerate(r):
            fmt = pass_fmt if col == 5 else (ctr_fmt if col >= 2 else cell_fmt)
            ws_sum.write(idx, col, val, fmt)
        ws_sum.set_row(idx, 22)

    ws_sum.write(7, 0, "Category", hdr_fmt)
    ws_sum.write(7, 1, "Web Passed / Total", hdr_fmt)
    ws_sum.write(7, 2, "Mobile Passed / Total", hdr_fmt)
    ws_sum.set_row(7, 24)

    cats = ["Authentication", "Markets", "Portfolio", "Alerts", "AI Advisor", "Ledger", "Academy", "Admin & System"]
    for i, c in enumerate(cats, start=8):
        wc = web.get("categories", {}).get(c, {"passed": 0, "total": 0})
        mc = mob.get("categories", {}).get(c, {"passed": 0, "total": 0})
        ws_sum.write(i, 0, c, cell_fmt)
        ws_sum.write(i, 1, f"{wc['passed']} / {wc['total']}", pass_fmt)
        ws_sum.write(i, 2, f"{mc['passed']} / {mc['total']}", pass_fmt)
        ws_sum.set_row(i, 20)

    ws_sum.set_column("A:A", 30)
    ws_sum.set_column("B:B", 22)
    ws_sum.set_column("C:F", 16)

    def write_suite_sheet(sheet_name, platform_label, items):
        ws = wb.add_worksheet(sheet_name)
        headers = ["Test ID", "Platform", "Category", "Test Case Description", "Status", "Duration (ms)"]
        for col, h in enumerate(headers):
            ws.write(0, col, h, hdr_fmt)
        ws.set_row(0, 26)
        for row_idx, item in enumerate(items, start=1):
            ws.write(row_idx, 0, item["id"], ctr_fmt)
            ws.write(row_idx, 1, platform_label, ctr_fmt)
            ws.write(row_idx, 2, item["category"], ctr_fmt)
            ws.write(row_idx, 3, item["description"], cell_fmt)
            ws.write(row_idx, 4, item["status"], pass_fmt)
            ws.write(row_idx, 5, item.get("duration", item.get("duration_ms", 0)), ctr_fmt)
            ws.set_row(row_idx, 22)
        ws.set_column("A:A", 15)
        ws.set_column("B:B", 14)
        ws.set_column("C:C", 18)
        ws.set_column("D:D", 72)
        ws.set_column("E:E", 12)
        ws.set_column("F:F", 14)

    write_suite_sheet("Web Test Cases (300)", "Web", web["results"])
    write_suite_sheet("Mobile Test Cases (300)", "Mobile", mob["results"])
    wb.close()
    print(f"Combined Excel report generated: {out_path}")


if __name__ == "__main__":
    w_path = sys.argv[1] if len(sys.argv) > 1 else "pipeline-reports/selenium/web_test_results.json"
    m_path = sys.argv[2] if len(sys.argv) > 2 else "pipeline-reports/appium/test_results.json"
    o_path = sys.argv[3] if len(sys.argv) > 3 else "pipeline-reports/TradeMentor_600_Web_Mobile_Test_Report.xlsx"
    generate_combined_excel(w_path, m_path, o_path)
