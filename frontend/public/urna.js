// Comportamento da urna: teclado numérico, BRANCO, CORRIGE e CONFIRMA.
(function () {
  "use strict";

  var audio = null;
  function bipe(duracao, frequencia) {
    try {
      audio = audio || new (window.AudioContext || window.webkitAudioContext)();
      var osc = audio.createOscillator();
      var ganho = audio.createGain();
      osc.type = "square";
      osc.frequency.value = frequencia || 1000;
      ganho.gain.value = 0.05;
      osc.connect(ganho);
      ganho.connect(audio.destination);
      osc.start();
      osc.stop(audio.currentTime + (duracao || 0.08));
    } catch (e) { /* sem áudio, segue o jogo */ }
  }

  // Tela "FIM": som característico de voto confirmado.
  if (document.getElementById("visor-fim")) {
    [0, 150, 300, 450, 600].forEach(function (atraso) {
      setTimeout(function () { bipe(0.12, 1200); }, atraso);
    });
    return;
  }

  var urna = document.getElementById("urna");
  if (!urna) return;

  var candidatos = JSON.parse(urna.dataset.candidatos || "[]");
  var digitos = urna.querySelectorAll(".digito");
  var el = function (id) { return document.getElementById(id); };
  var estado = { numero: "", branco: false, enviando: false };

  function candidatoAtual() {
    return candidatos.find(function (c) { return c.numero === estado.numero; });
  }

  function desenhar() {
    var completo = estado.numero.length === digitos.length;
    var candidato = completo ? candidatoAtual() : null;
    var temVoto = completo || estado.branco;

    digitos.forEach(function (d, i) {
      d.textContent = estado.numero[i] || "";
      d.classList.toggle("ativo", !estado.branco && i === estado.numero.length);
    });

    el("visor-numero").hidden = estado.branco;
    el("visor-rotulo").hidden = !temVoto;
    el("visor-instrucoes").hidden = !temVoto;
    el("visor-candidato").hidden = !candidato;
    el("candidato-nome").textContent = candidato ? candidato.nome : "";
    el("candidato-partido").textContent = candidato ? candidato.partido : "";
    el("candidato-vice").textContent = candidato && candidato.vice ? candidato.vice : "—";

    var aviso = el("visor-aviso");
    aviso.className = "visor-aviso";
    if (estado.branco) {
      aviso.textContent = "VOTO EM BRANCO";
      aviso.classList.add("piscando");
    } else if (completo && !candidato) {
      aviso.innerHTML = "NÚMERO ERRADO<br>VOTO NULO";
      aviso.classList.add("piscando");
    } else {
      aviso.textContent = "";
    }
  }

  function digitar(digito) {
    if (estado.branco || estado.numero.length >= digitos.length) return;
    bipe();
    estado.numero += digito;
    desenhar();
  }

  function branco() {
    if (estado.numero.length > 0) return; // como na urna real: só com o visor vazio
    bipe();
    estado.branco = true;
    desenhar();
  }

  function corrige() {
    bipe();
    estado.numero = "";
    estado.branco = false;
    desenhar();
  }

  function confirma() {
    if (estado.enviando) return;
    if (!estado.branco && estado.numero.length < digitos.length) return;
    estado.enviando = true;
    bipe(0.3, 1200);
    el("voto-numero").value = estado.branco ? "" : estado.numero;
    el("voto-branco").value = estado.branco ? "true" : "false";
    urna.classList.add("enviando");
    document.querySelector(".form-voto").submit();
  }

  urna.addEventListener("click", function (evento) {
    var tecla = evento.target.closest("button");
    if (!tecla) return;
    if (tecla.dataset.digito) return digitar(tecla.dataset.digito);
    ({ branco: branco, corrige: corrige, confirma: confirma })[tecla.dataset.acao]();
  });

  document.addEventListener("keydown", function (evento) {
    if (/^\d$/.test(evento.key)) digitar(evento.key);
    else if (evento.key === "Enter") confirma();
    else if (evento.key === "Backspace" || evento.key === "Escape") corrige();
    else if (evento.key.toLowerCase() === "b") branco();
    else return;
    evento.preventDefault();
  });

  desenhar();
})();
