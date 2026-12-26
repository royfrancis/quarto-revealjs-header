// quarto revealjs-header extension

(function revealjsHeaderExtension() {
  "use strict";

  /**
   * Place the generated header in the reveal container once.
   * @returns {HTMLElement|null} The mounted header.
   */
  function mountHeader() {
    const header = document.querySelector("div.reveal-header");
    const revealRoot = document.querySelector(".reveal");

    if (!header || !revealRoot) {
      return null;
    }

    if (header.dataset.qrhMounted === "true") {
      return header;
    }

    revealRoot.insertBefore(header, revealRoot.firstChild);
    header.dataset.qrhMounted = "true";
    return header;
  }

  /**
   * Publish reveal's current zoom factor as a CSS custom property so the
   * logo CSS can size itself in lockstep with the (transform-scaled)
   * slide content instead of staying pinned to a constant real-world size.
   * @param {Reveal} reveal
   */
  function publishScale(reveal) {
    const scale = typeof reveal.getScale === "function" ? reveal.getScale() : 1;
    document.documentElement.style.setProperty(
      "--qrh-scale",
      String(scale || 1)
    );
  }

  /**
   * Check if the presentation is opened for PDF export.
   * @param {Reveal} reveal
   * @returns {boolean}
   */
  function isPrintView(reveal) {
    const check = reveal.isPrintView || reveal.isPrintingPDF;
    return typeof check === "function" && check();
  }

  /**
   * Publish the width of the right logo as a CSS custom property, so that the
   * slide number can be placed next to it.
   * @param {HTMLElement} header
   * @param {HTMLElement} target Element that contains the slide number.
   */
  function publishLogoWidth(header, target) {
    const logo = header.querySelector(".header-logo-right");
    target.style.setProperty("--qrh-logo-right-width", `${logo.offsetWidth}px`);
  }

  /**
   * Get the slide that the header is matched to. The overview shows all slides
   * on the background of the presentation, so no slide applies there.
   * @param {Reveal} reveal
   * @returns {HTMLElement|null|undefined}
   */
  function getHeaderSlide(reveal) {
    return reveal.isOverview() ? null : reveal.getCurrentSlide();
  }

  /**
   * Match a header to the slide it is shown on. Without a slide, the logos are
   * shown with their default image.
   * @param {HTMLElement} header
   * @param {HTMLElement|null|undefined} slide
   */
  function applySlideState(header, slide) {
    header.classList.toggle(
      "qrh-on-dark",
      Boolean(slide && slide.classList.contains("has-dark-background"))
    );
    header.classList.toggle(
      "qrh-hidden",
      Boolean(slide && slide.getAttribute("data-header-logos") === "false")
    );
  }

  /**
   * Give each PDF page its own header, since pages differ in background and
   * can hide the logos.
   * @param {HTMLElement} header
   */
  function addHeaderToPages(header) {
    const pages = document.querySelectorAll(".reveal .pdf-page");
    if (pages.length === 0 || !header.isConnected) {
      return;
    }

    pages.forEach((page) => {
      const pageHeader = header.cloneNode(true);
      applySlideState(pageHeader, page.querySelector("section"));
      page.appendChild(pageHeader);
      publishLogoWidth(pageHeader, page);
    });

    header.remove();
  }

  /**
   * Initialize extension behavior after reveal and DOM are ready.
   */
  function initialize() {
    const reveal = window.Reveal;

    if (!reveal || typeof reveal.isReady !== "function") {
      return;
    }

    const onReady = () => {
      const header = mountHeader();
      publishScale(reveal);

      if (!header) {
        return;
      }

      const update = () => {
        publishScale(reveal);
        applySlideState(header, getHeaderSlide(reveal));
        publishLogoWidth(header, document.documentElement);
      };

      update();

      if (isPrintView(reveal)) {
        reveal.on("pdf-ready", () => addHeaderToPages(header));
        addHeaderToPages(header);
        return;
      }

      reveal.on("slidechanged", update);
      reveal.on("resize", update);
      reveal.on("overviewshown", update);
      reveal.on("overviewhidden", update);
    };

    if (reveal.isReady()) {
      onReady();
      return;
    }

    if (typeof reveal.on === "function") {
      reveal.on("ready", onReady);
    }
  }

  window.addEventListener("load", initialize, { once: true });
})();
