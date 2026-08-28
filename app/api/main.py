import os
from datetime import datetime, timezone

import httpx
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

WEB_PUBLISH_URL = os.environ["WEB_PUBLISH_URL"]

app = FastAPI(title="ZTNA demo publish API")


class PublishRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)


@app.get("/healthz")
def healthz():
    return {"ok": True}


@app.post("/publish")
async def publish(body: PublishRequest):
    payload = {
        "message": body.message,
        # Placeholder. In Phase 4 this becomes the caller's real tailnet
        # identity, read from the Tailscale-User-Login header.
        "author": "unauthenticated-phase-2",
        "published_at": datetime.now(timezone.utc).isoformat(),
    }

    # The east-west hop. This leaves over the tailnet and in Phase 3 becomes
    # subject to the tag:api -> tag:web:8080 rule.
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            response = await client.post(WEB_PUBLISH_URL, json=payload)
    except httpx.TimeoutException:
        raise HTTPException(
            status_code=504,
            detail=(
                "Timed out reaching the web tier. Either it is down or the "
                "tag:api -> tag:web:8080 grant is missing from the policy file."
            ),
        )
    except httpx.RequestError as exc:
        raise HTTPException(status_code=502, detail=f"Web tier unreachable: {exc}")

    if response.status_code != 200:
        raise HTTPException(
            status_code=502,
            detail=f"Web tier rejected the publish ({response.status_code}): {response.text}",
        )

    return {"status": "published", **payload}
