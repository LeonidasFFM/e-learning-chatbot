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

Der Chatbot ist dann im Browser erreichbar unter http://localhost:5173/
(Standardport von Vite – kann ggf. abweichen, steht aber in der Konsole.)

### Lokaler Build für die Produktion

```bash
npm run build
```

### Favicon

Das Favicon (`favicon.ico`) ist aktuell ein transparentes Icon ohne Symbol. Es wird automatisch im `<head>` eingebunden und im Browser neben der URL angezeigt.
Falls du ein eigenes Favicon verwenden möchtest, ersetze einfach die Datei `public/favicon.ico`.

## Architektur & Hosting

- **Frontend:** Vue.js 3 (lokal oder gehostet z.B. auf Vercel)
- **LLM:** Ollama mit [Phi-3 Mini](https://ollama.ai/library/phi3-mini)
- **Embedding Model:** mxbai-embed-large
- **API & Steuerung:** Dify.ai zur Anbindung des LLM und des Embedding-Modells
- **Lokal betrieben mit Docker** zur einfachen Verwaltung und Skalierbarkeit

## Dify-Konfiguration & Datenanbindung

### Genutzte Datenquelle

Die Wissensdatenbank basiert auf öffentlich zugänglichen Inhalten der E-Learning-Website der TU Darmstadt. Diese wurden mithilfe von [Firecrawl](https://firecrawl.dev/) gecrawlt und als reiner Text exportiert.

Die extrahierten Inhalte wurden anschließend über die Dify-Weboberfläche als Knowledge Base importiert und sind für Retrieval-Augmented Generation (RAG) verfügbar.

### RAG-Setup in Dify.ai

In Dify wurde eine eigene Wissensdatenbank (Knowledge Base) angelegt, die mit den gecrawlten Inhalten befüllt wurde.

Verwendetes Embedding-Modell: `mxbai-embed-large`  
Suchmodus: Hybrid (semantic + keyword)  
Max. Resultate: 5 Dokumente pro Anfrage

Die Wissensdatenbank ist direkt mit dem LLM-Agenten verbunden.

### Prompt-Design

Der System-Prompt wurde direkt in der Dify-Studio-Oberfläche definiert. Der Chatbot soll sich verhalten wie ein Mitarbeiter der Technischen Universität Darmstadt. Die genaue Anweisung lautet:

„Du bist ein Mitarbeiter der Technischen Uni Darmstadt und hast Informationen, die ich dir hinzugefügt habe.“

Diese Anweisung wurde als fester Kontext für jede Interaktion definiert. Sie wird automatisch vor jede Nutzereingabe gesetzt und hilft, die Antwort korrekt zu formulieren.

### Dify-Backend

Nach dem Start mit docker-compose up -d sind folgende Dify-Komponenten verfügbar:

API-Endpunkt:
http://localhost/v1
Wird vom Frontend genutzt für Chat-Anfragen, Datei-Uploads etc.
→ Test: öffne die URL im Browser, du solltest eine JSON-Ausgabe wie { "welcome": "Dify OpenAPI", ... } sehen.

Admin-Oberfläche (Dify Studio):
http://localhost/apps
Über die Dify-Studio-Oberfläche kannst du:
• Apps konfigurieren (z. B. deinen E-Learning-Chatbot)
• API-Keys generieren und verwalten
• Wissen (Knowledge Base) hinzufügen oder bearbeiten
• Prompts und RAG-Parameter anpassen

Wichtig: Alle Einstellungen bleiben durch das Volume chatbot_pgdata dauerhaft erhalten, auch nach Neustarts.

### Workflow-Struktur in Dify

Die Anwendung folgt einem modularen Workflow: 1. Der Nutzer gibt über das Frontend eine Nachricht ein. 2. Diese Nachricht wird an die lokale Dify-API (Dify /v1/chat-messages) übermittelt. 3. Dify prüft anhand der Retrieval-Einstellungen, ob relevante Inhalte in der angebundenen Wissensdatenbank existieren. 4. Falls passende Inhalte vorhanden sind, werden sie dem LLM als Kontext übergeben (RAG). 5. Die Antwort des LLM wird an das Frontend zurückgegeben.

Die Kommunikation zwischen Frontend und API erfolgt via HTTP POST an /v1/chat-messages. Der API-Key wird im Frontend über eine Umgebungsvariable (VITE_API_KEY) bereitgestellt und in der Authorization-Header-Zeile gesetzt. Somit ist ein sicherer Zugriff auf den LLM-Agenten gewährleistet.

Die Dify-Anwendung wird vollständig lokal mit Docker betrieben. Dadurch ist der gesamte Ablauf offline möglich, und es werden keine externen Server benötigt.

### API-Key & Umgebungsvariablen

Um das Frontend mit deiner lokalen Dify-Instanz zu verbinden, braucht es einen gültigen API-Key und die passende Endpoint-URL als Umgebungsvariablen.

1. API-Key in Dify erzeugen
   – http://localhost/apps öffnen → Workspace-Menü API Keys
   – Create new Secret key anklicken und den angezeigten Schlüssel (app\_…) kopieren
2. .env.local im Frontend-Root anlegen
   Inhalt der Datei:
   VITE_API_ENDPOINT=http://localhost/v1
   VITE_API_KEY= (hier KEY
3. Frontend neu starten
   Terminal beenden (Ctrl +C) und erneut npm run dev ausführen, erst dann werden die neuen Variablen eingelesen.

### Automatisierter Build (CI/CD)

In `.gitlab-ci.yml` ist eine einfache Pipeline definiert, die bei Änderungen automatisch einen Produktions-Build (`npm run build`) erstellt und ein Docker-Image baut.

### Docker-Setup für lokale Nutzung

Falls du den Chatbot lokal ausführen möchtest, kannst du ihn mit Docker starten:

```bash
docker-compose up -d
```

## Einbettung des Chatbots

Der Chatbot kann mit einem `<iframe>` in eine Webseite eingebettet werden. Füge den folgenden Code in den HTML-Quellcode deiner Webseite ein:

```html
<iframe
  src="http://<SERVER_ANGEBEN>:3001/"
  width="400"
  height="500"
  style="border:none; border-radius:15px; overflow:hidden;"
  allowtransparency="true"
  scrolling="no"
></iframe>
```

Passe <SERVER_ANGEBEN>:3001 auf die tatsächliche Adresse deines Deployments an.
(z.B. http://localhost:3001/ für lokal, oder https://chatbot.tu-darmstadt.de/)

Falls du den Chatbot als Button öffnen möchtest, kannst du diesen Code verwenden:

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
        overflow: auto;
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
        box-shadow: 0px 4px 6px rgba(0, 0, 0, 0.2);
        z-index: 1000;
        overflow: hidden;
      }

      #chat-button img {
        width: 80%;
        height: 80%;
        object-fit: contain;
        object-position: center;
      }

      #chat-container {
        position: fixed;
        bottom: 85px;
        right: 20px;
        width: 400px;
        height: 500px;
        border-radius: 15px;
        box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.3);
        display: none;
        background: white;
        overflow: hidden;
      }

      #chat-iframe {
        width: 100%;
        height: 100%;
        border: none;
        border-radius: 15px;
        background-color: white;
        position: absolute;
        top: 0;
        left: 0;
        overflow: hidden;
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
      ></iframe>
    </div>

    <script>
      document.getElementById('chat-button').addEventListener('click', function () {
        var chatContainer = document.getElementById('chat-container')
        var iconUp = document.getElementById('chat-icon-up')
        var iconDown = document.getElementById('chat-icon-down')

        var isVisible = chatContainer.style.display === 'block'

        chatContainer.style.display = isVisible ? 'none' : 'block'
        iconUp.style.display = isVisible ? 'block' : 'none'
        iconDown.style.display = isVisible ? 'none' : 'block'
      })
    </script>
  </body>
</html>
```
