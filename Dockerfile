FROM registry.hda.onl/nabla/containerbase/nginx

RUN apt update \
    && apt install -y curl \
    && rm -rf /var/lib/apt/lists/*

COPY dist/ /usr/share/nginx/html