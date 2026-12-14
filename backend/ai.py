from cloud_providers import AnthropicProvider, GoogleProvider, OpenAIProvider
from config import AI_PROVIDER, DEFAULT_MODEL, OLLAMA_BASE_URL, REQUEST_TIMEOUT
from ollama_provider import OllamaProvider

_provider = OllamaProvider(
    base_url=OLLAMA_BASE_URL,
    model=DEFAULT_MODEL,
    timeout=REQUEST_TIMEOUT,
)
_openai = OpenAIProvider(timeout=REQUEST_TIMEOUT)
_anthropic = AnthropicProvider(timeout=REQUEST_TIMEOUT)
_google = GoogleProvider(timeout=REQUEST_TIMEOUT)

_PROVIDERS = {
    "ollama": _provider,
    "openai": _openai,
    "anthropic": _anthropic,
    "google": _google,
}


def _resolve_provider_order(provider=None):
    name = (provider or AI_PROVIDER or "ollama").lower()
    if name == "auto":
        order = ["ollama"]
        if _openai.is_configured:
            order.append("openai")
        if _anthropic.is_configured:
            order.append("anthropic")
        if _google.is_configured:
            order.append("google")
        return order
    if name not in _PROVIDERS:
        raise ValueError(f"Unsupported AI provider: {name}")
    return [name]


def _resolve_ollama_model(model=None):
    if model:
        return model
    try:
        installed = _provider.list_models()
    except Exception:
        return None
    if installed and DEFAULT_MODEL not in installed:
        return installed[0]
    return None


def list_models(provider=None):
    order = _resolve_provider_order(provider)
    models = []
    last_exc = None
    for name in order:
        try:
            for item in _PROVIDERS[name].list_models():
                if item not in models:
                    models.append(item)
        except Exception as exc:
            last_exc = exc
            if len(order) == 1:
                raise
    if not models and last_exc is not None:
        raise last_exc
    return models


def chat(messages, model=None, provider=None):
    order = _resolve_provider_order(provider)
    last_exc = None
    for name in order:
        try:
            selected_model = _resolve_ollama_model(model) if name == "ollama" else model
            return _PROVIDERS[name].chat(messages, model=selected_model)
        except Exception as exc:
            last_exc = exc
            if len(order) == 1:
                raise
    raise last_exc


def chat_stream(messages, model=None, provider=None):
    order = _resolve_provider_order(provider)
    last_exc = None
    for name in order:
        try:
            selected_model = _resolve_ollama_model(model) if name == "ollama" else model
            yield from _PROVIDERS[name].chat_stream(messages, model=selected_model)
            return
        except Exception as exc:
            last_exc = exc
            if len(order) == 1:
                raise
    if last_exc is not None:
        raise last_exc
