"""
Pydantic models for PyVision AI Backend
Handles request and response validation
"""

from pydantic import BaseModel, Field, field_validator
from typing import List


class AnalysisRequest(BaseModel):
    """
    Request model for code analysis endpoint
    """
    code: str = Field(
        ...,
        min_length=1,
        max_length=50000,
        description="Python code to be analyzed"
    )

    @field_validator('code')
    @classmethod
    def validate_code(cls, v):
        """Validate that code is not empty or whitespace only"""
        if not v or not v.strip():
            raise ValueError("Code cannot be empty")
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "code": "def calculate_sum(a, b):\n    return a + b"
            }
        }


class AnalysisResponse(BaseModel):
    """
    Response model for code analysis endpoint
    Contains detailed analysis metrics and suggestions
    """
    bugs: int = Field(
        ...,
        ge=0,
        le=20,
        description="Number of bugs detected (0-20)"
    )
    complexity: int = Field(
        ...,
        ge=0,
        le=100,
        description="Code complexity score (0-100)"
    )
    performance: int = Field(
        ...,
        ge=0,
        le=100,
        description="Performance efficiency score (0-100)"
    )
    security: int = Field(
        ...,
        ge=0,
        le=100,
        description="Security assessment score (0-100)"
    )
    suggestions: List[str] = Field(
        ...,
        min_items=5,
        description="List of optimization suggestions (minimum 5)"
    )
    optimizedCode: str = Field(
        ...,
        description="Fully optimized and improved version of the code"
    )

    class Config:
        json_schema_extra = {
            "example": {
                "bugs": 2,
                "complexity": 65,
                "performance": 91,
                "security": 88,
                "suggestions": [
                    "Add type hints to all function parameters",
                    "Use list comprehension for better readability",
                    "Add docstrings to functions",
                    "Use constants for magic numbers",
                    "Implement error handling for edge cases"
                ],
                "optimizedCode": "def calculate_sum(a: int, b: int) -> int:\n    \"\"\"Calculate the sum of two numbers.\"\"\"\n    return a + b"
            }
        }


class HealthResponse(BaseModel):
    """
    Response model for health check endpoint
    """
    status: str = Field(..., description="Service status")
    service: str = Field(..., description="Service name")
    version: str = Field(..., description="API version")


class ErrorResponse(BaseModel):
    """
    Standard error response model
    """
    error: str = Field(..., description="Error type or message")
    detail: str = Field(..., description="Detailed error information")
    status_code: int = Field(..., description="HTTP status code")

    class Config:
        json_schema_extra = {
            "example": {
                "error": "Invalid API Key",
                "detail": "The provided Gemini API key is invalid or expired",
                "status_code": 401
            }
        }