import { Controller } from "@hotwired/stimulus"

// Enhanced responsive interactions and mobile optimization
export default class extends Controller {
  static targets = ["sidebar", "content", "modal", "dropdown"]
  static classes = ["hidden", "visible"]
  
  connect() {
    this.handleResize = this.handleResize.bind(this)
    this.handleScroll = this.handleScroll.bind(this)
    
    // Set up responsive behavior
    this.setupResponsiveLayout()
    this.setupTouchGestures()
    this.setupKeyboardShortcuts()
    
    // Listen for window events
    window.addEventListener("resize", this.handleResize)
    window.addEventListener("scroll", this.handleScroll, { passive: true })
    
    // Initial setup
    this.handleResize()
  }
  
  disconnect() {
    window.removeEventListener("resize", this.handleResize)
    window.removeEventListener("scroll", this.handleScroll)
  }
  
  setupResponsiveLayout() {
    // Add responsive classes to body for CSS targeting
    document.body.classList.add("responsive-layout")
    
    // Set up viewport meta tag if not present
    if (!document.querySelector('meta[name="viewport"]')) {
      const viewport = document.createElement('meta')
      viewport.name = 'viewport'
      viewport.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no'
      document.head.appendChild(viewport)
    }
  }
  
  setupTouchGestures() {
    let startX, startY, startTime
    
    this.element.addEventListener('touchstart', (e) => {
      startX = e.touches[0].clientX
      startY = e.touches[0].clientY
      startTime = Date.now()
    }, { passive: true })
    
    this.element.addEventListener('touchend', (e) => {
      if (!startX || !startY) return
      
      const endX = e.changedTouches[0].clientX
      const endY = e.changedTouches[0].clientY
      const endTime = Date.now()
      
      const deltaX = endX - startX
      const deltaY = endY - startY
      const deltaTime = endTime - startTime
      
      // Detect swipe gestures (fast, significant movement)
      if (deltaTime < 300 && Math.abs(deltaX) > 50) {
        if (deltaX > 0) {
          this.handleSwipeRight()
        } else {
          this.handleSwipeLeft()
        }
      }
      
      // Reset
      startX = startY = null
    }, { passive: true })
  }
  
