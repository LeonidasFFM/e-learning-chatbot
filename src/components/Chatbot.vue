<template>
  <div
    class="chatbot-container"
    :style="{ '--primary-color': primaryColor, '--secondary-color': secondaryColor }"
  >
    <div class="chat-header">TU Darmstadt Chatbot</div>
    <div class="chat-window" ref="chatWindow">
      <div v-for="(message, index) in messages" :key="index" :class="['message', message.sender]">
        <img v-if="message.sender === 'bot'" src="../assets/logo.svg" class="bot-logo" />
        <span v-html="message.text"></span>
        <!-- Lade-Animation der drei Punkte, nur wenn noch keine Antwort vom Bot da ist -->
        <div v-if="message.isLoading && !message.text" class="loading-dots">
          <span>.</span><span>.</span><span>.</span>
        </div>
      </div>
    </div>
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

// Typ für Nachrichten
type Message = {
  text: string
  sender: 'user' | 'bot'
  isLoading?: boolean
}

// Ref für den Chat-Verlauf und Eingabefeld
const conversationId = ref('')
const messages = ref<Message[]>([])
const userInput = ref('')
const chatWindow = ref<HTMLElement | null>(null) // Explizite Typisierung für das Ref

// Props für Farben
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

// Funktion zum Senden der Nachricht
const sendMessage = async (): Promise<void> => {
  if (userInput.value.trim() === '') return
  messages.value.push({ text: userInput.value, sender: 'user' })
  const userMessage = userInput.value
  userInput.value = ''

  // Ladeanimation für den Bot anzeigen
  messages.value.push({ text: '', sender: 'bot', isLoading: true })

  try {
    const response = await makeApiRequest(userMessage)
    typeMessage(response)
  } catch (error) {
    console.error('Error sending message:', error)
    typeMessage('Sorry, es ist leider ein Fehler aufgetreten.')
  }
}

// Funktion für das Tippen der Nachricht
const typeMessage = (text: string): void => {
  let i = 0
  const typedText = ref('')
  const interval = setInterval(() => {
    if (i < text.length) {
      typedText.value += text[i]
      i++
      messages.value[messages.value.length - 1].text = typedText.value
    } else {
      clearInterval(interval)
      // Entferne die Ladeanimation, sobald die Nachricht getippt wurde
      messages.value[messages.value.length - 1].isLoading = false
    }
  }, 30)
}

// API-Anfrage
const makeApiRequest = async (message: string): Promise<string> => {
  try {
    const response = await fetch('http://localhost/v1/chat-messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer app-zm7PfgSmXAaIfHQVlWsdmhWv',
      },
      body: JSON.stringify({
        inputs: {},
        query: message,
        response_mode: 'blocking',
        conversation_id: conversationId.value,
        user: 'abc-123',
        files: [],
      }),
    })

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`)
    }

    const data = await response.json()
    conversationId.value = data.conversation_id
    return data.answer
  } catch (error) {
    console.error('API request failed:', error)
    throw error
  }
}

// Nachrichten beobachten und scrollen
watch(messages, () => {
  setTimeout(() => {
    if (chatWindow.value) {
      chatWindow.value.scrollTop = chatWindow.value.scrollHeight
    }
  }, 0)
})

// Bot-Nachricht beim Start
onMounted(() => {
  setTimeout(() => {
    messages.value.push({ text: 'Hallo, wie kann ich Dir heute helfen?', sender: 'bot' })
    typeMessage('Hallo, wie kann ich Dir heute helfen?')
  }, 1000) // Verzögerung von 1 Sekunde
})
</script>

<style scoped>
@font-face {
  font-family: 'FigtreeVF';
  src: url('https://fonts.example.com/FigtreeVF.woff2') format('woff2');
  font-weight: 100 1000;
  font-display: swap;
}

.chatbot-container {
  position: fixed; /* Fixiert den Chatbot unten rechts */
  bottom: 20px;
  right: 20px;
  width: 400px;
  height: 500px;
  border: 1px solid #ccc;
  border-radius: 8px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  font-family: 'FigtreeVF', serif;
  background-color: transparent !important; /* Hintergrund transparent setzen */
}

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

chat-window {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
  background-color: transparent !important; /* Hintergrund entfernen */
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
}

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

.message.user {
  background-color: var(--primary-color);
  color: white;
  align-self: flex-end; /* Richtet die Nachricht rechts aus */
  margin-left: auto;
  margin-right: 0;
  font-family: 'FigtreeVF', sans-serif;
  font-size: 14px;
}

.message.bot {
  background-color: var(--secondary-color);
  color: #333;
  display: flex;
  align-items: center;
  font-family: 'FigtreeVF', sans-serif;
  font-size: 14px;
}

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

.bot-logo {
  width: 24px;
  height: 24px;
  flex-shrink: 0;
  margin-right: 8px;
  align-self: flex-start;
}

.loading-dots {
  display: flex;
  align-items: center;
  justify-content: center;
  margin-left: 1px;
  font-size: 20px;
  height: 24px; /* Erhöhe die Höhe, um den vertikalen Abstand zu korrigieren */
  margin-top: -10px; /* Leichten negativen Abstand hinzufügen, um die Punkte weiter nach oben zu verschieben */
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

.input-area {
  display: flex;
  padding: 10px;
  background-color: transparent !important; /* Hintergrund entfernen */
}

input {
  flex: 1;
  padding: 8px 12px;
  border: 1px solid var(--primary-color);
  border-radius: 20px;
  margin-right: 10px;
  font-family: 'FigtreeVF', sans-serif;
  font-size: 14px;
}

input::placeholder {
  font-style: italic;
}

button {
  background-color: var(--primary-color);
  color: white;
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: background-color 0.3s ease;
  padding: 0;
}

button img.send-icon {
  width: 18px;
  height: 18px;
  display: block;
  margin-top: 2px;
  margin-right: 2px;
}
</style>
