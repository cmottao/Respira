from __future__ import annotations

import logging
from typing import Any, Dict, List

from google import genai
from google.genai import types

from core.config import settings
from core.errors import GeminiResponseError, GeminiServiceError
from schemas.conversation import ConversationResponse
from services.response_validator import parse_response


logger = logging.getLogger(__name__)


class GeminiClient:
    def __init__(self) -> None:
        self._client = genai.Client(api_key=settings.gemini_api_key)

    def generate(
        self,
        messages: List[Dict[str, Any]],
        response_schema: Dict[str, Any],
    ) -> ConversationResponse:
        response_schema = _sanitize_schema(response_schema)
        for attempt in range(settings.max_retries + 1):
            payload = self._invoke(messages, response_schema)
            try:
                return parse_response(payload)
            except GeminiResponseError:
                if attempt >= settings.max_retries:
                    raise
                messages.append(
                    {
                        "role": "system",
                        "content": "Your last response was invalid. Return only valid JSON that matches the schema.",
                    }
                )
        raise GeminiServiceError("Unreachable")

    def _invoke(self, messages: List[Dict[str, Any]], response_schema: Dict[str, Any]) -> str:
        try:
            result = self._client.models.generate_content(
                model=settings.gemini_model,
                contents=_to_genai_contents(messages),
                config=types.GenerateContentConfig(
                    temperature=settings.gemini_temperature,
                    response_mime_type="application/json",
                    response_schema=response_schema,
                ),
            )
        except Exception as exc:
            logger.exception("Gemini request failed")
            raise GeminiServiceError("Gemini request failed") from exc

        if not result or not result.text:
            raise GeminiServiceError("Gemini returned empty response")

        return result.text


def _to_genai_contents(messages: List[Dict[str, Any]]) -> List[types.Content]:
    contents: List[types.Content] = []
    for message in messages:
        role = message["role"]
        if role == "assistant":
            role = "model"
        contents.append(
            types.Content(
                role=role,
                parts=[types.Part.from_text(message["content"])],
            )
        )
    return contents


def _sanitize_schema(schema: Dict[str, Any]) -> Dict[str, Any]:
    defs = schema.get("$defs", {})

    def resolve(node: Any) -> Any:
        if isinstance(node, dict):
            if "title" in node:
                node = {k: v for k, v in node.items() if k != "title"}
            ref = node.get("$ref")
            if ref and ref.startswith("#/$defs/"):
                key = ref.split("#/$defs/", 1)[1]
                target = defs.get(key)
                if target is None:
                    return node
                return resolve(target)
            return {k: resolve(v) for k, v in node.items() if k != "$defs"}
        if isinstance(node, list):
            return [resolve(item) for item in node]
        return node

    cleaned = resolve(schema)
    if isinstance(cleaned, dict):
        cleaned.pop("$defs", None)
    return cleaned
