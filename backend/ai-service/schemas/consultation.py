from typing import List, Optional

from pydantic import BaseModel, Field

from .enums import ConversationStage, RiskLevel


class Consultation(BaseModel):
    risk_level: Optional[RiskLevel] = None
    symptoms: List[str] = Field(default_factory=list)
    possible_condition: Optional[str] = None
    stage: Optional[ConversationStage] = None
