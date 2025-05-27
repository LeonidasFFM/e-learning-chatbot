FROM registry.hda.onl/nabla/containerbase/nginx

RUN apt update \
    && apt upgrade -y \
    && rm -rf /var/lib/apt/lists/*
    
COPY dist/ /usr/share/nginx/html