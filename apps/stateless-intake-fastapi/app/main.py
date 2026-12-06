"""ASGI entrypoint. Full implementation lands in T3.1-T3.5."""

from fastapi import FastAPI

app = FastAPI(title="ACSIP stateless intake", version="0.0.0")
