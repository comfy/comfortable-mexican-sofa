import { Controller } from "@hotwired/stimulus";
import Sortable from "sortablejs"
import { patch } from "@rails/request.js"

export default class extends Controller {
  connect() {
    // issue with double-connecting fix
    if (Sortable.get(this.element)) return

    this.sortable = Sortable.create(this.element, {
      handle:    ".sortable-handle",
      animation: 150,
      onEnd:     this.finishDragging.bind(this)
    })
  }

  async finishDragging(event) {
    await patch(event.item.dataset.movePath, {
      body: JSON.stringify({ position: event.newIndex })
    })
  }
}
