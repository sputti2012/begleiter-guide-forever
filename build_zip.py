"""Build the installable ZIP from the TOC's file list."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parent
folder = "BegleiterGuide"
toc = root / (folder + ".toc")
files = [toc] + [root / line.strip() for line in toc.read_text(encoding="utf-8").splitlines()
                 if line.strip() and not line.lstrip().startswith("#")]
out = root / "download" / "Begleiter-Guide.zip"
out.parent.mkdir(exist_ok=True)
with ZipFile(out, "w", ZIP_DEFLATED) as z:
    for file in files:
        z.write(file, folder + "/" + file.name)
with ZipFile(out) as z:
    assert z.testzip() is None
    assert all(z.read(folder + "/" + f.name) == f.read_bytes() for f in files)
