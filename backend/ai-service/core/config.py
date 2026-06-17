from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_prefix="AI_SERVICE_")

    gemini_api_key: str
    gemini_model: str = "gemini-3.1-flash-lite"
    gemini_temperature: float = 0.3
    gemini_timeout_seconds: int = 20
    max_retries: int = 2


settings = Settings()
