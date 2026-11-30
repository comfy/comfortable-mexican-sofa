import { Controller } from "@hotwired/stimulus";

const COOKIE_NAME = "comfy_cms_expanded_page_ids";

export default class extends Controller {
  static targets = ["button", "children"];
  static values = { id: Number };

  toggle(event) {
    event.stopPropagation();

    const isHidden = this.childrenTarget.classList.toggle("hidden");
    this.buttonTarget.setAttribute("aria-expanded", !isHidden);

    var ids = this.#getIdsFromCookie();

    if (isHidden) {
      ids.delete(this.idValue);
    } else {
      ids.add(this.idValue);
    }

    this.#writeIdsToCookie(ids);
  }

  #getIdsFromCookie() {
    const match = document.cookie.match(new RegExp('(^| )' + COOKIE_NAME + '=([^;]+)'));
    if (!match) return new Set();

    const array = JSON.parse(decodeURIComponent(match[2]));
    return new Set(array);
  }

  #writeIdsToCookie(ids) {
    const json = JSON.stringify([...ids]);
    const maxAge = 7 * 86400;
    document.cookie = `${COOKIE_NAME}=${encodeURIComponent(json)}; max-age=${maxAge}; path=/`;
  }
}
