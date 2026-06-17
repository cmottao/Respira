from pathlib import Path

from fastapi import APIRouter, HTTPException

from core.errors import GeminiResponseError, GeminiServiceError
from schemas.conversation import ConversationRequest, ConversationResponse
from schemas.enums import ConversationStage
from services.gemini_client import GeminiClient
from services.prompt_builder import (
    build_context_payload,
    build_messages,
    infer_stage_from_history,
)

router = APIRouter(prefix="/conversation", tags=["conversation"])

PROMPT_PATH = Path(__file__).resolve().parents[1] / "prompts" / "system_prompt.txt"


gemini_client = GeminiClient()


@router.post("/message", response_model=ConversationResponse)
async def send_message(payload: ConversationRequest) -> ConversationResponse:
    system_prompt = PROMPT_PATH.read_text(encoding="utf-8")
    stage = _resolve_stage(payload)
    context_payload = build_context_payload(payload.child, payload.consultation, stage)
    messages = build_messages(
        system_prompt=system_prompt,
        context_payload=context_payload,
        chat_history=payload.chat_history,
        user_message=payload.user_message,
    )

    response_schema = ConversationResponse.model_json_schema()

    try:
        return gemini_client.generate(messages, response_schema)
    except GeminiResponseError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc
    except GeminiServiceError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc


def _resolve_stage(payload: ConversationRequest) -> ConversationStage:
    if payload.consultation.stage:
        return payload.consultation.stage
    return infer_stage_from_history(payload.chat_history)
