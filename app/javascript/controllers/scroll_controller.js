import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    window.scrollTo(0, document.documentElement.scrollHeight)
    setTimeout(() => window.scrollTo(0, document.documentElement.scrollHeight), 300)
  }
}
