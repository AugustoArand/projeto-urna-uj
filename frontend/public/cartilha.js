// Cartilha da página inicial: botão de impressão e revelação dos cartões ao rolar.
(function () {
  "use strict";

  var botao = document.getElementById("cartilha-imprimir");
  if (botao && typeof window.print === "function") {
    botao.hidden = false;
    botao.addEventListener("click", function () { window.print(); });
  }

  var reduzido = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var itens = document.querySelectorAll(".cartilha-revelar");
  if (reduzido || !("IntersectionObserver" in window) || !itens.length) return;

  document.documentElement.classList.add("js-revelar");
  var observador = new IntersectionObserver(function (entradas) {
    entradas.forEach(function (entrada) {
      if (!entrada.isIntersecting) return;
      entrada.target.classList.add("visivel");
      observador.unobserve(entrada.target);
    });
  }, { threshold: 0.15 });

  Array.prototype.forEach.call(itens, function (item, i) {
    item.style.transitionDelay = (i % 3) * 80 + "ms";
    observador.observe(item);
  });

  // Antes de imprimir, mostra tudo de uma vez.
  window.addEventListener("beforeprint", function () {
    Array.prototype.forEach.call(itens, function (item) { item.classList.add("visivel"); });
  });
})();
