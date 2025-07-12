import { Controller } from "@hotwired/stimulus"

// Rails 8 Stimulus와 Turbo 8 연동
export default class extends Controller {
  static targets = ["messageInput", "submitButton"]
  static values = { sessionId: String }
  
  connect() {
    console.log("Chat controller connected")
    this.scrollToBottom()
    
    // WebSocket 연결 (Action Cable)
    this.setupActionCable()
  }
  
  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }
  
  // Action Cable 설정
  setupActionCable() {
    if (this.sessionIdValue) {
      // Rails 8의 Solid Cable 사용
      this.subscription = App.cable.subscriptions.create(
        { channel: "ChatChannel", session_id: this.sessionIdValue },
        {
          received: (data) => {
            this.handleMessage(data)
          }
        }
      )
    }
  }
  
  // 메시지 전송
  sendMessage(event) {
    event.preventDefault()
    
    const message = this.messageInputTarget.value.trim()
    if (!message) return
    
    // 버튼 비활성화
    this.submitButtonTarget.disabled = true
    this.submitButtonTarget.textContent = "전송 중..."
    
    // 폼 제출 (Turbo 8 사용)
    const form = event.target
    const formData = new FormData(form)
    
    fetch(form.action, {
      method: 'POST',
      body: formData,
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'text/vnd.turbo-stream.html'
      }
    })
    .then(response => response.text())
    .then(html => {
      // Turbo Stream 처리
      Turbo.renderStreamMessage(html)
      this.messageInputTarget.value = ""
      this.scrollToBottom()
    })
    .catch(error => {
      console.error('Error:', error)
      this.showError("메시지 전송에 실패했습니다.")
    })
    .finally(() => {
      this.submitButtonTarget.disabled = false
      this.submitButtonTarget.textContent = "전송"
    })
  }
  
  // 빠른 응답 버튼 클릭
  quickResponse(event) {
    event.preventDefault()
    
    const button = event.target.closest('button')
    button.disabled = true
    
    const form = event.target.closest('form')
    const formData = new FormData(form)
    
    fetch(form.action, {
      method: 'POST',
      body: formData,
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'text/vnd.turbo-stream.html'
      }
    })
    .then(response => response.text())
    .then(html => {
      Turbo.renderStreamMessage(html)
      this.scrollToBottom()
    })
    .catch(error => {
      console.error('Error:', error)
      this.showError("요청 처리에 실패했습니다.")
    })
    .finally(() => {
      button.disabled = false
    })
  }
  
  // 키보드 이벤트 처리
  handleKeydown(event) {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault()
      this.sendMessage(event)
    }
  }
  
  // WebSocket 메시지 처리
  handleMessage(data) {
    if (data.type === 'message') {
      this.addAIMessage(data.content, data.timestamp)
      this.removeTypingIndicator()
    } else if (data.type === 'error') {
      this.showError(data.content)
      this.removeTypingIndicator()
    }
  }
  
  // AI 메시지 추가
  addAIMessage(content, timestamp) {
    const messagesContainer = document.getElementById('messages')
    const messageHTML = `
      <div class="flex items-start space-x-3 animate-slide-up">
        <div class="flex-shrink-0">
          <div class="w-8 h-8 bg-gradient-to-r from-mint-400 to-mint-500 rounded-full flex items-center justify-center">
            <span class="text-white text-sm font-bold">AI</span>
          </div>
        </div>
        <div class="chat-bubble-ai">
          <div class="whitespace-pre-wrap">${content}</div>
          <div class="text-xs text-gray-500 mt-2">${timestamp}</div>
        </div>
      </div>
    `
    messagesContainer.insertAdjacentHTML('beforeend', messageHTML)
    this.scrollToBottom()
  }
  
  // 타이핑 인디케이터 제거
  removeTypingIndicator() {
    const indicator = document.getElementById('typing-indicator')
    if (indicator) {
      indicator.remove()
    }
  }
  
  // 에러 메시지 표시
  showError(message) {
    const messagesContainer = document.getElementById('messages')
    const errorHTML = `
      <div class="flex items-start space-x-3 animate-slide-up">
        <div class="flex-shrink-0">
          <div class="w-8 h-8 bg-red-400 rounded-full flex items-center justify-center">
            <span class="text-white text-sm font-bold">!</span>
          </div>
        </div>
        <div class="bg-red-50 border border-red-200 text-red-800 rounded-2xl rounded-bl-md px-4 py-2 max-w-xs">
          <div>${message}</div>
          <div class="text-xs text-red-600 mt-2">
            ${new Date().toLocaleTimeString('ko-KR', { hour: '2-digit', minute: '2-digit' })}
          </div>
        </div>
      </div>
    `
    messagesContainer.insertAdjacentHTML('beforeend', errorHTML)
    this.scrollToBottom()
  }
  
  // 스크롤을 맨 아래로
  scrollToBottom() {
    const container = document.getElementById('chat-container')
    if (container) {
      setTimeout(() => {
        container.scrollTop = container.scrollHeight
      }, 100)
    }
  }
  
  // 남은 횟수 업데이트
  updateRemainingCount() {
    const countElement = document.getElementById('remaining-count')
    if (countElement) {
      const current = parseInt(countElement.textContent)
      if (current > 0) {
        countElement.textContent = current - 1
      }
    }
  }
} 