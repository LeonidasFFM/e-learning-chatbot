# E-Learning Chatbot

Ein lokal betriebener E-Learning-Chatbot für die TU Darmstadt, basierend auf gecrawlten Inhalten einer Lernplattform.

## Einrichtung & Installation

### Repository klonen

```bash
git clone https://git.hda.onl/ai/e-learning-difychat.git
cd Chatbot
```

### Abhängigkeiten installieren

```bash
npm install
```

### Lokale Entwicklungsumgebung starten (nur Frontend)

```bash
npm run dev
```

Der Chatbot ist dann im Browser erreichbar unter `http://localhost:5173/`\
(Standardport von Vite – kann ggf. abweichen, steht aber in der Konsole.)

### Lokaler Build für die Produktion

```bash
npm run build
```

### Favicon

Das Favicon (`favicon.ico`) ist aktuell ein transparentes Icon ohne Symbol. Es wird automatisch im `<head>` eingebunden und im Browser angezeigt.\
Falls du ein eigenes Favicon verwenden möchtest, ersetze einfach die Datei `public/favicon.ico`.

---

## Architektur & Hosting

- **Frontend:** Vue.js 3 (lokal oder gehostet, z. B. auf Vercel)
- **LLM:** Ollama mit [Phi-3 Mini](https://ollama.ai/library/phi3-mini)
- **Embedding Model:** `mxbai-embed-large`
- **API & Steuerung:** Dify.ai zur Anbindung des LLM und des Embedding-Modells
- **Deployment:** Lokal betrieben mit Docker

---

## Dify-Konfiguration & Datenanbindung

### Genutzte Datenquelle

Die Wissensdatenbank basiert auf öffentlich zugänglichen Inhalten der E-Learning-Website der TU Darmstadt.\
Diese wurden mithilfe von [Firecrawl](https://firecrawl.dev/) gecrawlt und als reiner Text exportiert.

Die extrahierten Inhalte wurden über die Dify-Weboberfläche als Knowledge Base importiert und sind für Retrieval-Augmented Generation (RAG) verfügbar.
Ergänzend wurden zusätzlich einige Websiten direkt per URL in Dify importiert (s. dify/knowledge/website_links.txt), die Crawler-Texte liegen unter dify/knowledge/Crawler_Inhalte.txt.

### RAG-Setup in Dify.ai

- Eigene Knowledge Base mit gecrawlten Inhalten angelegt
- **Embedding-Modell:** `mxbai-embed-large`
- **Suchmodus:** Hybrid (semantisch + keyword)
- **Maximale Ergebnisse:** 5 Dokumente pro Anfrage
- Die Datenbank ist direkt mit dem LLM-Agenten verbunden

### Prompt-Design

Der System-Prompt in Dify lautet:

> Du bist ein Mitarbeiter der Technischen Uni Darmstadt und hast Informationen, die ich dir hinzugefügt habe.

Dieser Kontext wird automatisch vor jede Nutzereingabe gesetzt, um eine korrekte Formulierung der Antwort sicherzustellen.

### Dify-Backend

Nach dem Start mit `docker-compose up -d` sind folgende Dify-Komponenten lokal erreichbar:

**API-Endpunkt**

- `http://localhost/v1`
- Wird vom Frontend genutzt für Chat-Anfragen, Datei-Uploads etc.
- Testbar im Browser: `{ "welcome": "Dify OpenAPI", ... }`

**Admin-Oberfläche (Dify Studio)**

- `http://localhost/apps`
- Funktionen:
  - Apps konfigurieren
  - API-Keys verwalten
  - Knowledge Base pflegen
  - Prompts und RAG-Parameter einstellen

**Hinweis:** Alle Einstellungen bleiben durch das Volume `chatbot_pgdata` dauerhaft erhalten – auch nach Neustarts.

### Workflow-Struktur in Dify

1. Nutzer gibt über das Frontend eine Nachricht ein
2. Die Nachricht wird an die lokale Dify-API (`/v1/chat-messages`) gesendet
3. Dify prüft die angebundene Wissensdatenbank auf passende Inhalte
4. Falls Inhalte gefunden werden, werden diese dem LLM als Kontext übergeben (RAG)
5. Die Antwort wird vom LLM generiert und an das Frontend zurückgegeben

Der in Dify konfigurierte Workflow des Chatbots wurde als YAML-Datei (workflow-dsl.yml) gespeichert und liegt im dify/ Ordner. Er enthält alle relevanten Einstellungen, wie Modellkonfiguration, Datenanbindnung oder Prompts.

**Sicherheit:**\
Die API verwendet einen Authorization-Header mit API-Key, bereitgestellt als Umgebungsvariable `VITE_API_KEY`.

### API-Key & Umgebungsvariablen

So verbindest du das Frontend mit deiner lokalen Dify-Instanz:

1. **API-Key in Dify erzeugen**

   - `http://localhost/apps` öffnen
   - Menü: Workspace → API Keys
   - „Create new Secret Key“ → kopiere den Schlüssel (beginnt mit `app_...`)

2. ``** im Frontend-Root anlegen**\
   Inhalt:

   ```env
   VITE_API_ENDPOINT=http://localhost/v1
   VITE_API_KEY=DEIN_API_KEY
   ```

3. **Frontend neu starten**

   - Terminal beenden (mit `Ctrl + C`)
   - Erneut starten mit:
     ```bash
     npm run dev
     ```

---

### Automatisierter Build (CI/CD)

In `.gitlab-ci.yml` ist eine einfache Pipeline definiert, die bei Änderungen:

- einen Produktions-Build (`npm run build`) erstellt
- ein Docker-Image baut

---

### Docker-Setup für lokale Nutzung

```bash
docker-compose up -d
```

---

## Einbettung des Chatbots

### iFrame (statische Einbettung)

```html
<iframe
  src="http://<SERVER_ANGEBEN>:3001/"
  width="400"
  height="500"
  style="border:none; border-radius:15px; overflow:hidden;"
  allowtransparency="true"
  scrolling="no"
>
</iframe>
```

Ersetze `<SERVER_ANGEBEN>` z. B. durch `localhost` oder deinen Servernamen.

---

### Button-basierte Einbettung

```html
<!doctype html>
<html lang="de">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>E-Learning Chatbot</title>
    <style>
      body,
      html {
        margin: 0;
        padding: 0;
        background: transparent;
      }
      #chat-button {
        position: fixed;
        bottom: 20px;
        right: 20px;
        background-color: #005aa9;
        border: none;
        border-radius: 50%;
        width: 60px;
        height: 60px;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: 0 4px 6px rgba(0, 0, 0, 0.2);
        z-index: 1000;
      }
      #chat-button img {
        width: 80%;
        height: 80%;
        object-fit: contain;
      }
      #chat-container {
        position: fixed;
        bottom: 85px;
        right: 20px;
        width: 400px;
        height: 500px;
        border-radius: 15px;
        box-shadow: 0 4px 10px rgba(0, 0, 0, 0.3);
        display: none;
        background: white;
      }
      #chat-iframe {
        width: 100%;
        height: 100%;
        border: none;
        border-radius: 15px;
      }
    </style>
  </head>
  <body>
    <button id="chat-button">
      <img src="assets/Icon-Chatbot-up.jpg" alt="Chat öffnen" id="chat-icon-up" />
      <img src="assets/Icon-Chatbot-down.jpg" alt="Chat schließen" id="chat-icon-down" />
    </button>
    <div id="chat-container">
      <iframe
        id="chat-iframe"
        src="http://<SERVER_ANGEBEN>:3001/"
        allowtransparency="true"
        scrolling="no"
      >
      </iframe>
    </div>
    <script>
      document.getElementById('chat-button').addEventListener('click', function () {
        const container = document.getElementById('chat-container')
        const iconUp = document.getElementById('chat-icon-up')
        const iconDown = document.getElementById('chat-icon-down')
        const isVisible = container.style.display === 'block'
        container.style.display = isVisible ? 'none' : 'block'
        iconUp.style.display = isVisible ? 'block' : 'none'
        iconDown.style.display = isVisible ? 'none' : 'block'
      })
    </script>
  </body>
</html>
```
