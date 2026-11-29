import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button", "children"]

  connect() {
    console.log('toggler')
  }

  toggle(event) {
    event.stopPropagation();

    console.log("toggling")

    const isHidden = this.childrenTarget.classList.toggle("hidden");
    this.buttonTarget.setAttribute("aria-expanded", !isHidden);
  }
}
