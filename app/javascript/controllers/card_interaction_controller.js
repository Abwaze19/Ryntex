import { Controller } from "@hotwired/stimulus"

// Enhanced card interactions for mobile and desktop
export default class extends Controller {
  static targets = ["card", "modal"]
  static values = { cardId: Number }
  
  connect() {
    this.setupCardInteractions()
  }
  
  setupCardInteractions() {
    // Add click handler for card opening
    this.element.addEventListener('click', this.handleCardClick.bind(this))
    this.element.addEventListener('keydown', this.handleKeydown.bind(this))
    
    // Prevent drag interference with click
    this.element.addEventListener('dragstart', this.handleDragStart.bind(this))
    this.element.addEventListener('dragend', this.handleDragEnd.bind(this))
  }
  
  handleCardClick(event) {
    // Don't open modal if clicking on action buttons, dropdowns, or interactive elements
    if (event.target.closest('button, a, [role="button"], [data-controller*="dropdown"], .dropdown')) {
      return
    }
    
    // Don't open during drag operations
    if (this.isDragging) {
      return
    }
    
    this.openCardModal()
  }
  
  handleKeydown(event) {
    // Open card with Enter or Space
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      this.openCardModal()
    }
  }
  
  handleDragStart(event) {
    this.isDragging = true
    this.element.style.cursor = 'grabbing'
  }
  
  handleDragEnd(event) {
    // Reset drag state after a short delay to prevent click interference
    setTimeout(() => {
      this.isDragging = false
      this.element.style.cursor = 'grab'
    }, 100)
  }
  
  openCardModal() {
    const cardId = this.cardIdValue || this.element.dataset.cardId
    if (!cardId) return
    
    // Find and open the modal for this card
    const modal = document.getElementById(`card-modal-${cardId}`)
    if (modal) {
      modal.classList.remove('hidden')
      
      // Focus the modal for accessibility
      const focusableElement = modal.querySelector('input, textarea, button, [tabindex]:not([tabindex="-1"])')
      if (focusableElement) {
        setTimeout(() => focusableElement.focus(), 100)
      }
      
      // Add body class to prevent scrolling
      document.body.classList.add('modal-open')
      
      // Add escape key handler
      this.escapeHandler = (e) => {
        if (e.key === 'Escape') {
          this.closeCardModal(modal)
        }
      }
      document.addEventListener('keydown', this.escapeHandler)
    }
  }
  
  closeCardModal(modal) {
    if (modal) {
      modal.classList.add('hidden')
      document.body.classList.remove('modal-open')
      
      // Remove escape handler
      if (this.escapeHandler) {
        document.removeEventListener('keydown', this.escapeHandler)
        this.escapeHandler = null
      }
      
      // Return focus to the card
      this.element.focus()
    }
  }
  
  // Action methods for Stimulus
  open() {
    this.openCardModal()
  }
  
  close(event) {
    const modal = event.target.closest('[id*="modal"]')
    this.closeCardModal(modal)
  }
  
  // Add visual feedback for interactions
  addHoverEffect() {
    this.element.classList.add('hover-scale')
  }
  
  removeHoverEffect() {
    this.element.classList.remove('hover-scale')
  }
  
  // Add loading state during operations
  showLoading() {
    this.element.classList.add('loading', 'pointer-events-none')
  }
  
  hideLoading() {
    this.element.classList.remove('loading', 'pointer-events-none')
  }
  
  // Add success feedback
  showSuccess() {
    this.element.classList.add('bg-green-50', 'dark:bg-green-900/20', 'border-green-200', 'dark:border-green-800')
    
    setTimeout(() => {
      this.element.classList.remove('bg-green-50', 'dark:bg-green-900/20', 'border-green-200', 'dark:border-green-800')
    }, 2000)
  }
  
  // Add error feedback
  showError() {
    this.element.classList.add('bg-red-50', 'dark:bg-red-900/20', 'border-red-200', 'dark:border-red-800')
    
    setTimeout(() => {
      this.element.classList.remove('bg-red-50', 'dark:bg-red-900/20', 'border-red-200', 'dark:border-red-800')
    }, 2000)
  }
}
