import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["extraAllowed", "extraQuantity", "extraSection"]

  connect() {
    this.toggleExtra()
  }

  toggleExtra() {
    if (this.extraAllowedTarget.checked) {
      this.extraSectionTarget.hidden = false
    } else {
      this.extraSectionTarget.hidden = true
      this.extraQuantityTarget.value = ""
    }
  }
}