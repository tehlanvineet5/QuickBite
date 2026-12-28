import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "container"]

  add() {
    const index = Date.now().toString()

    const content = this.templateTarget.innerHTML.replaceAll(
      "NEW_RECORD", index
    )

    this.containerTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(event) {
    const row = event.target.closest("[data-recipe-row]")

    if (row.dataset.persisted === "true") {
      row.querySelector("[data-destroy-field]").value = "1"

      row.querySelectorAll("input:not([type='hidden']), select").forEach((field) => {
        field.disabled = true
      })

      row.hidden = true
    } else {
      row.remove()
    }
  }
}