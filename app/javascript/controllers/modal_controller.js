import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay", "panel"]

  connect() {
    this.element.classList.add('hidden')
  }

  open() {
    this.element.classList.remove('hidden')
    document.body.classList.add('overflow-hidden')
    
    // Add animation classes
    setTimeout(() => {
      this.overlayTarget.classList.add('animate-fade-in')
      this.panelTarget.classList.add('animate-slide-in-up')
    }, 10)
    
    // Focus management
    const firstInput = this.panelTarget.querySelector('input, textarea, select, button')
    if (firstInput) {
      setTimeout(() => firstInput.focus(), 100)
    }
  }

  close() {
    // Remove animation classes
    this.overlayTarget.classList.remove('animate-fade-in')
    this.panelTarget.classList.remove('animate-slide-in-up')
    
    // Wait for animation to complete
    setTimeout(() => {
      this.element.classList.add('hidden')
      document.body.classList.remove('overflow-hidden')
    }, 200)
  }

  overlayClick(e) {
    if (e.target === this.overlayTarget) this.close()
  }

  // Handle escape key
  keydown(event) {
    if (event.key === 'Escape') {
      this.close()
    }
  }
}


