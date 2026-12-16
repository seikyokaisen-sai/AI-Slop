"""Prepare three selected Quaternius CC0 animals for The Ashen Crown.

Source files are staged individually in work/quaternius_animals. This script
does not download or unpack the whole pack. It changes only material tints and
the three locomotion clip names consumed by the game's fauna controller.
"""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "work" / "quaternius_animals"
DESTINATION = ROOT / "characters" / "quaternius"

ASSETS = {
    "Alpaca.gltf": {
        "output": "sunmere_dusk_wool_alpaca.gltf",
        "materials": {
            "Main": (0.17, 0.14, 0.105),
            "Main_Light": (0.31, 0.25, 0.18),
        },
    },
    "Bull.gltf": {
        "output": "sunmere_longhorn_bull.gltf",
        "materials": {
            "Main": (0.12, 0.095, 0.066),
            "Main_Light": (0.25, 0.19, 0.125),
            "Horns": (0.34, 0.31, 0.24),
        },
    },
    "Husky.gltf": {
        "output": "highcrown_wickrunner_husky.gltf",
        "materials": {
            "Material": (0.105, 0.125, 0.14),
            "Material.001": (0.28, 0.32, 0.34),
            "Material.003": (0.62, 0.65, 0.66),
        },
    },
}

CLIP_NAMES = {"idle": "idle", "walk": "walk", "gallop": "run", "run": "run"}


def transform(source_path: Path, output_path: Path, material_tints: dict[str, tuple[float, float, float]]) -> None:
    document = json.loads(source_path.read_text(encoding="utf-8"))
    touched: set[str] = set()
    for material in document.get("materials", []):
        name = material.get("name", "")
        if name not in material_tints:
            continue
        pbr = material.setdefault("pbrMetallicRoughness", {})
        prior = pbr.get("baseColorFactor", [1.0, 1.0, 1.0, 1.0])
        pbr["baseColorFactor"] = [*material_tints[name], prior[3] if len(prior) > 3 else 1.0]
        touched.add(name)
    missing = set(material_tints) - touched
    if missing:
        raise ValueError(f"{source_path.name} is missing expected materials: {sorted(missing)}")

    normalized: set[str] = set()
    for animation in document.get("animations", []):
        original = animation.get("name", "")
        canonical = CLIP_NAMES.get(original.casefold())
        if canonical is not None:
            if canonical in normalized:
                continue
            animation["name"] = canonical
            normalized.add(canonical)
    if normalized != {"idle", "walk", "run"}:
        raise ValueError(f"{source_path.name} is missing an idle, walk, or gallop/run clip: {sorted(normalized)}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(json.dumps(document, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")
    print(f"{output_path.relative_to(ROOT)}: {output_path.stat().st_size:,} bytes; canonical clips idle/walk/run")


def main() -> None:
    for source_name, spec in ASSETS.items():
        source_path = SOURCE / source_name
        if not source_path.is_file():
            raise FileNotFoundError(f"Stage the selected official glTF here first: {source_path}")
        transform(source_path, DESTINATION / spec["output"], spec["materials"])


if __name__ == "__main__":
    main()
