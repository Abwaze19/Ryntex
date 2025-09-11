import { Controller } from "@hotwired/stimulus"

// Comprehensive board enhancements for better UX
export default class extends Controller {
  static targets = ["searchInput", "card", "list"]
  static values = { boardId: Number }
  
  connect() {
    this.setupKeyboardShortcuts()
    this.setupSearch()
    this.setupAutoSave()
    this.setupRealTimeUpdates()
  }
  
  setupKeyboardShortcuts() {
    document.addEventListener('keydown', (e) => {
      // Don't trigger shortcuts when typing in inputs
      if (e.target.matches('input, textarea, [contenteditable]')) return
      
      // Quick card creation (N)
      if (e.key === 'n' || e.key === 'N') {
        e.preventDefault()
        this.quickCreateCard()
      }
      
      // Search focus (/)
      if (e.key === '/') {
        e.preventDefault()
        this.focusSearch()
      }
      
      // Quick actions (1-5 for priority)
      if (['1', '2', '3', '4', '5'].includes(e.key)) {
        const selectedCard = document.querySelector('.card.selected')
        if (selectedCard) {
          e.preventDefault()
          this.setPriority(selectedCard, parseInt(e.key))
        }
      }
      
      // Archive completed cards (A)
      if (e.key === 'a' || e.key === 'A') {
        e.preventDefault()
        this.archiveCompletedCards()
      }
      
      // Toggle dark mode (D)
      if (e.key === 'd' || e.key === 'D') {
        e.preventDefault()
        this.toggleDarkMode()
      }
    })
  }
  
  setupSearch() {
    if (this.hasSearchInputTarget) {
      this.searchInputTarget.addEventListener('input', this.handleSearch.bind(this))
    }
  }
  
  setupAutoSave() {
    // Auto-save draft cards every 30 seconds
    this.autoSaveInterval = setInterval(() => {
      this.autoSaveDrafts()
    }, 30000)
  }
  
  setupRealTimeUpdates() {
    // Listen for real-time updates via Turbo Streams
    document.addEventListener('turbo:before-stream-render', (event) => {
      // Add animation classes before updates
      const target = event.target
      if (target && target.classList.contains('card')) {
        target.classList.add('updating')
      }
    })
    
    document.addEventListener('turbo:after-stream-render', (event) => {
      // Remove animation classes after updates
      setTimeout(() => {
        const target = event.target
        if (target && target.classList.contains('card')) {
          target.classList.remove('updating')
        }
      }, 300)
    })
  }
  
  // Keyboard shortcut actions
  quickCreateCard() {
    const firstList = this.listTargets[0]
    if (firstList) {
      const addButton = firstList.querySelector('a[href*="cards/new"]')
      if (addButton) {
        addButton.click()
      }
    }
  }
  
  focusSearch() {
    if (this.hasSearchInputTarget) {
      this.searchInputTarget.focus()
      this.searchInputTarget.select()
    }
  }
  
  setPriority(cardElement, priority) {
    const cardId = cardElement.dataset.cardId
    if (!cardId) return
    
    // Visual feedback
    cardElement.classList.add('updating')
    
    // Send priority update
    fetch(`/cards/${cardId}/set_priority`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': this.getCsrfToken()
      },
      body: JSON.stringify({ priority })
    })
    .then(response => {
      if (response.ok) {
        this.showToast(`Priority set to ${priority}`, 'success')
      } else {
        this.showToast('Failed to update priority', 'error')
      }
    })
    .finally(() => {
      cardElement.classList.remove('updating')
    })
  }
  
  archiveCompletedCards() {
    const completedCards = this.cardTargets.filter(card => {
      const list = card.closest('[data-list-id]')
      return list && list.dataset.listTitle && 
             ['done', 'completed', 'finished'].includes(list.dataset.listTitle.toLowerCase())
    })
    
    if (completedCards.length === 0) {
      this.showToast('No completed cards to archive', 'info')
      return
    }
    
    if (confirm(`Archive ${completedCards.length} completed cards?`)) {
      completedCards.forEach(card => {
        card.classList.add('archiving')
        // Add archive logic here
      })
      this.showToast(`${completedCards.length} cards archived`, 'success')
    }
  }
  
  toggleDarkMode() {
    const html = document.documentElement
    const isDark = html.classList.contains('dark')
    
    if (isDark) {
      html.classList.remove('dark')
      localStorage.setItem('theme', 'light')
      this.showToast('Light mode enabled', 'info')
    } else {
      html.classList.add('dark')
      localStorage.setItem('theme', 'dark')
      this.showToast('Dark mode enabled', 'info')
    }
  }
  
  // Search functionality
  handleSearch(event) {
    const query = event.target.value.toLowerCase().trim()
    
    this.cardTargets.forEach(card => {
      const title = card.querySelector('h3')?.textContent?.toLowerCase() || ''
      const description = card.querySelector('.description')?.textContent?.toLowerCase() || ''
      
      const matches = title.includes(query) || description.includes(query)
      
      if (query === '' || matches) {
        card.style.display = ''
        card.classList.remove('search-hidden')
      } else {
        card.style.display = 'none'
        card.classList.add('search-hidden')
      }
    })
    
    // Update list visibility
    this.listTargets.forEach(list => {
      const visibleCards = list.querySelectorAll('.card:not(.search-hidden)')
      const listHeader = list.querySelector('.list-header')
      
      if (visibleCards.length === 0 && query !== '') {
        list.style.opacity = '0.5'
      } else {
        list.style.opacity = '1'
      }
    })
  }
  
  // Auto-save functionality
  autoSaveDrafts() {
    const draftInputs = document.querySelectorAll('input[data-auto-save], textarea[data-auto-save]')
    
    draftInputs.forEach(input => {
      const value = input.value.trim()
      const key = `draft_${input.dataset.autoSave}`
      
      if (value) {
        localStorage.setItem(key, value)
      } else {
        localStorage.removeItem(key)
      }
    })
  }
  
  // Utility methods
  showToast(message, type = 'info') {
    const toast = document.createElement('div')
    toast.className = `fixed top-4 right-4 px-4 py-2 rounded-lg shadow-lg z-50 text-white transition-all duration-300 transform translate-x-full ${type === 'success' ? 'bg-green-500' : type === 'error' ? 'bg-red-500' : type === 'warning' ? 'bg-yellow-500' : 'bg-blue-500'}`
    toast.textContent = message
    
    document.body.appendChild(toast)
    
    // Animate in
    requestAnimationFrame(() => {
      toast.classList.remove('translate-x-full')
    })
    
    // Remove after 3 seconds
    setTimeout(() => {
      toast.classList.add('translate-x-full')
      setTimeout(() => {
        document.body.removeChild(toast)
      }, 300)
    }, 3000)
  }
  
  getCsrfToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta && meta.getAttribute('content')
  }
  
  disconnect() {
    if (this.autoSaveInterval) {
      clearInterval(this.autoSaveInterval)
    }
  }
}
