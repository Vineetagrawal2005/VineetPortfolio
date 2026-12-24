from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file='.env', env_file_encoding='utf-8', extra='ignore')
    google_sheets_spreadsheet_id: str = ''
    google_sheets_worksheet: str = 'Queries'
    google_service_account_json: str = ''
    allowed_origins: str = 'http://localhost:8080,http://localhost:5000'
    rate_limit: str = '5/minute'
    app_env: str = 'development'

    @property
    def allowed_origins_list(self) -> list[str]:
        return [o.strip() for o in self.allowed_origins.split(',') if o.strip()]

settings = Settings()
