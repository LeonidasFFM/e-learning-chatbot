FROM nginx:stable-alpine

# Optional: nur aktivieren für Paket Aktualisierungen
# RUN apt update \
#    && apt upgrade -y \
#    && rm -rf /var/lib/apt/lists/*
    
COPY dist/ /usr/share/nginx/html