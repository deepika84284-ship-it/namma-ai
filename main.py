import importlib.util
import sys
from pathlib import Path

_backend_dir = Path(__file__).resolve().parent / "backend-api"
if str(_backend_dir) not in sys.path:
    sys.path.insert(0, str(_backend_dir))

_spec = importlib.util.spec_from_file_location("backend_main", _backend_dir / "main.py")
if _spec is None or _spec.loader is None:
    raise RuntimeError("Could not load backend-api/main.py")
_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod)
app = _mod.app
