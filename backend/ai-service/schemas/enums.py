from enum import Enum


class Sex(str, Enum):
    MALE = "MALE"
    FEMALE = "FEMALE"
    OTHER = "OTHER"


class ConsultationStatus(str, Enum):
    ACTIVE = "ACTIVE"
    CLOSED = "CLOSED"


class RiskLevel(str, Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"


class ConversationStage(str, Enum):
    INITIAL = "INITIAL"
    SYMPTOMS = "SYMPTOMS"
    FEVER = "FEVER"
    BREATHING = "BREATHING"
    HYDRATION = "HYDRATION"
    ASSESSMENT = "ASSESSMENT"
    RECOMMENDATIONS = "RECOMMENDATIONS"
    FOLLOW_UP = "FOLLOW_UP"
