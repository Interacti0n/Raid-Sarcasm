"""Build the installable ZIP from the addon's manifest, then read it back."""
from hashlib import sha256
from pathlib import Path, PurePosixPath
import re
import xml.etree.ElementTree as ET
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
NAME = "RaidSarcasm"
DEST = ROOT / "build" / (NAME + ".zip")


def manifest():
    toc_name = NAME + ".toc"
    toc = (ROOT / toc_name).read_text(encoding="utf-8-sig")
    version = re.search(r"^## Version: ([^\s]+)$", toc, re.M).group(1)
    if f"**{version}**" not in (ROOT / "README.md").read_text(encoding="utf-8"):
        raise ValueError("README version mismatch")
    if f"## {version} -" not in (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"):
        raise ValueError("Changelog version mismatch")
    files = [toc_name, "Bindings.xml"]
    for raw in toc.splitlines():
        if not raw or raw.startswith("#"):
            continue
        path = raw.replace("\\", "/")
        if not re.fullmatch(r"(?:Locales/)?[a-zA-Z]+\.lua", path) or path in files:
            raise ValueError(f"Unexpected manifest entry {raw!r}")
        files.append(path)
    if set(files[2:]) != {p.relative_to(ROOT).as_posix()
                         for pattern in ("*.lua", "Locales/*.lua") for p in ROOT.glob(pattern)}:
        raise ValueError("Manifest/runtime mismatch")
    bindings = ET.parse(ROOT / "Bindings.xml").getroot()
    keys = [b.attrib["name"] for b in bindings.findall("Binding")]
    if keys != ["RAIDSARCASM_MENU", "RAIDSARCASM_FAVORITES", "RAIDSARCASM_RECENT"]:
        raise ValueError("Unexpected key bindings")
    payload = {}
    for file in files:
        source = ROOT / file
        if source.resolve() != source or not source.is_file():
            raise ValueError(f"Invalid source {source}")
        data = source.read_bytes()
        data.decode("utf-8-sig")
        payload[str(PurePosixPath(NAME, file))] = data
    return version, payload


def main():
    version, files = manifest()
    DEST.parent.mkdir(exist_ok=True)
    if DEST.parent.resolve() != DEST.parent or DEST.is_symlink():
        raise ValueError("Unexpected build path")
    with ZipFile(DEST, "w") as archive:
        for name, data in files.items():
            entry = ZipInfo(name)
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, data, compress_type=ZIP_DEFLATED)
    with ZipFile(DEST) as archive:
        if archive.namelist() != list(files) or archive.testzip() is not None:
            raise ValueError("Invalid archive")
        for name, data in files.items():
            if archive.read(name) != data:
                raise ValueError(f"Archive mismatch for {name}")
    print(f"{version} | {len(files)} runtime files | {DEST.stat().st_size} bytes")
    print(f"SHA256 {sha256(DEST.read_bytes()).hexdigest()}")


if __name__ == "__main__":
    main()
