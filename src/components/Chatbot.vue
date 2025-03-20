<template>
  <div class="chatbot-container">
    <div class="chat-header">E-Learning Chatbot</div>
    <div class="chat-window" ref="chatWindow">
      <div v-for="(message, index) in messages" :key="index" :class="['message', message.sender]">
        <img v-if="message.sender === 'bot'" src="../assets/logo.svg" class="bot-logo" />
        <span v-html="message.text"></span>
        <div v-if="message.isLoading" class="loading-dots">
          <span>.</span><span>.</span><span>.</span>
        </div>
      </div>
    </div>
    <div class="input-area">
      <input
        v-model="userInput"
        @keyup.enter="sendMessage"
        placeholder="Schreibe Deine Nachricht..."
      />
      <button @click="sendMessage">
        <img src="../assets/arrow-icon.svg" alt="Senden" class="send-icon" />
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'

type Message = { text: string; sender: 'user' | 'bot'; isLoading?: boolean }

const messages = ref<Message[]>([])
const userInput = ref('')
const chatWindow = ref<HTMLElement | null>(null)
const conversationId = ref('')

const sendMessage = async () => {
  if (!userInput.value.trim()) return
  messages.value.push({ text: userInput.value, sender: 'user' })
  const userMessage = userInput.value
  userInput.value = ''

  messages.value.push({ text: '', sender: 'bot', isLoading: true })

  try {
    const response = await fetch('http://localhost/v1/chat-messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer app-2neBTGCabIAsEgXAQN82lN7Y',
      },
      body: JSON.stringify({
        inputs: {},
        query: userMessage,
        response_mode: 'blocking',
        conversation_id: conversationId.value,
        user: 'abc-123',
      }),
    })

    if (!response.ok) throw new Error(`HTTP error! Status: ${response.status}`)

    const data = await response.json()
    conversationId.value = data.conversation_id
    typeMessage(data.answer)
  } catch (error) {
    console.error('API-Fehler:', error)
    typeMessage('Fehler bei der Kommunikation.')
  }
}

const typeMessage = (text: string) => {
  let i = 0
  const typedText = ref('')
  const interval = setInterval(() => {
    if (i < text.length) {
      typedText.value += text[i]
      messages.value[messages.value.length - 1].text = typedText.value
      i++
    } else {
      clearInterval(interval)
      messages.value[messages.value.length - 1].isLoading = false
    }
  }, 30)
}

watch(messages, () => {
  setTimeout(
    () => chatWindow.value?.scrollTo({ top: chatWindow.value.scrollHeight, behavior: 'smooth' }),
    100,
  )
})

onMounted(() => {
  setTimeout(() => {
    messages.value.push({ text: 'Hallo, wie kann ich Dir helfen?', sender: 'bot' })
    typeMessage('Hallo, wie kann ich Dir helfen?')
  }, 1000)
})
</script>

<style scoped>
.chatbot-container {
  position: fixed;
  bottom: 0;
  right: 0;
  width: 400px;
  height: 500px;
  border-radius: 8px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  font-family: Arial, sans-serif;
  background: white;
  box-shadow: 0 4px 10px rgba(0, 0, 0, 0.3);
}

.chat-header {
  background: #005aa9;
  color: white;
  padding: 10px;
  text-align: center;
  font-weight: bold;
}

.chat-window {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
  background: #f9f9f9;
}

.message {
  margin-bottom: 10px;
  padding: 7px 12px;
  border-radius: 18px;
  max-width: 80%;
  display: flex;
  align-items: flex-start;
}

.message.user {
  background: #005aa9;
  color: white;
  align-self: flex-end;
}

.message.bot {
  background: #ecf0f1;
  color: #333;
}

.bot-logo {
  width: 24px;
  height: 24px;
  margin-right: 8px;
}

.loading-dots {
  font-size: 20px;
  height: 24px;
  display: flex;
  align-items: center;
}

@keyframes dot {
  0%,
  100% {
    opacity: 0;
  }
  50% {
    opacity: 1;
  }
}

.input-area {
  display: flex;
  padding: 10px;
  background: white;
}

input {
  flex: 1;
  padding: 8px;
  border: 1px solid #005aa9;
  border-radius: 20px;
  font-size: 14px;
}

button {
  background: #005aa9;
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.send-icon {
  width: 18px;
  height: 18px;
}
</style>
