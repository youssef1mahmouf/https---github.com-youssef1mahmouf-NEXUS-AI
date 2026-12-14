from unittest.mock import patch

import main
from fastapi.testclient import TestClient

client = TestClient(main.app)


def test_health_includes_model():
    r = client.get("/health")
    assert r.status_code == 200
    data = r.json()
    assert data["status"] == "ok"
    assert "model" in data
    assert "provider" in data


def test_chat_empty_message_rejected():
    r = client.post("/chat", json={"message": "   "})
    assert r.status_code == 400


def test_chat_returns_reply():
    with patch("main.ai.chat", return_value=("Hello from AI", "qwen3:4b")):
        r = client.post("/chat", json={"message": "hi", "conversation_id": "c1"})
    assert r.status_code == 200
    data = r.json()
    assert data["reply"] == "Hello from AI"
    assert data["conversation_id"] == "c1"
    assert data["model"] == "qwen3:4b"


def test_chat_stream_empty_message_rejected():
    r = client.post("/chat/stream", json={"message": "   "})
    assert r.status_code == 400


def test_chat_stream_emits_sse_chunks_and_done():
    with patch("main.ai.chat_stream", return_value=iter(["Hello ", "world"])):
        r = client.post("/chat/stream", json={"message": "hi", "conversation_id": "c1"})
    assert r.status_code == 200
    assert r.headers["content-type"].startswith("text/event-stream")
    assert '"reply": "Hello "' in r.text
    assert '"reply": "world"' in r.text
    assert "data: [DONE]" in r.text


def test_chat_stream_emits_error_event_on_failure():
    def failing_stream(*_args, **_kwargs):
        raise RuntimeError("backend down")
        yield ""  # pragma: no cover

    with patch("main.ai.chat_stream", side_effect=failing_stream):
        r = client.post("/chat/stream", json={"message": "hi"})
    assert r.status_code == 200
    assert '"error": "backend down"' in r.text


def test_upload_rejects_empty():
    r = client.post("/upload", files={"file": ("empty.txt", b"", "text/plain")})
    assert r.status_code == 400


def test_upload_rejects_oversized(monkeypatch, tmp_path):
    monkeypatch.setattr(main, "UPLOAD_DIR", str(tmp_path))
    monkeypatch.setattr(main, "MAX_UPLOAD_BYTES", 4)
    r = client.post("/upload", files={"file": ("big.txt", b"12345", "text/plain")})
    assert r.status_code == 413


def test_upload_stores_file_and_sanitizes_filename(monkeypatch, tmp_path):
    monkeypatch.setattr(main, "UPLOAD_DIR", str(tmp_path))
    r = client.post("/upload", files={"file": ("../../a b.txt", b"hello", "text/plain")})
    assert r.status_code == 200
    data = r.json()
    assert data["filename"] == "a_b.txt"
    assert data["size"] == 5
    stored = list(tmp_path.iterdir())
    assert len(stored) == 1
    assert stored[0].read_bytes() == b"hello"


def test_models_endpoint():
    with patch("main.ai.list_models", return_value=["qwen3:4b"]):
        r = client.get("/models")
    assert r.status_code == 200
    assert r.json()["models"] == ["qwen3:4b"]
