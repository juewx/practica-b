(() => {
  if (location.pathname.replace(/\/$/, '') !== '/examen-teorico/clase-B/test-online') return;
  const test = document.querySelector('#content-test');
  if (!test || document.getElementById('practica-estado')) return;

  const panel = document.createElement('div');
  panel.id = 'practica-estado';
  panel.style.cssText = 'position:fixed;bottom:15px;left:50%;transform:translateX(-50%);background:#16394a;color:white;padding:10px 16px;border-radius:12px;z-index:1030;font:15px system-ui;display:flex;align-items:center;gap:8px;flex-wrap:wrap';

  const estado = document.createElement('span');
  estado.setAttribute('role', 'status');
  estado.textContent = 'Siguiente pregunta';
  const espera = document.createElement('select');
  espera.setAttribute('aria-label', 'Tiempo antes de responder');
  for (const [valor, texto] of ['Ahora', '1 minuto', '2 minutos'].entries()) {
    espera.add(new Option(texto, valor));
  }
  const boton = document.createElement('button');
  boton.type = 'button';
  boton.textContent = 'Marcar una';
  panel.append(estado, espera, boton);
  document.body.append(panel);

  function alternativa(pregunta) {
    const lista = pregunta.querySelector('ul.test_simple');
    if (!lista || lista.classList.contains('read_only') || lista.querySelector('li.active')) return;
    const opciones = lista.querySelectorAll(':scope > li');
    const clave = pregunta.querySelector('.option_correct')?.textContent.trim();
    const orden = pregunta.querySelector('.order_answer')?.textContent.trim();
    if (!clave || !orden || orden.length !== opciones.length ||
        new Set(orden).size !== opciones.length || !/^[1-9]$/.test(clave)) return;
    return opciones[orden.indexOf(clave)]?.querySelector('a');
  }

  let reloj;
  function terminar(mensaje) {
    clearInterval(reloj);
    reloj = undefined;
    espera.disabled = false;
    boton.textContent = 'Marcar una';
    estado.textContent = mensaje;
  }

  boton.addEventListener('click', () => {
    if (reloj !== undefined) return terminar('Espera cancelada');
    const preguntas = test.querySelectorAll('.card[id^="quest_"]');
    for (const pregunta of preguntas) {
      const enlace = alternativa(pregunta);
      if (!enlace) continue;
      const numero = pregunta.id.slice(6);
      const fin = Date.now() + Number(espera.value) * 60000;

      function actualizar() {
        const segundos = Math.ceil((fin - Date.now()) / 1000);
        if (segundos > 0) {
          estado.textContent = 'Pregunta ' + numero + ' · ' + segundos + ' s';
          return;
        }
        if (document.hidden || !enlace.isConnected || alternativa(pregunta) !== enlace) {
          return terminar('Revisa la pregunta ' + numero);
        }
        enlace.click();
        const marcada = enlace.closest('li')?.classList.contains('active');
        terminar(marcada ? 'Pregunta ' + numero + ' marcada' : 'Revisa la pregunta ' + numero);
      }

      if (espera.value !== '0') {
        espera.disabled = true;
        boton.textContent = 'Cancelar';
        reloj = setInterval(actualizar, 250);
      }
      actualizar();
      return;
    }
    terminar('Sin preguntas pendientes detectables');
  });
})();
