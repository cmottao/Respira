from typing import List

from pydantic import BaseModel, Field

from .enums import Sex


class Child(BaseModel):
    name: str = Field(..., min_length=1)
    birth_date: str = Field(..., description="ISO date string")
    sex: Sex
    conditions: List[str] = Field(default_factory=list)
