import json
from unittest.mock import MagicMock, patch

import ai
from ollama_provider import OllamaProvider


def test_list_models_mocked():
    provider = OllamaProvider(base_url="http://example", timeout=5)
    resp = MagicMock()
    resp.json.return_value = {"models": [{"name": "qwen3:4b"}, {"name": "qwen3:0.6b"}]}
    resp.raise_for_status.return_value = None
    with patch("ollama_provider.requests.get", return_value=resp):
        assert provider.list_models() == ["qwen3:4b", "qwen3:0.6b"]


def test_chat_mocked():
    provider = OllamaProvider(base_url="http://example", timeout=5)
    resp = MagicMock()
    resp.json.return_value = {"message": {"content": "hi there"}}
    resp.raise_for_status.return_value = None
    with patch("ollama_provider.requests.post", return_value=resp):
        reply, model = provider.chat([{"role": "user", "content": "hi"}])
    assert reply == "hi there"
    assert model == provider.default_model


def test_chat_stream_mocked():
    provider = OllamaProvider(base_url="http://example", timeout=5)
    resp = MagicMock()
    resp.__enter__.return_value = resp
    resp.__exit__.return_value = False
    resp.raise_for_status.return_value = None
    resp.iter_lines.return_value = [
        json.dumps({"message": {"content": "Hel"}}).encode("utf-8"),
        json.dumps({"message": {"content": "lo!"}}).encode("utf-8"),
        b"",
    ]
    with patch("ollama_provider.requests.post", return_value=resp):
        chunks = list(provider.chat_stream([{"role": "user", "content": "hi"}]))
    assert chunks == ["Hel", "lo!"]


def test_ai_auto_failover():
    with (
        patch.object(ai._provider, "chat", side_effect=RuntimeError("ollama down")),
        patch.object(ai._openai, "api_key", "test-key"),
        patch.object(ai._openai, "chat", return_value=("from openai", "gpt-4o-mini")),
    ):
        reply, model = ai.chat([{"role": "user", "content": "hi"}], provider="auto")
    assert reply == "from openai"
    assert model == "gpt-4o-mini"
