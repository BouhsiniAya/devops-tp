FROM python:3.11-slim AS builder
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt
FROM python:3.11-slim
WORKDIR /app
RUN pip install --no-cache-dir --upgrade "pip" "setuptools" "wheel>=0.46.2" "jaraco.context>=6.1.0"
# TODO 1 : créer un utilisateur non-root appuser (useradd)
COPY --from=builder /install /usr/local
COPY app.py .
# TODO 2 : basculer sur cet utilisateur (USER)
EXPOSE 5000
# TODO 3 : HEALTHCHECK CMD qui appelle /health avec python et urllib
CMD gunicorn -b 0.0.0.0:5000 app:app