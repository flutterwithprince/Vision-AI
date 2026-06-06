"""
Gemini Service for PyVision AI Backend
Uses the google-genai SDK (the current, supported SDK).
"""

import json
import logging
import re
from typing import Dict, Any

from google import genai
from google.genai import types
from google.api_core.exceptions import (
    DeadlineExceeded,
    PermissionDenied,
    ResourceExhausted,
    ServiceUnavailable,
    Unauthenticated,
)

from app.prompts.analysis_prompt import get_analysis_prompt, get_system_prompt

logger = logging.getLogger(__name__)


# ── Custom exceptions ──────────────────────────────────────────────────────────

class GeminiServiceError(Exception):
    pass

class InvalidAPIKeyError(GeminiServiceError):
    pass

class GeminiTimeoutError(GeminiServiceError):
    pass

class NetworkError(GeminiServiceError):
    pass

class InvalidResponseError(GeminiServiceError):
    pass

class RateLimitError(GeminiServiceError):
    pass


# ── Service ────────────────────────────────────────────────────────────────────

class GeminiService:
    MODEL_NAME = "gemini-2.5-flash"
    MAX_OUTPUT_TOKENS = 65536
    TEMPERATURE = 0.5

    def __init__(self, api_key: str):
        if not api_key or not api_key.strip():
            raise InvalidAPIKeyError("API key is required")

        try:
            self._client = genai.Client(api_key=api_key)
            logger.info("Gemini service initialised — model: %s", self.MODEL_NAME)
        except Exception as e:
            raise GeminiServiceError(f"Failed to initialise Gemini client: {e}") from e

    async def analyze_code(self, code: str) -> Dict[str, Any]:
        try:
            prompt = get_analysis_prompt(code)
            logger.info("Sending analysis request — code length: %d chars", len(code))

            response = await self._client.aio.models.generate_content(
                model=self.MODEL_NAME,
                contents=prompt,
                config=types.GenerateContentConfig(
                    system_instruction=get_system_prompt(),
                    # Forces the model to output bare JSON — no markdown fences
                    response_mime_type="application/json",
                    max_output_tokens=self.MAX_OUTPUT_TOKENS,
                    temperature=self.TEMPERATURE,
                ),
            )

            raw = response.text.strip()
            logger.info("Received response — length: %d chars", len(raw))

            result = self._parse_response(raw)
            logger.info(
                "Parse OK — bugs=%s complexity=%s performance=%s security=%s",
                result.get("bugs"), result.get("complexity"),
                result.get("performance"), result.get("security"),
            )
            return result

        except Unauthenticated as e:
            raise InvalidAPIKeyError("The Gemini API key is invalid or expired") from e
        except PermissionDenied as e:
            raise InvalidAPIKeyError("Access denied with the provided API key") from e
        except DeadlineExceeded as e:
            raise GeminiTimeoutError("Request timed out — try with shorter code.") from e
        except ResourceExhausted as e:
            raise RateLimitError("Rate limit exceeded — please wait and retry.") from e
        except ServiceUnavailable as e:
            raise NetworkError("Gemini API is temporarily unavailable.") from e
        except (InvalidResponseError, ValueError):
            raise
        except Exception as e:
            logger.error("Unexpected error: %s", e, exc_info=True)
            raise GeminiServiceError(f"Code analysis failed: {e}") from e

    # ── Parsing ────────────────────────────────────────────────────────────────

    @staticmethod
    def _parse_response(raw: str) -> Dict[str, Any]:
        """
        Parse the model's JSON response into the expected dict.

        With response_mime_type="application/json" the model outputs bare JSON.
        We still handle accidental markdown fences as a safety net.
        """
        cleaned = GeminiService._strip_fences(raw)

        try:
            data = json.loads(cleaned)
        except json.JSONDecodeError:
            match = re.search(r'\{.*\}', cleaned, re.DOTALL)
            if not match:
                raise InvalidResponseError("No JSON object found in Gemini response")
            try:
                data = json.loads(match.group())
            except json.JSONDecodeError as e:
                raise InvalidResponseError(f"Could not parse JSON: {e}") from e

        # Coerce floats to int for numeric score fields
        for field in ("bugs", "complexity", "performance", "security"):
            if field in data and isinstance(data[field], float):
                data[field] = int(round(data[field]))

        missing = [
            f for f in ("bugs", "complexity", "performance", "security", "suggestions", "optimizedCode")
            if f not in data
        ]
        if missing:
            raise ValueError(f"Response missing required fields: {missing}")

        GeminiService._validate(data)

        # Fix escaped newlines/tabs that the model sometimes produces inside strings
        if isinstance(data.get("optimizedCode"), str):
            code = data["optimizedCode"]
            code = code.replace("\\n", "\n").replace("\\t", "\t")
            data["optimizedCode"] = code

        return data

    @staticmethod
    def _strip_fences(text: str) -> str:
        """Remove ```json … ``` wrappers if accidentally present."""
        text = text.strip()
        if text.startswith("```"):
            lines = text.splitlines()
            start = 1
            end = len(lines) - 1 if lines[-1].strip() == "```" else len(lines)
            text = "\n".join(lines[start:end]).strip()
        return text

    @staticmethod
    def _validate(data: Dict[str, Any]) -> None:
        if not isinstance(data.get("bugs"), int) or not (0 <= data["bugs"] <= 20):
            raise ValueError("bugs must be an integer 0–20")

        for field in ("complexity", "performance", "security"):
            if not isinstance(data.get(field), int) or not (0 <= data[field] <= 100):
                raise ValueError(f"{field} must be an integer 0–100")

        suggestions = data.get("suggestions")
        if not isinstance(suggestions, list) or len(suggestions) < 5:
            raise ValueError("suggestions must be a list of at least 5 strings")

        if not all(isinstance(s, str) for s in suggestions):
            raise ValueError("every suggestion must be a string")

        code = data.get("optimizedCode")
        if not isinstance(code, str) or not code.strip():
            raise ValueError("optimizedCode must be a non-empty string")
