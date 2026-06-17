from __future__ import annotations

import json
from typing import Any, Dict, List, Optional

from schemas.chat import ChatMessage
from schemas.child import Child
from schemas.consultation import Consultation
from schemas.enums import ConversationStage


def infer_stage_from_history(chat_history: List[ChatMessage]) -> ConversationStage:
    for message in reversed(chat_history):
        if message.role != "assistant":
            continue
        stage = _extract_stage_from_json(message.content)
        if stage:
            return stage
    return ConversationStage.INITIAL


def _extract_stage_from_json(content: str) -> Optional[ConversationStage]:
    try:
        payload = json.loads(content)
    except json.JSONDecodeError:
        return None

    stage = payload.get("stage")
    if not stage:
        return None

    try:
        return ConversationStage(stage)
    except ValueError:
        return None


def build_context_payload(
    child: Child,
    consultation: Consultation,
    stage: ConversationStage,
) -> Dict[str, Any]:
    return {
        "child": child.model_dump(),
        "consultation": consultation.model_dump(),
        "conversation_stage": stage.value,
    }


def build_messages(
    system_prompt: str,
    context_payload: Dict[str, Any],
    chat_history: List[ChatMessage],
    user_message: str,
) -> List[Dict[str, Any]]:
    messages: List[Dict[str, Any]] = [
        {
            "role": "system",
            "content": system_prompt.strip(),
        },
        {
            "role": "system",
            "content": "Context JSON: " + json.dumps(context_payload, ensure_ascii=False),
        },
    ]

    for entry in chat_history:
        messages.append({"role": entry.role, "content": entry.content})

    messages.append({"role": "user", "content": user_message})
    return messages
