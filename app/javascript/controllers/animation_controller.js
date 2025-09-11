import { Controller } from "@hotwired/stimulus"

// Simple animation controller for smooth interactions
export default class extends Controller {
  static targets = ["item"]
  static classes = ["enter", "leave"]
  static values = { 
    duration: { type: Number, default: 300 },
    delay: { type: Number, default: 0 },
    stagger: { type: Number, default: 50 }
  }
  
  connect() {
    this.setupAnimations()
  }
  
  setupAnimations() {
    // Add entrance animations to items
    this.itemTargets.forEach((item, index) => {
      this.animateIn(item, index * this.staggerValue)
    })
  }
  
  animateIn(element, delay = 0) {
    // Set initial state
    element.style.opacity = '0'
    element.style.transform = 'translateY(20px)'
    element.style.transition = `opacity ${this.durationValue}ms ease-out, transform ${this.durationValue}ms ease-out`
    
    // Animate in after delay
    setTimeout(() => {
      element.style.opacity = '1'
      element.style.transform = 'translateY(0)'
    }, delay)
  }
  
  animateOut(element, callback) {
    element.style.transition = `opacity ${this.durationValue}ms ease-in, transform ${this.durationValue}ms ease-in`
    element.style.opacity = '0'
    element.style.transform = 'translateY(-20px)'
    
    setTimeout(() => {
      if (callback) callback()
    }, this.durationValue)
  }
  
  // Action methods
  fadeIn() {
    this.element.style.opacity = '0'
    this.element.style.transition = `opacity ${this.durationValue}ms ease-out`
    
    requestAnimationFrame(() => {
      this.element.style.opacity = '1'
    })
  }
  
  fadeOut() {
    this.element.style.transition = `opacity ${this.durationValue}ms ease-in`
    this.element.style.opacity = '0'
  }
  
  slideIn() {
    this.element.style.transform = 'translateX(-100%)'
    this.element.style.transition = `transform ${this.durationValue}ms ease-out`
    
    requestAnimationFrame(() => {
      this.element.style.transform = 'translateX(0)'
    })
  }
  
  slideOut() {
    this.element.style.transition = `transform ${this.durationValue}ms ease-in`
    this.element.style.transform = 'translateX(-100%)'
  }
  
  bounce() {
    this.element.style.animation = `bounce ${this.durationValue}ms ease-in-out`
    
    setTimeout(() => {
      this.element.style.animation = ''
    }, this.durationValue)
  }
  
  pulse() {
    this.element.classList.add('pulse-subtle')
    
    setTimeout(() => {
      this.element.classList.remove('pulse-subtle')
    }, 2000)
  }
  
  // Utility methods
  addEnterAnimation(element) {
    if (this.hasEnterClass) {
      element.classList.add(...this.enterClasses)
    } else {
      this.animateIn(element)
    }
  }
  
  addLeaveAnimation(element, callback) {
    if (this.hasLeaveClass) {
      element.classList.add(...this.leaveClasses)
      setTimeout(callback, this.durationValue)
    } else {
      this.animateOut(element, callback)
    }
  }
  
  // Intersection Observer for scroll-triggered animations
  observeScrollAnimations() {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          this.addEnterAnimation(entry.target)
          observer.unobserve(entry.target)
        }
      })
    }, {
      threshold: 0.1,
      rootMargin: '0px 0px -50px 0px'
    })
    
    this.itemTargets.forEach(item => {
      observer.observe(item)
    })
  }
}
