import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  remove(event) {
    const image = event.currentTarget.closest("[data-image-row]")
    image.remove()
  }
}