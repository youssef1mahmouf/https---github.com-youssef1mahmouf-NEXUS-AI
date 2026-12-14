import os
from pathlib import Path
import sys

import uvicorn

BACKEND_DIR = Path(__file__).resolve().parent / "backend"
os.chdir(BACKEND_DIR)
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8001)
