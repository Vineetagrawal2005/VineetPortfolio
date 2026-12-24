import json
from datetime import datetime, timezone
import gspread
from google.oauth2.service_account import Credentials
from .config import settings

_SCOPES = ['https://www.googleapis.com/auth/spreadsheets', 'https://www.googleapis.com/auth/drive.file']

def _client() -> gspread.Client:
    if not settings.google_service_account_json:
        raise RuntimeError('GOOGLE_SERVICE_ACCOUNT_JSON is not configured.')
    info = json.loads(settings.google_service_account_json)
    creds = Credentials.from_service_account_info(info, scopes=_SCOPES)
    return gspread.authorize(creds)

def append_query(*, role: str, name: str, email: str, reason: str, message: str) -> None:
    if not settings.google_sheets_spreadsheet_id:
        raise RuntimeError('GOOGLE_SHEETS_SPREADSHEET_ID is not configured.')
    client = _client()
    sheet = client.open_by_key(settings.google_sheets_spreadsheet_id)
    try:
        ws = sheet.worksheet(settings.google_sheets_worksheet)
    except gspread.WorksheetNotFound:
        ws = sheet.add_worksheet(title=settings.google_sheets_worksheet, rows=1000, cols=10)
        ws.append_row(['Timestamp (UTC)', 'Role', 'Name', 'Email', 'Reason', 'Message'], value_input_option='RAW')
    timestamp = datetime.now(timezone.utc).isoformat()
    ws.append_row([timestamp, role, name, email, reason, message], value_input_option='RAW')
