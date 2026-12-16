from pathlib import Path
from zipfile import ZipFile
import xml.etree.ElementTree as ET

source = Path(r"C:\Users\aaron\Downloads\The_Ashen_Crown_Master_Vision_and_Production_Bible.docx")
ns = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
with ZipFile(source) as docx:
    root = ET.fromstring(docx.read("word/document.xml"))
for paragraph in root.iter(ns + "p"):
    text = "".join(node.text or "" for node in paragraph.iter(ns + "t"))
    if not text.strip():
        continue
    style = ""
    ppr = paragraph.find(ns + "pPr")
    if ppr is not None:
        style_node = ppr.find(ns + "pStyle")
        if style_node is not None:
            style = style_node.get(ns + "val", "")
    print(f"[{style}] {text}")
