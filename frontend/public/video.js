// Página "Vídeo Apresentação": botão grande de play sobre a capa.
// Sem JavaScript, os controles nativos do <video> continuam funcionando.
(function () {
  "use strict";

  var video = document.getElementById("video-apresentacao");
  var botao = document.getElementById("video-play");
  var moldura = document.getElementById("video-moldura");
  if (!video || !botao || !moldura) return;

  function atualizar() {
    var parado = video.paused || video.ended;
    botao.hidden = !parado;
    moldura.classList.toggle("tocando", !parado);
  }

  botao.addEventListener("click", function () {
    var promessa = video.play();
    if (promessa && promessa.catch) promessa.catch(function () { /* autoplay bloqueado */ });
  });

  ["play", "pause", "ended"].forEach(function (evento) {
    video.addEventListener(evento, atualizar);
  });

  atualizar();
})();
