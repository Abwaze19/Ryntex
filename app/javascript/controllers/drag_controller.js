import { Controller } from "@hotwired/stimulus"

// Enhanced drag-and-drop with mobile support and smooth interactions
export default class extends Controller {
  static targets = ["container"]
  static values = { moveUrl: String, itemSelector: String }

  connect() {
    this.onDragOver = this.onDragOver.bind(this)
    this.onDrop = this.onDrop.bind(this)
    this.onTouchStart = this.onTouchStart.bind(this)
    this.onTouchMove = this.onTouchMove.bind(this)
    this.onTouchEnd = this.onTouchEnd.bind(this)
    
    this.setupDragAndTouch()
    this.element.addEventListener("dragover", this.onDragOver)
    this.element.addEventListener("drop", this.onDrop)
  }
  
  setupDragAndTouch() {
    this.element.querySelectorAll(this.itemSelectorValue).forEach((el) => {
      // Desktop drag support
      el.setAttribute("draggable", true)
      el.addEventListener("dragstart", (e) => this.onDragStart(e))
      el.addEventListener("dragend", (e) => this.onDragEnd(e))
      
      // Mobile touch support
      el.addEventListener("touchstart", this.onTouchStart, { passive: false })
      el.addEventListener("touchmove", this.onTouchMove, { passive: false })
      el.addEventListener("touchend", this.onTouchEnd, { passive: false })
      
      // Add interactive cursor
      el.style.cursor = "grab"
    })
  }

  disconnect() {
    this.element.removeEventListener("dragover", this.onDragOver)
    this.element.removeEventListener("drop", this.onDrop)
  }

  onDragStart(event) {
    event.dataTransfer.effectAllowed = "move"
    const id = event.currentTarget.dataset.id
    const parentId = event.currentTarget.dataset.parentId
    event.dataTransfer.setData("text/plain", JSON.stringify({ id, parentId }))
    
    // Enhanced visual feedback
    event.currentTarget.classList.add("dragging", "opacity-50", "transform", "rotate-2", "scale-105")
    
    // Add drag ghost effect
    const dragImage = event.currentTarget.cloneNode(true)
    dragImage.style.transform = "rotate(5deg)"
    dragImage.style.opacity = "0.8"
    event.dataTransfer.setDragImage(dragImage, 0, 0)
  }

  onDragEnd(event) {
    event.currentTarget.classList.remove("dragging", "opacity-50", "transform", "rotate-2", "scale-105")
  }

  onDragOver(event) {
    event.preventDefault()
    const target = event.target.closest(this.itemSelectorValue)
    if (!target || !this.element.contains(target)) return
    const dragging = this.element.querySelector(`${this.itemSelectorValue}.dragging`)
    if (!dragging || dragging === target) return
    
    // Add visual feedback for drop zones
    target.classList.add('drag-over')
    
    const rect = target.getBoundingClientRect()
    const halfway = rect.top + rect.height / 2
    if (event.clientY < halfway) {
      target.parentNode.insertBefore(dragging, target)
    } else {
      target.parentNode.insertBefore(dragging, target.nextSibling)
    }
  }

  onDrop(event) {
    event.preventDefault()
    this.clearDropZones()
    
    const payload = JSON.parse(event.dataTransfer.getData("text/plain"))
    const items = Array.from(this.element.querySelectorAll(this.itemSelectorValue))
    const position = items.findIndex((el) => el.classList.contains("opacity-50")) + 1
    const targetParent = this.element.dataset.parentId

    const body = new URLSearchParams()
    body.append("position", position)
    if (targetParent && payload.parentId && targetParent !== payload.parentId) {
      body.append("list_id_target", targetParent)
    }

    // Show loading state
    this.showLoadingState(payload.id)

    fetch(this.moveUrlValue.replace(":id", payload.id), {
      method: "POST",
      headers: { "Accept": "text/vnd.turbo-stream.html", "X-CSRF-Token": this.getCsrfToken(), "Content-Type": "application/x-www-form-urlencoded" },
      body: body.toString()
    }).then(() => {
      this.hideLoadingState(payload.id)
    }).catch(() => {
      this.hideLoadingState(payload.id)
      this.showErrorState()
    })
  }
  
  // Touch event handlers for mobile support
  onTouchStart(event) {
    this.touchStartY = event.touches[0].clientY
    this.touchStartX = event.touches[0].clientX
    this.touchItem = event.currentTarget
    this.touchItem.style.cursor = "grabbing"
    
    // Add visual feedback
    this.touchItem.classList.add("scale-105", "shadow-lg", "z-50")
  }
  
