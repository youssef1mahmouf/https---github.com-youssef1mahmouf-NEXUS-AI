import json

import requests

from config import (
    ANTHROPIC_API_KEY,
    ANTHROPIC_BASE_URL,
    ANTHROPIC_MODEL,
    GOOGLE_API_KEY,
    GOOGLE_MODEL,
    OPENAI_API_KEY,
    OPENAI_BASE_URL,
    OPENAI_MODEL,
    REQUEST_TIMEOUT,
)


class OpenAIProvider:
    def __init__(self, api_key=None, base_url=None, model=None, timeout=None):
        self.api_key = api_key if api_key is not None else OPENAI_API_KEY
        self.base_url = (base_url or OPENAI_BASE_URL).rstrip("/")
        self.default_model = model or OPENAI_MODEL
        self.timeout = timeout or REQUEST_TIMEOUT

    @property
    def is_configured(self):
        return bool(self.api_key)

    def list_models(self):
        if not self.is_configured:
            return []
        return [self.default_model]

    def chat(self, messages, model=None):
        if not self.is_configured:
            raise RuntimeError("OPENAI_API_KEY is not configured")
        selected = model or self.default_model
        response = requests.post(
            f"{self.base_url}/chat/completions",
            headers={
                "Authorization": f"Bearer {self.api_key}",
                "Content-Type": "application/json",
            },
            json={"model": selected, "messages": messages, "stream": False},
            timeout=self.timeout,
        )
        response.raise_for_status()
        data = response.json()
        choices = data.get("choices") or []
        content = ((choices[0].get("message") or {}).get("content") if choices else None)
        if not content:
            raise RuntimeError("Empty response from OpenAI")
        return content, selected

    def chat_stream(self, messages, model=None):
        if not self.is_configured:
            raise RuntimeError("OPENAI_API_KEY is not configured")
        selected = model or self.default_model
        with requests.post(
            f"{self.base_url}/chat/completions",
            headers={
                "Authorization": f"Bearer {self.api_key}",
                "Content-Type": "application/json",
            },
            json={"model": selected, "messages": messages, "stream": True},
            timeout=self.timeout,
            stream=True,
        ) as response:
            response.raise_for_status()
            for line in response.iter_lines():
                if not line:
                    continue
                text = line.decode("utf-8").strip()
                if not text:
                    continue
                if text.startswith("data: "):
                    text = text[6:]
                if text == "[DONE]":
                    break
                try:
                    data = json.loads(text)
                except json.JSONDecodeError:
                    continue
                choices = data.get("choices") or []
                delta = (choices[0].get("delta") or {}) if choices else {}
                content = delta.get("content")
                if content:
                    yield content


class AnthropicProvider:
    def __init__(self, api_key=None, base_url=None, model=None, timeout=None):
        self.api_key = api_key if api_key is not None else ANTHROPIC_API_KEY
        self.base_url = (base_url or ANTHROPIC_BASE_URL).rstrip("/")
        self.default_model = model or ANTHROPIC_MODEL
        self.timeout = timeout or REQUEST_TIMEOUT

    @property
    def is_configured(self):
        return bool(self.api_key)

    def list_models(self):
        if not self.is_configured:
            return []
        return [self.default_model]

    def chat(self, messages, model=None):
        if not self.is_configured:
            raise RuntimeError("ANTHROPIC_API_KEY is not configured")
        selected = model or self.default_model
        converted = [
            {"role": "assistant" if m["role"] == "assistant" else "user", "content": m["content"]}
            for m in messages
        ]
        response = requests.post(
            f"{self.base_url}/v1/messages",
            headers={
                "x-api-key": self.api_key,
                "anthropic-version": "2023-06-01",
                "Content-Type": "application/json",
            },
            json={"model": selected, "max_tokens": 2048, "messages": converted},
            timeout=self.timeout,
        )
        response.raise_for_status()
        data = response.json()
        blocks = data.get("content") or []
        parts = [b.get("text", "") for b in blocks if b.get("type") == "text"]
        content = "".join(parts)
        if not content:
            raise RuntimeError("Empty response from Anthropic")
        return content, selected

    def chat_stream(self, messages, model=None):
        content, _ = self.chat(messages, model=model)
        yield content


class GoogleProvider:
    def __init__(self, api_key=None, model=None, timeout=None):
        self.api_key = api_key if api_key is not None else GOOGLE_API_KEY
        self.default_model = model or GOOGLE_MODEL
        self.timeout = timeout or REQUEST_TIMEOUT

    @property
    def is_configured(self):
        return bool(self.api_key)

    def list_models(self):
        if not self.is_configured:
            return []
        return [self.default_model]

    def chat(self, messages, model=None):
        if not self.is_configured:
            raise RuntimeError("GOOGLE_API_KEY is not configured")
        selected = model or self.default_model
        contents = [
            {
                "role": "model" if m["role"] == "assistant" else "user",
                "parts": [{"text": m["content"]}],
            }
            for m in messages
        ]
        url = (
            f"https://generativelanguage.googleapis.com/v1beta/models/"
            f"{selected}:generateContent?key={self.api_key}"
        )
        response = requests.post(url, json={"contents": contents}, timeout=self.timeout)
        response.raise_for_status()
        data = response.json()
        candidates = data.get("candidates") or []
        parts = ((candidates[0].get("content") or {}).get("parts") or []) if candidates else []
        content = "".join(p.get("text", "") for p in parts)
        if not content:
            raise RuntimeError("Empty response from Google Gemini")
        return content, selected

    def chat_stream(self, messages, model=None):
        content, _ = self.chat(messages, model=model)
        yield content
