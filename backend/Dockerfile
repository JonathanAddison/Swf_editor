FROM eclipse-temurin:21-jre

ARG FFDEC_VERSION=26.6.0
ENV FFDEC_JAR=/opt/ffdec/ffdec.jar \
    DATA_DIR=/data/projects \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH=/opt/venv/bin:$PATH \
    HOME=/tmp

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl unzip python3 python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /opt/ffdec /data/projects

RUN curl -fsSL "https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version${FFDEC_VERSION}/ffdec_${FFDEC_VERSION}.zip" -o /tmp/ffdec.zip \
    && unzip -q /tmp/ffdec.zip -d /opt/ffdec \
    && find /opt/ffdec -type f -name 'ffdec.jar' -exec cp {} /opt/ffdec/ffdec.jar \; \
    && test -s /opt/ffdec/ffdec.jar \
    && rm -f /tmp/ffdec.zip

WORKDIR /srv/flashforge
COPY requirements.txt ./requirements.txt
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt
COPY app ./app

RUN useradd --system --uid 10001 --create-home flashforge \
    && chown -R flashforge:flashforge /data /opt/ffdec /srv/flashforge
USER flashforge

EXPOSE 8080
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080", "--proxy-headers"]
