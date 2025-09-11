import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]
  static values = { boardId: String }

  toggle() {
    if (this.hasMenuTarget) {
      this.menuTarget.classList.toggle("hidden")
    } else {
      // Create menu if it doesn't exist
      this.createMenu()
    }
  }

  createMenu() {
    const menu = document.createElement("div")
    menu.className = "fixed inset-0 z-50 bg-black/50"
    menu.innerHTML = `
      <div class="fixed bottom-0 left-0 right-0 bg-white dark:bg-gray-800 rounded-t-xl shadow-xl p-4">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900 dark:text-white">Board Options</h3>
          <button class="text-gray-500 dark:text-gray-400" data-action="click->board-menu#close">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        <div class="space-y-2">
          <a href="/boards/${this.boardIdValue}/edit" class="block w-full px-4 py-3 bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-lg text-left">Edit Board</a>
          <button class="block w-full px-4 py-3 bg-red-500 text-white rounded-lg text-left" data-action="click->board-menu#deleteBoard">Delete Board</button>
        </div>
      </div>
    `
    
    menu.addEventListener("click", (e) => {
      if (e.target === menu) {
        this.close()
      }
    })
    
    document.body.appendChild(menu)
    this.menuTarget = menu
  }

  close() {
    if (this.hasMenuTarget) {
      this.menuTarget.remove()
    }
  }

  deleteBoard() {
    if (confirm("Are you sure you want to delete this board?")) {
      const form = document.createElement("form")
      form.method = "POST"
      form.action = `/boards/${this.boardIdValue}`
      
      const methodInput = document.createElement("input")
      methodInput.type = "hidden"
      methodInput.name = "_method"
      methodInput.value = "DELETE"
      
      const tokenInput = document.createElement("input")
      tokenInput.type = "hidden"
      tokenInput.name = "authenticity_token"
      tokenInput.value = document.querySelector('meta[name="csrf-token"]').content
      
      form.appendChild(methodInput)
      form.appendChild(tokenInput)
      document.body.appendChild(form)
      form.submit()
    }
  }
}
