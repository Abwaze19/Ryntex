import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, field: String }

  connect() {
    // no-op
  }

  submitPrevent(event) {
    if (event.key === 'Enter') {
      event.preventDefault()
      this.save()
    }
  }

  async save() {
    const payload = {}
    payload[this.fieldValue] = this.element.textContent.trim()
    const body = new URLSearchParams()
    body.append(`${this.modelName()}[${this.fieldValue}]`, payload[this.fieldValue])
    await fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'X-CSRF-Token': this.csrf(),
        'Accept': 'text/vnd.turbo-stream.html, text/html, application/xhtml+xml',
        'Content-Type': 'application/x-www-form-urlencoded'
      },
      body: body.toString()
    })
  }

  modelName() {
    // infer from URL like /boards/:board_id/lists/:id
    if (this.urlValue.includes('/lists/')) return 'list'
    return 'record'
  }

  csrf() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta && meta.getAttribute('content')
  }
}


