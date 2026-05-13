"""Load Supabase credentials + optional GModel `.env` for inference scripts and workers."""

from __future__ import annotations

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def load_optional_dotenv(path: Path) -> None:
    if not path.is_file():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        t = line.strip()
        if not t or t.startswith("#") or "=" not in t:
            continue
        k, v = t.split("=", 1)
        k, v = k.strip(), v.strip().strip('"').strip("'")
        if k:
            os.environ.setdefault(k, v)


def load_admin_supabase_env(root: Path = ROOT) -> None:
    env_path = root.parent / "Wild Guard AI - ADMIN" / ".env"
    if not env_path.is_file():
        return
    for line in env_path.read_text(encoding="utf-8").splitlines():
        t = line.strip()
        if not t or t.startswith("#") or "=" not in t:
            continue
        k, v = t.split("=", 1)
        k, v = k.strip(), v.strip().strip('"').strip("'")
        if k == "VITE_SUPABASE_URL":
            os.environ.setdefault("SUPABASE_URL", v)
        elif k == "SUPABASE_SERVICE_ROLE_KEY":
            os.environ.setdefault("SUPABASE_SERVICE_ROLE_KEY", v)


def load_gmodel_inference_env(root: Path = ROOT) -> None:
    """Admin `.env` first, then optional `GModel/.env` (setdefaults only)."""
    load_admin_supabase_env(root)
    load_optional_dotenv(root / ".env")


def resolve_model_path() -> Path:
    if str(ROOT) not in sys.path:
        sys.path.insert(0, str(ROOT))
    from training import config

    return Path(
        os.environ.get(
            "GUNSHOT_MODEL_PATH",
            str(config.DEFAULT_EXPORT_DIR / "model_final.keras"),
        )
    )


def ensure_keras_model() -> None:
    """Exit with a clear message if the Keras model file is missing."""
    mp = resolve_model_path()
    if mp.is_file():
        return
    print("Keras model not found:")
    print(f"  {mp.resolve()}")
    print("Train and export, for example:")
    print("  python -m training.train --epochs 80 --batch-size 32 --export-dir exports/gunshot_cnn")
    print("Or set GUNSHOT_MODEL_PATH to your model_final.keras.")
    sys.exit(3)
