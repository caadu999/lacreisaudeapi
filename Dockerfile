FROM python:3.13-slim

ARG DEV=true

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    POETRY_VERSION=2.4.1 \
    POETRY_VIRTUALENVS_IN_PROJECT=true \
    POETRY_NO_INTERACTION=1 \
    PYSETUP_PATH="/opt/pysetup" \
    VENV_PATH="/opt/pysetup/.venv"

ENV PATH="$VENV_PATH/bin:$PATH"

RUN pip install "poetry==$POETRY_VERSION"

WORKDIR $PYSETUP_PATH

COPY pyproject.toml poetry.lock ./

RUN if [ "$DEV" = "true" ]; then \
        poetry install --with dev --no-root; \
    else \
        poetry install --only main --no-root; \
    fi

RUN useradd --create-home django-user

WORKDIR /app

COPY --chown=django-user:django-user ./app /app

EXPOSE 8000

USER django-user