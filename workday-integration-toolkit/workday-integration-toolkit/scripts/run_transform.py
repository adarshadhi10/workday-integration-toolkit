"""Local runner to validate and execute Workday XML -> CSV & JSON XSLT pipelines."""
from pathlib import Path
import json
from lxml import etree

ROOT = Path(__file__).resolve().parent.parent
XML_PATH = ROOT / "samples" / "get_workers_sample.xml"
CSV_XSL = ROOT / "xslt" / "workers_to_vendor_csv.xsl"
JSON_XSL = ROOT / "xslt" / "workers_to_hr_json.xsl"
OUT_DIR = ROOT / "output"


def run_transform(xml_doc, xsl_path: Path) -> str:
    xslt_doc = etree.parse(str(xsl_path))
    transform = etree.XSLT(xslt_doc)
    return str(transform(xml_doc))


def main() -> None:
    OUT_DIR.mkdir(exist_ok=True)
    xml_doc = etree.parse(str(XML_PATH))

    csv_output = run_transform(xml_doc, CSV_XSL)
    (OUT_DIR / "vendor_feed.csv").write_text(csv_output, encoding="utf-8")

    json_output = run_transform(xml_doc, JSON_XSL)
    parsed_json = json.loads(json_output)  # Verify strict JSON validity
    (OUT_DIR / "hr_sync_payload.json").write_text(
        json.dumps(parsed_json, indent=2), encoding="utf-8"
    )

    total_workers = len(parsed_json["workers"])
    active_workers = sum(1 for w in parsed_json["workers"] if w["active"])
    missing_email = sum(1 for w in parsed_json["workers"] if w["email"] is None)

    print(f"Transformed {total_workers} workers ({active_workers} active, {missing_email} missing email).")
    print(f"CSV written to:  {OUT_DIR / 'vendor_feed.csv'}")
    print(f"JSON written to: {OUT_DIR / 'hr_sync_payload.json'}")


if __name__ == "__main__":
    main()
