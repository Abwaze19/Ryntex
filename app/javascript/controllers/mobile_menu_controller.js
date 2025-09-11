import { Controller } from "@hotwired/stimulus"

// Enhanced mobile menu with smooth animations
export default class extends Controller {
  static targets = ["menu"]

  connect() {
    // Close menu when clicking outside
    this.closeOnOutsideClick = this.closeOnOutsideClick.bind(this)
  }

  toggle() {
    const isHidden = this.menuTarget.classList.contains("hidden")
    
    if (isHidden) {
      this.open()
    } else {
      this.close()
    }
  }

  open() {
    // Remove hidden class and add smooth entrance animation
    this.menuTarget.classList.remove("hidden")
    this.menuTarget.classList.add("opacity-0", "scale-95")
    
    // Trigger animation on next frame
    requestAnimationFrame(() => {
      this.menuTarget.classList.remove("opacity-0", "scale-95")
      this.menuTarget.classList.add("opacity-100", "scale-100")
    })
    
    // Add outside click listener
    setTimeout(() => {
      document.addEventListener("click", this.closeOnOutsideClick)
    }, 100)
  }

  close() {
    // Add exit animation
    this.menuTarget.classList.remove("opacity-100", "scale-100")
    this.menuTarget.classList.add("opacity-0", "scale-95")
    
    // Hide after animation completes
    setTimeout(() => {
      this.menuTarget.classList.add("hidden")
    }, 200)
    
    // Remove outside click listener
    document.removeEventListener("click", this.closeOnOutsideClick)
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.close()
    }
  }

  disconnect() {
    document.removeEventListener("click", this.closeOnOutsideClick)
  }
}
