// Cartilha da página inicial: botão para imprimir (ou salvar em PDF).
(function () {
  "use strict";
  var botao = document.getElementById("cartilha-imprimir");
  if (!botao || typeof window.print !== "function") return;
  botao.hidden = false;
  botao.addEventListener("click", function () { window.print(); });
})();
