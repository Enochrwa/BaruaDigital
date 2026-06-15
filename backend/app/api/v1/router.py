"""Aggregates all v1 endpoint routers under a single APIRouter."""

from fastapi import APIRouter

from app.api.v1.endpoints import health

api_router = APIRouter()
api_router.include_router(health.router)

# Future routers (added module-by-module per the development roadmap):
# api_router.include_router(auth.router, prefix="/auth", tags=["auth"])
# api_router.include_router(templates.router, prefix="/templates", tags=["templates"])
# api_router.include_router(documents.router, prefix="/documents", tags=["documents"])
# api_router.include_router(admin.router, prefix="/admin", tags=["admin"])
