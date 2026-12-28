import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slide", "dot", "counter"]

  connect() {
    this.index = 0
    this.showSlide()
  }

  next() {
    this.index = (this.index + 1) % this.slideTargets.length
    this.showSlide()
  }

  previous() {
    this.index = (
      this.index - 1 + this.slideTargets.length
    ) % this.slideTargets.length

    this.showSlide()
  }

  select(event) {
    this.index = Number(event.currentTarget.dataset.index)
    this.showSlide()
  }

  showSlide() {
    this.updateSlides()
    this.updateDots()
    this.updateCounter()
  }

  updateSlides() {
    this.slideTargets.forEach((slide, index) => {
      slide.hidden = index !== this.index
    })
  }

  updateDots() {
    this.dotTargets.forEach((dot, index) => {
      dot.classList.toggle("bg-white", index === this.index)
      dot.classList.toggle("bg-white/50", index !== this.index)
    })
  }

  updateCounter() {
    if (this.hasCounterTarget) {
      this.counterTarget.textContent =
        `${this.index + 1} / ${this.slideTargets.length}`
    }
  }
}