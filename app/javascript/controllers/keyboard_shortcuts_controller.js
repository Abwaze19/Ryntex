import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["help"]

  connect() {
    document.addEventListener("keydown", this.handleKeydown.bind(this))
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown.bind(this))
  }

  handleKeydown(event) {
    // Only trigger if not in an input field
    if (event.target.tagName === "INPUT" || event.target.tagName === "TEXTAREA") {
      return
    }

    // Cmd/Ctrl + K - Quick search/command palette
    if ((event.metaKey || event.ctrlKey) && event.key === "k") {
      event.preventDefault()
      this.showCommandPalette()
    }

    // ? - Show help
    if (event.key === "?") {
      event.preventDefault()
      this.toggleHelp()
    }

    // N - New board
    if (event.key === "n") {
      event.preventDefault()
      window.location.href = "/boards/new"
    }

    // D - Dashboard
    if (event.key === "d") {
      event.preventDefault()
      window.location.href = "/dashboard"
    }
  }

  showCommandPalette() {
    // Simple command palette - could be enhanced later
    const commands = [
      { name: "New Board", key: "n", url: "/boards/new" },
      { name: "Dashboard", key: "d", url: "/dashboard" },
      { name: "Settings", key: "s", url: "/settings" }
    ]
    
    const command = prompt("Quick Commands:\n" + 
      commands.map(c => `${c.key} - ${c.name}`).join("\n") + 
      "\n\nEnter command key:")
    
    const selected = commands.find(c => c.key === command)
    if (selected) {
      window.location.href = selected.url
    }
  }

  toggleHelp() {
    if (this.hasHelpTarget) {
      this.helpTarget.classList.toggle("hidden")
    } else {
      this.showHelpModal()
    }
  }

  showHelpModal() {
    const helpContent = `
      <div class="fixed inset-0 z-50 overflow-y-auto">
        <div class="flex items-center justify-center min-h-screen px-4">
          <div class="fixed inset-0 bg-black opacity-50" onclick="this.parentElement.parentElement.remove()"></div>
          <div class="relative bg-white dark:bg-gray-800 rounded-lg shadow-xl max-w-md w-full p-6">
            <h3 class="text-lg font-semibold mb-4">⌨️ Keyboard Shortcuts</h3>
            <div class="space-y-2 text-sm">
              <div class="flex justify-between">
                <span>New Board</span>
                <kbd class="bg-gray-100 px-2 py-1 rounded">N</kbd>
              </div>
              <div class="flex justify-between">
                <span>Dashboard</span>
                <kbd class="bg-gray-100 px-2 py-1 rounded">D</kbd>
              </div>
              <div class="flex justify-between">
                <span>Command Palette</span>
                <kbd class="bg-gray-100 px-2 py-1 rounded">⌘K</kbd>
              </div>
              <div class="flex justify-between">
                <span>Show Help</span>
                <kbd class="bg-gray-100 px-2 py-1 rounded">?</kbd>
              </div>
            </div>
            <button onclick="this.closest('.fixed').remove()" 
                    class="mt-4 w-full bg-blue-600 text-white py-2 rounded-md hover:bg-blue-700">
              Got it!
            </button>
          </div>
        </div>
      </div>
    `
    document.body.insertAdjacentHTML("beforeend", helpContent)
  }
}
