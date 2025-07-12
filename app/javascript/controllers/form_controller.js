import { Controller } from "@hotwired/stimulus"

// Rails 8 Turbo 8과 연동된 폼 컨트롤러
export default class extends Controller {
  static targets = ["submit"]
  
  connect() {
    console.log("Form controller connected")
  }
  
  // 폼 제출 처리
  submit(event) {
    event.preventDefault()
    
    const form = event.target
    const submitButton = this.submitTarget
    
    // 버튼 상태 변경
    this.disableSubmit(submitButton)
    
    // Turbo 8을 사용한 폼 제출
    const formData = new FormData(form)
    
    fetch(form.action, {
      method: form.method,
      body: formData,
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'text/vnd.turbo-stream.html'
      }
    })
    .then(response => {
      if (response.ok) {
        return response.text()
      }
      throw new Error('Network response was not ok')
    })
    .then(html => {
      // Turbo Stream 처리
      Turbo.renderStreamMessage(html)
      this.showSuccess()
    })
    .catch(error => {
      console.error('Error:', error)
      this.showError("요청 처리 중 오류가 발생했습니다.")
    })
    .finally(() => {
      this.enableSubmit(submitButton)
    })
  }
  
  // 버튼 비활성화
  disableSubmit(button) {
    button.disabled = true
    button.dataset.originalText = button.textContent
    button.textContent = "처리 중..."
  }
  
  // 버튼 활성화
  enableSubmit(button) {
    button.disabled = false
    button.textContent = button.dataset.originalText || "제출"
  }
  
  // 성공 메시지 표시
  showSuccess() {
    // Rails 8의 Turbo 8 morphing 기능 활용
    this.showNotification("성공적으로 처리되었습니다!", "success")
  }
  
  // 에러 메시지 표시
  showError(message) {
    this.showNotification(message, "error")
  }
  
  // 알림 표시
  showNotification(message, type) {
    const notification = document.createElement('div')
    notification.className = `fixed top-4 right-4 z-50 px-6 py-4 rounded-lg shadow-lg animate-fade-in ${
      type === 'success' 
        ? 'bg-green-500 text-white' 
        : 'bg-red-500 text-white'
    }`
    notification.textContent = message
    
    document.body.appendChild(notification)
    
    // 3초 후 자동 제거
    setTimeout(() => {
      notification.classList.add('animate-fade-out')
      setTimeout(() => {
        document.body.removeChild(notification)
      }, 300)
    }, 3000)
  }
  
  // 이메일 유효성 검사
  validateEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    return emailRegex.test(email)
  }
  
  // 실시간 유효성 검사
  validateField(event) {
    const field = event.target
    const value = field.value.trim()
    
    if (field.type === 'email') {
      if (value && !this.validateEmail(value)) {
        this.showFieldError(field, "올바른 이메일 주소를 입력해주세요.")
      } else {
        this.clearFieldError(field)
      }
    }
    
    if (field.required && !value) {
      this.showFieldError(field, "필수 입력 항목입니다.")
    } else if (field.type !== 'email' || this.validateEmail(value)) {
      this.clearFieldError(field)
    }
  }
  
  // 필드 에러 표시
  showFieldError(field, message) {
    field.classList.add('border-red-300', 'bg-red-50')
    field.classList.remove('border-gray-300')
    
    let errorElement = field.parentNode.querySelector('.field-error')
    if (!errorElement) {
      errorElement = document.createElement('p')
      errorElement.className = 'field-error text-red-500 text-sm mt-1'
      field.parentNode.appendChild(errorElement)
    }
    errorElement.textContent = message
  }
  
  // 필드 에러 제거
  clearFieldError(field) {
    field.classList.remove('border-red-300', 'bg-red-50')
    field.classList.add('border-gray-300')
    
    const errorElement = field.parentNode.querySelector('.field-error')
    if (errorElement) {
      errorElement.remove()
    }
  }
} 