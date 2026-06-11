"""Reusable FastAPI dependencies."""
from __future__ import annotations

from collections.abc import AsyncIterator

from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

from luban_api.db import get_session
from luban_api.services.codes_repo import CodesRepo


async def get_codes_repo(
    session: AsyncSession = Depends(get_session),
) -> AsyncIterator[CodesRepo]:
    yield CodesRepo(session)
