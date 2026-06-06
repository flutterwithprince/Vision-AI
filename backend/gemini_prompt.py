"""
Gemini Service for PyVision AI Backend
Handles communication with Google Gemini API
"""

import json
import logging
from typing import Dict, Any
from fastapi import HTTPException
import google.generativeai as genai
from google.api_core import retry
from google.api_core.exceptions import (
    InvalidArgument,
    PermissionDenied,
    DeadlineExceeded,
    ResourceExhausted,
    ServiceUnavailable,
    Unauthenticated
)
from app.prompts.analysis_prompt import get_system_prompt, get_analysis_prompt

logger = logging.getLogger(__name__)


class GeminiServiceError(Exception):
    """Base exception for Gemini service errors"""
    pass


class InvalidAPIKeyError(GeminiServiceError):
    """Exception raised when API key is invalid"""
    pass


class GeminiTimeoutError(GeminiServiceError):
    """Exception raised when Gemini API times out"""
    pass


class NetworkError(GeminiServiceError):
    """Exception raised for network-related errors"""
    pass


class InvalidResponseError(GeminiServiceError):
    """Exception raised when response is invalid JSON"""
    pass


class RateLimitError(GeminiServiceError):
    """Exception raised when rate limit is exceeded"""
    pass


class GeminiService:
    """
    Service for interacting with Google Gemini API
    Handles code analysis requests and response parsing
    """

    MODEL_NAME = "gemini-2.5-flash"
    TIMEOUT_SECONDS = 60
    MAX_RETRIES = 3

    def __init__(self, api_key: str):
        """
        Initialize Gemini service with API key
        
        Args:
            api_key: Google Generative AI API key
            
        Raises:
            InvalidAPIKeyError: If API key is invalid
        """
        if not api_key or not api_key.strip():
            logger.error("API key is empty or None")
            raise InvalidAPIKeyError("API key is required")

        try:
            genai.configure(api_key=api_key)
            self.model = genai.GenerativeModel(
                model_name=self.MODEL_NAME,
                system_instruction=get_system_prompt()
            )
            logger.info(f"Gemini service initialized with model: {self.MODEL_NAME}")
        except ValueError as e:
            logger.error(f"Invalid API key provided: {str(e)}")
            raise InvalidAPIKeyError("The provided Gemini API key is invalid")
        except Exception as e:
            logger.error(f"Error initializing Gemini service: {str(e)}")
            raise GeminiServiceError(f"Failed to initialize Gemini service: {str(e)}")

    @retry.Retry(
        predicate=retry.if_transient_error,
        deadline=TIMEOUT_SECONDS,
        initial=1.0,
        maximum=32.0,
        multiplier=2.0
    )
    async def analyze_code(self, code: str) -> Dict[str, Any]:
        """
        Analyze Python code using Gemini API
        
        Args:
            code: Python code to analyze
            
        Returns:
            Dict containing analysis results
            
        Raises:
            InvalidAPIKeyError: If API key is invalid
            GeminiTimeoutError: If request times out
            NetworkError: If network error occurs
            InvalidResponseError: If response is invalid JSON
            RateLimitError: If rate limit is exceeded
            GeminiServiceError: For other Gemini-related errors
        """
        try:
            # Generate analysis prompt
            prompt = get_analysis_prompt(code)

            logger.info(f"Sending code analysis request to Gemini (code length: {len(code)} chars)")

            # Call Gemini API
            response = self.model.generate_content(
                prompt,
                generation_config={
                    "max_output_tokens": 4096,
                    "temperature": 0.3,
                }
            )

            # Extract response text
            response_text = response.text.strip()

            logger.info(f"Received response from Gemini (length: {len(response_text)} chars)")

            # Parse JSON response
            analysis_result = self._parse_response(response_text)

            logger.info("Successfully parsed Gemini response")
            return analysis_result

        except Unauthenticated as e:
            logger.error(f"Authentication failed with Gemini API: {str(e)}")
            raise InvalidAPIKeyError("The Gemini API key is invalid or expired")

        except PermissionDenied as e:
            logger.error(f"Permission denied by Gemini API: {str(e)}")
            raise InvalidAPIKeyError("Access denied with the provided API key")

        except DeadlineExceeded as e:
            logger.error(f"Gemini API request timed out: {str(e)}")
            raise GeminiTimeoutError("Request to Gemini API timed out. Please try again.")

        except ResourceExhausted as e:
            logger.error(f"Rate limit exceeded: {str(e)}")
            raise RateLimitError("API rate limit exceeded. Please try again later.")

        except ServiceUnavailable as e:
            logger.error(f"Gemini API service unavailable: {str(e)}")
            raise NetworkError("Gemini API service is currently unavailable. Please try again later.")

        except InvalidArgument as e:
            logger.error(f"Invalid argument sent to Gemini API: {str(e)}")
            raise GeminiServiceError(f"Invalid request parameters: {str(e)}")

        except json.JSONDecodeError as e:
            logger.error(f"Failed to parse JSON response from Gemini: {str(e)}")
            raise InvalidResponseError("Gemini API returned invalid JSON. Please try again.")

        except Exception as e:
            logger.error(f"Unexpected error during code analysis: {str(e)}", exc_info=True)
            raise GeminiServiceError(f"Code analysis failed: {str(e)}")

    @staticmethod
    def _parse_response(response_text: str) -> Dict[str, Any]:
        """
        Parse and validate Gemini API response
        
        Args:
            response_text: Raw response text from Gemini
            
        Returns:
            Parsed JSON response as dictionary
            
        Raises:
            InvalidResponseError: If response is invalid JSON
            ValueError: If response doesn't contain required fields
        """
        try:
            # Remove markdown code blocks if present
            cleaned_response = response_text.strip()
            if cleaned_response.startswith("```"):
                cleaned_response = cleaned_response.split("```")[1]
                if cleaned_response.startswith("json"):
                    cleaned_response = cleaned_response[4:]
            cleaned_response = cleaned_response.strip()

            # Parse JSON
            data = json.loads(cleaned_response)

            # Validate required fields
            required_fields = ["bugs", "complexity", "performance", "security", "suggestions", "optimizedCode"]
            missing_fields = [field for field in required_fields if field not in data]

            if missing_fields:
                logger.error(f"Response missing required fields: {missing_fields}")
                raise ValueError(f"Response missing fields: {missing_fields}")

            # Validate field types and ranges
            GeminiService._validate_response_fields(data)

            return data

        except json.JSONDecodeError as e:
            logger.error(f"JSON decode error: {str(e)}")
            raise InvalidResponseError(f"Invalid JSON in response: {str(e)}")

    @staticmethod
    def _validate_response_fields(data: Dict[str, Any]) -> None:
        """
        Validate response field types and value ranges
        
        Args:
            data: Response data to validate
            
        Raises:
            ValueError: If validation fails
        """
        # Validate numeric fields
        if not isinstance(data.get("bugs"), int) or not (0 <= data["bugs"] <= 20):
            raise ValueError("bugs must be an integer between 0-20")

        if not isinstance(data.get("complexity"), int) or not (0 <= data["complexity"] <= 100):
            raise ValueError("complexity must be an integer between 0-100")

        if not isinstance(data.get("performance"), int) or not (0 <= data["performance"] <= 100):
            raise ValueError("performance must be an integer between 0-100")

        if not isinstance(data.get("security"), int) or not (0 <= data["security"] <= 100):
            raise ValueError("security must be an integer between 0-100")

        # Validate suggestions
        if not isinstance(data.get("suggestions"), list):
            raise ValueError("suggestions must be a list")

        if len(data["suggestions"]) < 5:
            raise ValueError("suggestions must contain at least 5 items")

        for suggestion in data["suggestions"]:
            if not isinstance(suggestion, str):
                raise ValueError("all suggestions must be strings")

        # Validate optimized code
        if not isinstance(data.get("optimizedCode"), str):
            raise ValueError("optimizedCode must be a string")

        if not data["optimizedCode"].strip():
            raise ValueError("optimizedCode cannot be empty")

        logger.info("Response validation passed")