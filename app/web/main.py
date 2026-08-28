from datetime import datetime, timezone
from html import escape

from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, Field

# In memory on purpose for now. Restarting the service loses the message.
STATE = {
    "message": "Nothing has been published yet.",
    "author": None,
    "published_at": None,
}

app = FastAPI(title="ZTNA demo web tier")


class PublishRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)
    author: str | None = None
    published_at: str | None = None


@app.get("/healthz")
def healthz():
    return {"ok": True}


@app.get("/", response_class=HTMLResponse)
def index():
    message = escape(STATE["message"])
    author = escape(STATE["author"] or "nobody")
    published_at = escape(STATE["published_at"] or "never")

    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Published via the tailnet</title>
  <style>
    body {{ font: 16px/1.6 system-ui, sans-serif; max-width: 42rem;
           margin: 4rem auto; padding: 0 1.5rem; color: #1a1a1a; }}
    .msg {{ font-size: 1.5rem; font-weight: 600; padding: 1.5rem;
            border-left: 4px solid #1a1a1a; background: #f6f6f6; }}
    .meta {{ color: #666; font-size: 0.875rem; margin-top: 1rem; }}
    code {{ background: #f0f0f0; padding: 0.1rem 0.3rem; }}
  </style>
</head>
<body>
  <h1>Published content</h1>
  <p class="msg">{message}</p>
  <p class="meta">Published by <code>{author}</code> at <code>{published_at}</code>.</p>
</body>
</html>"""


@app.post("/publish")
def publish(body: PublishRequest):
    STATE.update(
        message=body.message,
        author=body.author or "unknown",
        published_at=body.published_at
        or datetime.now(timezone.utc).isoformat(),
    )
    return {"status": "ok", "message": STATE["message"]}
