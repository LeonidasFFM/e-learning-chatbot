<template>
  <div
    class="chatbot-container"
    :style="{ '--primary-color': primaryColor, '--secondary-color': secondaryColor }"
  >
    <div class="chat-header">E-Learning Chatbot</div>
    <div class="chat-window" ref="chatWindow">
      <div v-for="(message, index) in messages" :key="index" :class="['message', message.sender]">
        <!-- Bot-Logo wird angezeigt, wenn die Nachricht vom Bot kommt -->
        <img v-if="message.sender === 'bot'" src="../assets/logo.svg" class="bot-logo" />
        <span v-html="message.text"></span>

        <!-- Ladeanimation für Bot-Nachrichten -->
        <div v-if="message.isLoading && !message.text" class="loading-dots">
          <span>.</span><span>.</span><span>.</span>
        </div>
      </div>
    </div>

    <!-- Eingabebereich für den Benutzer -->
    <div class="input-area">
      <input
        v-model="userInput"
        @keyup.enter="sendMessage"
        placeholder="Schreibe Deine Nachricht..."
        :style="{ borderColor: primaryColor }"
      />
      <button @click="sendMessage" :style="{ backgroundColor: primaryColor }">
        <img src="../assets/arrow-icon.svg" alt="Send" class="send-icon" />
      </button>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { ref, onMounted, watch } from 'vue'

// Definition des Typs für Nachrichten
// Eine Nachricht hat einen Text, einen Sender (Benutzer oder Bot) und optional eine Ladeanimation
type Message = {
  text: string
  sender: 'user' | 'bot'
  isLoading?: boolean
}

// Reaktive Variablen für den Chat-Verlauf und die Benutzereingabe
const conversationId = ref('') // Speichert die Konversations-ID
const messages = ref<Message[]>([]) // Enthält die Liste der Nachrichten
const userInput = ref('') // Speichert die Benutzereingabe
const chatWindow = ref<HTMLElement | null>(null) // Referenz für das Chat-Fenster

// Eigenschaften (Props) für anpassbare Farben
const props = defineProps({
  primaryColor: {
    type: String,
    default: '#005AA9',
  },
  secondaryColor: {
    type: String,
    default: '#ecf0f1',
  },
})

// Funktion zum Senden einer Nachricht
const sendMessage = async (): Promise<void> => {
  if (userInput.value.trim() === '') return

  messages.value.push({ text: userInput.value, sender: 'user' })

  const userMessage = userInput.value
  userInput.value = ''

  messages.value.push({ text: '', sender: 'bot', isLoading: true })

  try {
    await makeApiRequest(userMessage)
  } catch (error) {
    console.error('Error sending message:', error)
    messages.value[messages.value.length - 1].text = 'Sorry, es ist leider ein Fehler aufgetreten.'
    messages.value[messages.value.length - 1].isLoading = false
  }
}

// Funktion für die API-Anfrage
const makeApiRequest = async (message: string): Promise<void> => {
  try {
    const response = await fetch('http://localhost/v1/chat-messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${import.meta.env.VITE_API_KEY}`,
      },
      body: JSON.stringify({
        inputs: {},
        query: message,
        response_mode: 'streaming',
        conversation_id: conversationId.value,
        user: 'tud-chatbot-user',
        files: [],
      }),
    })

    if (!response.ok || !response.body) {
      throw new Error(`HTTP error! status: ${response.status}`) // Fehler werfen, falls die Anfrage fehlschlägt
    }

    const reader = response.body.getReader()
    const decoder = new TextDecoder('utf-8')
    let fullText = ''

    while (true) {
      const { done, value } = await reader.read()
      if (done) break

      const chunk = decoder.decode(value, { stream: true })
      const lines = chunk.split('\n')

      for (const line of lines) {
        if (line.startsWith('data:')) {
          const data = line.replace('data:', '').trim()
          if (data === '[DONE]') continue

          try {
            const parsed = JSON.parse(data)
            const token = parsed.answer || ''
            for (const char of token) {
              fullText += char
              messages.value[messages.value.length - 1].text = fullText
              await new Promise((resolve) => setTimeout(resolve, 15)) // Tipp-Geschwindigkeit
            }
          } catch (err) {
            console.error('Streaming parse error:', err)
          }
        }
      }
    }
  } catch (error) {
    console.error('Streaming API error:', error)
  }
}