  onTouchMove(event) {
    if (!this.touchItem) return
    
    event.preventDefault()
    const touch = event.touches[0]
    const deltaY = touch.clientY - this.touchStartY
    const deltaX = touch.clientX - this.touchStartX
    
    // Only start dragging if moved significantly
    if (Math.abs(deltaY) > 10 || Math.abs(deltaX) > 10) {
      this.touchItem.style.transform = `translate(${deltaX}px, ${deltaY}px)`
      this.touchItem.classList.add("opacity-75")
      
      // Find drop target
      const elementBelow = document.elementFromPoint(touch.clientX, touch.clientY)
      this.highlightDropZone(elementBelow)
    }
  }
  
  onTouchEnd(event) {
    if (!this.touchItem) return
    
    const touch = event.changedTouches[0]
    const elementBelow = document.elementFromPoint(touch.clientX, touch.clientY)
    const dropTarget = elementBelow?.closest(this.itemSelectorValue) || elementBelow?.closest('[data-parent-id]')
    
    // Reset visual state
    this.touchItem.style.transform = ""
    this.touchItem.style.cursor = "grab"
    this.touchItem.classList.remove("scale-105", "shadow-lg", "z-50", "opacity-75")
    this.clearDropZones()
    
    // Handle drop if valid target
    if (dropTarget && dropTarget !== this.touchItem) {
      this.handleTouchDrop(this.touchItem, dropTarget)
    }
    
    this.touchItem = null
  }
  
  handleTouchDrop(draggedItem, dropTarget) {
    const id = draggedItem.dataset.id
    const parentId = draggedItem.dataset.parentId
    const targetParentId = dropTarget.dataset.parentId || dropTarget.closest('[data-parent-id]')?.dataset.parentId
    
    if (!id || !this.moveUrlValue) return
    
    const body = new URLSearchParams()
    const items = Array.from(this.element.querySelectorAll(this.itemSelectorValue))
    const position = items.indexOf(dropTarget) + 1
    
    body.append("position", position)
    if (targetParentId && parentId && targetParentId !== parentId) {
      body.append("list_id_target", targetParentId)
    }
    
    this.showLoadingState(id)
    
    fetch(this.moveUrlValue.replace(":id", id), {
      method: "POST",
      headers: { "Accept": "text/vnd.turbo-stream.html", "X-CSRF-Token": this.getCsrfToken(), "Content-Type": "application/x-www-form-urlencoded" },
      body: body.toString()
    }).then(() => {
      this.hideLoadingState(id)
    }).catch(() => {
      this.hideLoadingState(id)
      this.showErrorState()
    })
  }
  
  // Helper methods for better UX
  highlightDropZone(element) {
    this.clearDropZones()
    const dropZone = element?.closest(this.itemSelectorValue) || element?.closest('[data-parent-id]')
    if (dropZone) {
      dropZone.classList.add('bg-blue-50', 'dark:bg-blue-900/20', 'border-blue-300', 'dark:border-blue-600')
    }
  }
  
  clearDropZones() {
    this.element.querySelectorAll('.bg-blue-50, .dark\\:bg-blue-900\\/20').forEach(el => {
      el.classList.remove('bg-blue-50', 'dark:bg-blue-900/20', 'border-blue-300', 'dark:border-blue-600')
    })
  }
  
  showLoadingState(id) {
    const element = this.element.querySelector(`[data-id="${id}"]`)
    if (element) {
      element.classList.add('opacity-50', 'pointer-events-none')
      element.style.cursor = 'wait'
    }
  }
  
  hideLoadingState(id) {
    const element = this.element.querySelector(`[data-id="${id}"]`)
    if (element) {
      element.classList.remove('opacity-50', 'pointer-events-none')
      element.style.cursor = 'grab'
    }
  }
  
  showErrorState() {
    // Create a simple toast notification
    const toast = document.createElement('div')
    toast.className = 'fixed top-4 right-4 bg-red-500 text-white px-4 py-2 rounded-lg shadow-lg z-50'
    toast.textContent = 'Failed to move item. Please try again.'
    document.body.appendChild(toast)
    
    setTimeout(() => {
      toast.remove()
    }, 3000)
  }

  getCsrfToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta && meta.getAttribute('content')
  }
}


