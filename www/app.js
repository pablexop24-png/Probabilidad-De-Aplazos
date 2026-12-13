/* =====================================================================
   app.js — Interacción fluida de una sola hoja:
     - Scroll suave desde barra superior, puntos laterales y botones
     - Scroll-spy (marca el apartado activo al deslizar con el cursor)
     - Barra de progreso de lectura
     - Botón flotante dinámico "Siguiente apartado ↓" / "Volver arriba ↑"
     - Efecto de luz ámbar sutil al pasar el cursor sobre tarjetas
     - Animación sutil al entrar cada sección en pantalla
   ===================================================================== */

(function () {
  function initUI() {
    var nav = document.getElementById("topNav");
    var progressBar = document.getElementById("scrollProgress");
    var navLinksWrap = document.getElementById("navLinks");
    var navToggle = document.getElementById("navToggle");
    var floatBtn = document.getElementById("floatNextBtn");
    var floatLabel = document.getElementById("floatNextLabel");
    var floatIcon = document.getElementById("floatNextIcon");

    var sections = Array.prototype.slice.call(document.querySelectorAll("section.page-section[id]"));
    var navAnchors = Array.prototype.slice.call(document.querySelectorAll(".nav-links a, .nav-cta"));
    var dotAnchors = Array.prototype.slice.call(document.querySelectorAll(".sec-dot"));

    // --- Smooth scroll helper ---
    function scrollToSection(id) {
      var target = document.querySelector(id);
      if (!target) return;
      var offset = id === "#sec-inicio" ? 0 : 66;
      var top = target.getBoundingClientRect().top + window.pageYOffset - offset;
      window.scrollTo({ top: Math.max(0, top), behavior: "smooth" });
    }

    document.addEventListener("click", function (e) {
      var link = e.target.closest('a[href^="#sec-"]');
      if (!link) return;
      e.preventDefault();
      var href = link.getAttribute("href");
      scrollToSection(href);
      if (navLinksWrap) navLinksWrap.classList.remove("open");
      if (nav) nav.classList.remove("menu-open");
    });

    // --- Mobile menu toggle ---
    if (navToggle && navLinksWrap) {
      navToggle.addEventListener("click", function () {
        var open = navLinksWrap.classList.toggle("open");
        if (nav) nav.classList.toggle("menu-open", open);
      });
      document.addEventListener("click", function (e) {
        if (!navLinksWrap.classList.contains("open")) return;
        if (nav && nav.contains(e.target)) return;
        navLinksWrap.classList.remove("open");
        if (nav) nav.classList.remove("menu-open");
      });
    }

    // --- Scroll-spy + Navbar glass + Progress + Next-section button ---
    var ticking = false;
    var nextTargetId = "#sec-estadisticas";

    function updateOnScroll() {
      var scrollY = window.pageYOffset || document.documentElement.scrollTop;
      var docH = document.documentElement.scrollHeight - window.innerHeight;

      if (nav) {
        if (scrollY > 36) nav.classList.add("scrolled");
        else nav.classList.remove("scrolled");
      }

      if (progressBar && docH > 0) {
        var pct = Math.min(100, Math.max(0, (scrollY / docH) * 100));
        progressBar.style.width = pct.toFixed(2) + "%";
      }

      // Active section detection
      var activeIdx = 0;
      var trigger = window.innerHeight * 0.34;
      for (var i = 0; i < sections.length; i++) {
        var rect = sections[i].getBoundingClientRect();
        if (rect.top <= trigger) activeIdx = i;
      }
      // At very bottom, highlight last section
      if (docH > 0 && scrollY >= docH - 60) {
        activeIdx = sections.length - 1;
      }

      var activeId = "#" + sections[activeIdx].id;

      navAnchors.forEach(function (a) {
        a.classList.toggle("active", a.getAttribute("href") === activeId);
      });
      dotAnchors.forEach(function (d) {
        d.classList.toggle("active", d.getAttribute("href") === activeId);
      });

      // Dynamic floating next-section cue
      if (floatBtn && floatLabel && floatIcon) {
        if (activeIdx < sections.length - 1) {
          var nextSec = sections[activeIdx + 1];
          nextTargetId = "#" + nextSec.id;
          floatLabel.textContent = "Siguiente · " + (nextSec.getAttribute("data-title") || "");
          floatIcon.className = "fa fa-arrow-down";
        } else {
          nextTargetId = "#sec-inicio";
          floatLabel.textContent = "Volver al inicio";
          floatIcon.className = "fa fa-arrow-up";
        }
        floatBtn.setAttribute("href", nextTargetId);
      }

      ticking = false;
    }

    window.addEventListener("scroll", function () {
      if (!ticking) {
        window.requestAnimationFrame(updateOnScroll);
        ticking = true;
      }
    }, { passive: true });
    updateOnScroll();

    // --- Subtle scroll reveal ---
    var reveals = Array.prototype.slice.call(document.querySelectorAll(".reveal"));
    if ("IntersectionObserver" in window) {
      var io = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            io.unobserve(entry.target);
          }
        });
      }, { threshold: 0.08, rootMargin: "0px 0px -30px 0px" });

      reveals.forEach(function (el) { io.observe(el); });
    } else {
      reveals.forEach(function (el) { el.classList.add("is-visible"); });
    }

    // Safety net: ensure elements above or inside viewport reveal immediately
    setTimeout(function () {
      reveals.forEach(function (el) {
        if (el.getBoundingClientRect().top < window.innerHeight * 1.1) {
          el.classList.add("is-visible");
        }
      });
    }, 150);

    // --- Subtle amber cursor glow on dark cards ---
    document.addEventListener("mousemove", function (e) {
      var card = e.target.closest(".ember-card");
      if (!card) return;
      var rect = card.getBoundingClientRect();
      card.style.setProperty("--mx", (e.clientX - rect.left) + "px");
      card.style.setProperty("--my", (e.clientY - rect.top) + "px");
    }, { passive: true });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initUI);
  } else {
    initUI();
  }
})();