// Beobachtet Änderungen in der Nachrichtenliste und scrollt automatisch nach unten
watch(messages, () => {
  setTimeout(() => {
    if (chatWindow.value) {
      chatWindow.value.scrollTop = chatWindow.value.scrollHeight // Scrollt das Chat-Fenster nach unten
    }
  }, 0)
})

// Zeigt eine initiale Bot-Nachricht beim Laden der Komponente
onMounted(() => {
  setTimeout(() => {
    messages.value.push({ text: '', sender: 'bot', isLoading: true })
    makeApiRequest('Hallo, wie kann ich Dir heute helfen?')
  }, 1000)
})
</script>

<style scoped>
/* Einbindung einer benutzerdefinierten Schriftart */
@font-face {
  font-family: 'FigtreeVF';
  src: url('https://fonts.example.com/FigtreeVF.woff2') format('woff2');
  font-weight: 100 1000;
  font-display: swap;
}

/* Styling für den Chatbot-Container */
.chatbot-container {
  position: fixed; /* Fixiert den Chatbot an einer Stelle */
  bottom: 0; /* Am unteren Rand des Fensters */
  right: 0; /* Am rechten Rand des Fensters */
  width: 400px;
  height: 500px;
  border: 1px solid #ccc;
  border-radius: 8px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  font-family: 'FigtreeVF', serif;
  background-color: transparent !important;
  box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.3);
}

/* Styling für die Kopfzeile des Chatbots */
.chat-header {
  background-color: var(--primary-color);
  color: white;
  padding: 10px;
  text-align: center;
  font-size: 16px;
  font-weight: bold;
  position: sticky;
  top: 0;
  z-index: 10;
}

/* Styling für das Nachrichtenfenster */
.chat-window {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
  background-color: #f9f9f9;
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
  font-family: 'FigtreeVF', sans-serif;
}

/* Styling für Nachrichtenblöcke */
.message {
  margin-bottom: 10px;
  padding: 7px 12px;
  border-radius: 18px;
  width: fit-content;
  max-width: 80%;
  animation: fadeIn 0.3s ease-out;
  display: flex;
  align-items: flex-start;
}

/* Styling für Benutzer-Nachrichten */
.message.user {
  background-color: var(--primary-color);
  color: white;
  align-self: flex-end;
  margin-left: auto;
  margin-right: 0;
  font-size: 14px;
}

/* Styling für Bot-Nachrichten */
.message.bot {
  background-color: var(--secondary-color);
  color: #333;
  display: flex;
  align-items: center;
  font-size: 14px;
}

/* Animationsstil für das Einblenden von Nachrichten */
@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Styling für das Bot-Logo */
.bot-logo {
  width: 24px;
  height: 24px;
  flex-shrink: 0;
  margin-right: 8px;
  align-self: flex-start;
}

/* Styling für die Ladeanimation (Punkte) */
.loading-dots {
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 20px;
  height: 24px;
  margin-top: -10px;
}

.loading-dots span {
  animation: dot 1s infinite;
}

.loading-dots span:nth-child(1) {
  animation-delay: 0s;
}

.loading-dots span:nth-child(2) {
  animation-delay: 0.2s;
}

.loading-dots span:nth-child(3) {
  animation-delay: 0.4s;
}

/* Animationsstil für die Ladepunkte */
@keyframes dot {
  0% {
    opacity: 0;
  }
  50% {
    opacity: 1;
  }
  100% {
    opacity: 0;
  }
}

/* Styling für den Eingabebereich */
.input-area {
  display: flex;
  padding: 10px;
  background-color: white;
  gap: 5px;
}

/* Styling für das Eingabefeld */
input {
  flex: 1;
  padding: 8px 12px;
  border: 1px solid var(--primary-color);
  border-radius: 20px;
  font-size: 14px;
}

/* Styling für den Senden-Button */
button {
  background-color: var(--primary-color);
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

/* Styling für das Senden-Icon */
button img.send-icon {
  width: 18px;
  height: 18px;
}
</style>
