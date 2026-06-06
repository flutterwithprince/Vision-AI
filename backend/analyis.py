"""
Analysis Routes for PyVision AI Backend
Handles code analysis endpoints and requests
"""

import logging
import os
from fastapi import APIRouter, HTTPException, status
from fastapi.responses import JSONResponse
from app.models.analysis_models import AnalysisRequest, AnalysisResponse, ErrorResponse
from app.services.gemini_service import (
    GeminiService,
    InvalidAPIKeyError,
    GeminiTimeoutError,
    NetworkError,
    InvalidResponseError,
    RateLimitError,
    GeminiServiceError
)

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api", tags=["Analysis"])

# Initialize Gemini service on startup
_gemini_service = None


def get_gemini_service() -> GeminiService:
    """
    Get or initialize Gemini service singleton
    
    Returns:
        GeminiService: Configured Gemini service instance
        
    Raises:
        HTTPException: If API key is not configured
    """
    global _gemini_service
    
    if _gemini_service is None:
        api_key = os.getenv("GEMINI_API_KEY")
        
        if not api_key:
            logger.error("GEMINI_API_KEY environment variable is not set")
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Server configuration error: API key not configured"
            )
        
        try:
            _gemini_service = GeminiService(api_key)
        except InvalidAPIKeyError as e:
            logger.error(f"Failed to initialize Gemini service: {str(e)}")
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Server configuration error: Invalid Gemini API key"
            )
    
    return _gemini_service


@router.post(
    "/analyze",
    response_model=AnalysisResponse,
    responses={
        400: {"model": ErrorResponse, "description": "Invalid request"},
        401: {"model": ErrorResponse, "description": "API key invalid"},
        408: {"model": ErrorResponse, "description": "Request timeout"},
        429: {"model": ErrorResponse, "description": "Rate limit exceeded"},
        500: {"model": ErrorResponse, "description": "Server error"}
    }
)
async def analyze_code(request: AnalysisRequest) -> AnalysisResponse:
    """
    Analyze Python code and return detailed review metrics
    
    Args:
        request: Code analysis request containing Python code
        
    Returns:
        AnalysisResponse: Detailed analysis with metrics and suggestions
        
    Raises:
        HTTPException: Various HTTP exceptions for different error scenarios
    """
    try:
        logger.info(f"Received code analysis request (code length: {len(request.code)} chars)")
        
        # Get Gemini service instance
        gemini_service = get_gemini_service()
        
        # Analyze code
        analysis_result = await gemini_service.analyze_code(request.code)
        
        # Validate response format
        response = AnalysisResponse(**analysis_result)
        
        logger.info(f"Successfully analyzed code. Bugs: {response.bugs}, Complexity: {response.complexity}")
        
        return response

    except InvalidAPIKeyError as e:
        logger.error(f"Invalid API key error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Gemini API key is invalid or expired"
        )

    except GeminiTimeoutError as e:
        logger.error(f"Timeout error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_408_REQUEST_TIMEOUT,
            detail="Request to Gemini API timed out. Please try again with shorter code."
        )

    except RateLimitError as e:
        logger.error(f"Rate limit error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="API rate limit exceeded. Please try again later."
        )

    except NetworkError as e:
        logger.error(f"Network error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Gemini service is temporarily unavailable. Please try again later."
        )

    except InvalidResponseError as e:
        logger.error(f"Invalid response error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to parse analysis response. Please try again."
        )

    except ValueError as e:
        logger.error(f"Validation error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid response format: {str(e)}"
        )

    except GeminiServiceError as e:
        logger.error(f"Gemini service error: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Code analysis failed. Please try again."
        )

    except HTTPException:
        # Re-raise HTTP exceptions
        raise

    except Exception as e:
        logger.error(f"Unexpected error during code analysis: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="An unexpected error occurred. Please try again later."
        )


@router.get("/health")
async def health_check():
    """
    Health check endpoint for analysis service
    
    Returns:
        dict: Service status information
    """
    try:
        # Attempt to get Gemini service to verify configuration
        gemini_service = get_gemini_service()
        return {
            "status": "healthy",
            "service": "PyVision AI Analysis Service",
            "gemini_model": GeminiService.MODEL_NAME
        }
    except HTTPException as e:
        return JSONResponse(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            content={
                "status": "unhealthy",
                "service": "PyVision AI Analysis Service",
                "error": "Service not properly configured"
            }
        )