  setupKeyboardShortcuts() {
    document.addEventListener('keydown', (e) => {
      // Only handle shortcuts when not in input fields
      if (e.target.matches('input, textarea, [contenteditable]')) return
      
      // Escape key closes modals and dropdowns
      if (e.key === 'Escape') {
        this.closeAllModals()
        this.closeAllDropdowns()
      }
      
      // Ctrl/Cmd + K for quick search
      if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
        e.preventDefault()
        this.focusSearch()
      }
      
      // Arrow keys for navigation
      if (e.key === 'ArrowLeft' && e.altKey) {
        this.navigateLeft()
      } else if (e.key === 'ArrowRight' && e.altKey) {
        this.navigateRight()
      }
    })
  }
  
  handleResize() {
    const width = window.innerWidth
    const height = window.innerHeight
    
    // Update CSS custom properties for responsive design
    document.documentElement.style.setProperty('--viewport-width', `${width}px`)
    document.documentElement.style.setProperty('--viewport-height', `${height}px`)
    
    // Handle mobile/desktop layout changes
    if (width < 768) {
      document.body.classList.add('mobile-layout')
      document.body.classList.remove('desktop-layout')
      this.optimizeForMobile()
    } else {
      document.body.classList.add('desktop-layout')
      document.body.classList.remove('mobile-layout')
      this.optimizeForDesktop()
    }
    
    // Handle very small screens
    if (width < 480) {
      document.body.classList.add('small-mobile')
    } else {
      document.body.classList.remove('small-mobile')
    }
  }
  
  handleScroll() {
    const scrollY = window.scrollY
    
    // Add scroll-based classes for styling
    if (scrollY > 10) {
      document.body.classList.add('scrolled')
    } else {
      document.body.classList.remove('scrolled')
    }
    
    // Hide/show mobile navigation on scroll
    if (this.lastScrollY && Math.abs(scrollY - this.lastScrollY) > 5) {
      if (scrollY > this.lastScrollY && scrollY > 100) {
        document.body.classList.add('scroll-down')
        document.body.classList.remove('scroll-up')
      } else {
        document.body.classList.add('scroll-up')
        document.body.classList.remove('scroll-down')
      }
    }
    
    this.lastScrollY = scrollY
  }
  
  optimizeForMobile() {
    // Close sidebar by default on mobile
    if (this.hasSidebarTarget) {
      this.sidebarTarget.classList.add('hidden')
    }
    
    // Adjust modal sizes for mobile
    this.modalTargets.forEach(modal => {
      modal.classList.add('mobile-optimized')
    })
    
    // Enable touch-friendly interactions
    this.element.classList.add('touch-optimized')
  }
  
  optimizeForDesktop() {
    // Show sidebar on desktop
    if (this.hasSidebarTarget) {
      this.sidebarTarget.classList.remove('hidden')
    }
    
    // Remove mobile optimizations
    this.modalTargets.forEach(modal => {
      modal.classList.remove('mobile-optimized')
    })
    
    this.element.classList.remove('touch-optimized')
  }
  
  // Gesture handlers
  handleSwipeRight() {
    // Open sidebar on swipe right (mobile)
    if (window.innerWidth < 768 && this.hasSidebarTarget) {
      this.toggleSidebar()
    }
  }
  
  handleSwipeLeft() {
    // Close sidebar on swipe left (mobile)
    if (window.innerWidth < 768 && this.hasSidebarTarget) {
      this.sidebarTarget.classList.add('hidden')
    }
  }
  
  // Action methods
  toggleSidebar() {
    if (this.hasSidebarTarget) {
      this.sidebarTarget.classList.toggle('hidden')
    }
  }
  
  closeAllModals() {
    this.modalTargets.forEach(modal => {
      modal.classList.add('hidden')
    })
    
    // Also close any modals that use different hiding mechanisms
    document.querySelectorAll('[id*="modal"]').forEach(modal => {
      modal.classList.add('hidden')
    })
  }
  
  closeAllDropdowns() {
    this.dropdownTargets.forEach(dropdown => {
      dropdown.classList.add('hidden')
    })
    
    // Close any open dropdowns
    document.querySelectorAll('.dropdown-open').forEach(dropdown => {
      dropdown.classList.remove('dropdown-open')
    })
  }
  
  focusSearch() {
    const searchInput = document.querySelector('input[type="search"], input[placeholder*="search" i]')
    if (searchInput) {
      searchInput.focus()
      searchInput.select()
    }
  }
  
  navigateLeft() {
    // Navigate to previous board/section
    const prevButton = document.querySelector('[data-action*="prev"], .nav-prev')
    if (prevButton) {
      prevButton.click()
    }
  }
  
  navigateRight() {
    // Navigate to next board/section  
    const nextButton = document.querySelector('[data-action*="next"], .nav-next')
    if (nextButton) {
      nextButton.click()
    }
  }
  
  // Utility methods
  isMobile() {
    return window.innerWidth < 768
  }
  
  isTouch() {
    return 'ontouchstart' in window || navigator.maxTouchPoints > 0
  }
  
  // Add smooth scrolling to elements
  smoothScrollTo(element) {
    if (element) {
      element.scrollIntoView({ 
        behavior: 'smooth', 
        block: 'center',
        inline: 'nearest'
      })
    }
  }
  
  // Add haptic feedback on supported devices
  hapticFeedback(type = 'light') {
    if (navigator.vibrate) {
      const patterns = {
        light: [10],
        medium: [20],
        heavy: [30],
        success: [10, 50, 10],
        error: [50, 50, 50]
      }
      navigator.vibrate(patterns[type] || patterns.light)
    }
  }
}
