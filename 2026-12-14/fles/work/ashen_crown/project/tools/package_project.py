"""Package the current Ashen Crown project and its handoff files."""
from __future__ import annotations

from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile


PROJECT = Path(__file__).resolve().parents[1]
OUTPUTS = PROJECT.parents[2] / "outputs"
ARCHIVE = OUTPUTS / "The_Ashen_Crown_Current_Program.zip"
EXCLUDED_DIRS = {".godot", "validation_logs", "__pycache__", "work"}
EXCLUDED_SUFFIXES = {".log", ".tmp", ".bak", ".pyc"}


def project_files():
    for path in sorted(PROJECT.rglob("*")):
        if not path.is_file():
            continue
        relative = path.relative_to(PROJECT)
        if any(part in EXCLUDED_DIRS for part in relative.parts):
            continue
        # Temporary capture/probe scripts are useful during development, but
        # should not leak into the player-facing archive.
        if path.name.lower().startswith("qa_"):
            continue
        if path.suffix.lower() in EXCLUDED_SUFFIXES:
            continue
        yield path, Path("project") / relative


def main() -> None:
    OUTPUTS.mkdir(parents=True, exist_ok=True)
    handoff = OUTPUTS / "The_Ashen_Crown_Vision_and_Development_Handoff.md"
    continuation = OUTPUTS / "The_Ashen_Crown_Continuation_Notes.md"
    readme = OUTPUTS / "The_Ashen_Crown_Playtest_README.md"
    launcher = OUTPUTS / "The_Ashen_Crown_Playtest.bat"
    tracker = OUTPUTS / "The_Ashen_Crown_Master_Development_Tracker.md"
    with ZipFile(ARCHIVE, "w", compression=ZIP_DEFLATED, compresslevel=6) as archive:
        for source, target in project_files():
            archive.write(source, target.as_posix())
        archive.write(handoff, "DEVELOPMENT_HANDOFF.md")
        archive.write(continuation, "CONTINUATION_NOTES.md")
        archive.write(tracker, "MASTER_DEVELOPMENT_TRACKER.md")
        archive.write(readme, "README.md")
        archive.write(launcher, "The_Ashen_Crown_Playtest.bat")
    print(f"Packaged {ARCHIVE} ({ARCHIVE.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
