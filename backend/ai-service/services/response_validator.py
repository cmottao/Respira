import json
from typing import Any, Dict

from pydantic import ValidationError

from core.errors import GeminiResponseError
from schemas.conversation import ConversationResponse


def parse_response(payload: str) -> ConversationResponse:
    try:
        data: Dict[str, Any] = json.loads(payload)
    except json.JSONDecodeError as exc:
        raise GeminiResponseError("Invalid JSON response") from exc

    try:
        return ConversationResponse.model_validate(data)
    except ValidationError as exc:
        raise GeminiResponseError("Response schema validation failed") from exc
