from typing import List

from pydantic import BaseModel, Field

from .chat import ChatMessage
from .child import Child
from .consultation import Consultation
from .enums import ConversationStage, RiskLevel


class ConversationRequest(BaseModel):
    child: Child
    consultation: Consultation
    chat_history: List[ChatMessage] = Field(default_factory=list)
    user_message: str = Field(..., min_length=1)


class ConversationResponse(BaseModel):
    assistant_message: str
    risk_level: RiskLevel
    possible_condition: str
    symptoms: List[str]
    stage: ConversationStage
    recommendations: List[str]
