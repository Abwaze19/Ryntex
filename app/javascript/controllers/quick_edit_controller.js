import { Controller } from "@hotwired/stimulus"

// Quick inline editing for card titles and other fields
export default class extends Controller {
  static targets = ["field", "input", "display"]
  static values = { 
    url: String,
    field: String,
    value: String
  }
  
  connect() {
    this.originalValue = this.valueValue
  }
  
  edit() {
    // Hide display, show input
    this.displayTarget.classList.add('hidden')
    this.inputTarget.classList.remove('hidden')
    this.inputTarget.value = this.originalValue
    this.inputTarget.focus()
    this.inputTarget.select()
    
    // Add event listeners
    this.inputTarget.addEventListener('blur', this.save.bind(this))
    this.inputTarget.addEventListener('keydown', this.handleKeydown.bind(this))
  }
  
  handleKeydown(event) {
    if (event.key === 'Enter') {
      event.preventDefault()
      this.save()
    } else if (event.key === 'Escape') {
      this.cancel()
    }
  }
  
  save() {
    const newValue = this.inputTarget.value.trim()
    
    if (newValue === this.originalValue || newValue === '') {
      this.cancel()
      return
    }
    
    // Show loading state
    this.inputTarget.disabled = true
    this.inputTarget.classList.add('opacity-50')
    
    // Send update request
    const formData = new FormData()
    formData.append('_method', 'PATCH')
    formData.append(`card[${this.fieldValue}]`, newValue)
    formData.append('authenticity_token', this.getCsrfToken())
    
    fetch(this.urlValue, {
      method: 'POST',
      body: formData,
      headers: {
        'Accept': 'text/vnd.turbo-stream.html'
      }
    })
    .then(response => {
      if (response.ok) {
        // Update display value
        this.displayTarget.textContent = newValue
        this.originalValue = newValue
        this.valueValue = newValue
        this.showSuccess()
      } else {
        this.showError()
      }
    })
    .catch(() => {
      this.showError()
    })
    .finally(() => {
      this.resetInput()
    })
  }
  
  cancel() {
    this.resetInput()
  }
  
  resetInput() {
    this.inputTarget.disabled = false
    this.inputTarget.classList.remove('opacity-50')
    this.inputTarget.classList.add('hidden')
    this.displayTarget.classList.remove('hidden')
  }
  
  showSuccess() {
    this.element.classList.add('bg-green-50', 'dark:bg-green-900/20', 'border-green-200', 'dark:border-green-800')
    setTimeout(() => {
      this.element.classList.remove('bg-green-50', 'dark:bg-green-900/20', 'border-green-200', 'dark:border-green-800')
    }, 2000)
  }
  
  showError() {
    this.element.classList.add('bg-red-50', 'dark:bg-red-900/20', 'border-red-200', 'dark:border-red-800')
    setTimeout(() => {
      this.element.classList.remove('bg-red-50', 'dark:bg-red-900/20', 'border-red-200', 'dark:border-red-800')
    }, 2000)
    
    // Reset to original value
    this.inputTarget.value = this.originalValue
  }
  
  getCsrfToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta && meta.getAttribute('content')
  }
}
