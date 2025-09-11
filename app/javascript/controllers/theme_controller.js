import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["icon"]

  connect() {
    // Initialize theme on page load
    this.initializeTheme()
    
    // Listen for system theme changes
    if (window.matchMedia) {
      window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
        if (!localStorage.getItem('theme')) {
          this.setTheme(e.matches ? 'dark' : 'light')
        }
      })
    }
  }

  initializeTheme() {
    const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches
    const saved = localStorage.getItem('theme')
    const shouldBeDark = saved ? saved === 'dark' : prefersDark
    
    this.setTheme(shouldBeDark ? 'dark' : 'light')
  }

  toggle() {
    const isDark = document.documentElement.classList.contains('dark')
    const newTheme = isDark ? 'light' : 'dark'
    this.setTheme(newTheme)
    localStorage.setItem('theme', newTheme)
  }

  setTheme(theme) {
    const isDark = theme === 'dark'
    document.documentElement.classList.toggle('dark', isDark)
    
    // Also update the html element for better compatibility
    document.documentElement.setAttribute('data-theme', theme)
    
    this.updateIcon()
    
    // Dispatch custom event for other components
    window.dispatchEvent(new CustomEvent('themeChanged', { detail: { theme } }))
  }

  updateIcon() {
    // Find all theme icons on the page
    const icons = document.querySelectorAll('[data-theme-target="icon"]')
    const isDark = document.documentElement.classList.contains('dark')
    
    icons.forEach(icon => {
      const path = icon.querySelector('path')
      if (path) {
        if (isDark) {
          // Moon icon
          path.setAttribute('d', 'M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z')
          path.setAttribute('stroke-linecap', 'round')
          path.setAttribute('stroke-linejoin', 'round')
        } else {
          // Sun icon
          path.setAttribute('d', 'M12 3v1m0 16v1m9-9h-1M4 12H3m15.364 6.364l-.707-.707M6.343 6.343l-.707-.707m12.728 0l-.707.707M6.343 17.657l-.707.707M16 12a4 4 0 11-8 0 4 4 0 018 0z')
          path.setAttribute('stroke-linecap', 'round')
          path.setAttribute('stroke-linejoin', 'round')
        }
      }
    })
  }
}


