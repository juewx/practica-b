(() => {
  if (location.pathname.replace(/\/$/, '') !== '/examen-teorico/clase-B/test-online') return;
  const test = document.querySelector('#content-test');
  if (!test || document.getElementById('practica-estado')) return;

  const estado = document.createElement('button');
  estado.id = 'practica-estado';
  estado.type = 'button';
  estado.setAttribute('aria-label', 'Practica Clase B - Marcar respuestas');
  estado.style.cssText = 'cursor:pointer;position:fixed;bottom:15px;left:50%;transform:translateX(-50%);background:#16394a;color:white;padding:10px 16px;border-radius:12px;z-index:1030;font:15px system-ui';
  document.body.append(estado);

  function alternativa(pregunta) {
    const opciones = [...pregunta.querySelectorAll('ul.test_simple > li')];
    const clave = pregunta.querySelector('.option_correct')?.textContent.trim();
    const orden = pregunta.querySelector('.order_answer')?.textContent.trim();
    if (!clave || !orden || orden.length !== opciones.length ||
        new Set(orden).size !== opciones.length || !/^[1-9]$/.test(clave)) return;
    return opciones[orden.indexOf(clave)];
  }

  function marcar(intento = 0) {
    const preguntas = [...test.querySelectorAll('.card[id^="quest_"]')];
    const pendientes = [];
    for (const pregunta of preguntas) {
      const opcion = alternativa(pregunta);
      if (opcion && !opcion.classList.contains('active')) {
        opcion.querySelector('a')?.click();
      }
      if (!opcion?.classList.contains('active')) pendientes.push(pregunta.id.slice(6));
    }
    if (pendientes.length && intento < 8) {
      setTimeout(() => marcar(intento + 1), 500);
      return;
    }
    estado.disabled = false;
    estado.textContent = (preguntas.length - pendientes.length) + ' de ' + preguntas.length + ' marcadas';
    if (pendientes.length) estado.textContent += ' · Pendientes: ' + pendientes.join(', ');
    if (!preguntas.length) estado.textContent = 'No se encontraron preguntas.';
  }

  estado.textContent = 'Marcar respuestas · 1';
  estado.addEventListener('click', () => {
    estado.disabled = true;
    estado.textContent = 'Marcando…';
    marcar();
  });
})();
