// One short demonstration per interaction. The static SVG is also the final frame.
(() => {
  if (!Element.prototype.animate || !Element.prototype.getAnimations) return;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');

  function pulse(shape, delay, duration = 400) {
    const fill = getComputedStyle(shape).fill;
    shape.animate({
      transform: ['scale(1)', 'scale(1.24)', 'scale(1)'],
      fill: [fill, 'var(--signal)', fill]
    }, {delay, duration, easing: 'ease-in-out'});
  }

  function reveal(shape, delay, duration = 300) {
    shape.animate({opacity: [.2, 1], transform: ['scale(.65)', 'scale(1)']},
      {delay, duration, fill: 'backwards', easing: 'ease-out'});
  }

  // Move a short dash along the actual route, including bends in the mesh.
  function packet(path, delay, duration) {
    const length = path.getTotalLength();
    path.style.strokeDasharray = `7 ${length + 8}`;
    path.animate({
      strokeDashoffset: ['7', String(-length)],
      opacity: [0, 1, 1, 1, 0]
    }, {delay, duration});
  }

  function sweep(svg, transform, duration) {
    svg.querySelector('.sweep').animate({
      transform: ['translate(0,0)', transform],
      opacity: [0, 1, 1, 1, 0]
    }, {duration});
  }

  function serving(svg) {
    const [input, output] = svg.querySelectorAll('.flow');
    svg.querySelectorAll('.prompt rect').forEach((cell, i) => pulse(cell, i * 31, 310));
    packet(input, 590, 420);
    svg.querySelectorAll('.cache path').forEach((layer, i) => {
      layer.animate({transform: ['translateY(0)', 'translateY(-7px)', 'translateY(0)']},
        {delay: 910 + i * 115, duration: 480, easing: 'ease-in-out'});
    });
    packet(output, 1460, 430);
    svg.querySelectorAll('.tokens rect').forEach((token, i) => reveal(token, 1830 + i * 205));
  }

  // Use the bar positions as start times. B and C run concurrently after A.
  function schedule(svg) {
    const tasks = svg.querySelectorAll('.node circle');
    const slots = svg.querySelectorAll('.slot');
    const bars = svg.querySelectorAll('rect');
    const start = bars[0].x.baseVal.value;
    const end = Math.max(...Array.from(bars, bar => bar.x.baseVal.value + bar.width.baseVal.value));
    const duration = 2200;
    const scale = duration / (end - start);
    sweep(svg, `translateX(${end - start}px)`, duration);
    bars.forEach((bar, i) => {
      const delay = (bar.x.baseVal.value - start) * scale;
      const run = bar.width.baseVal.value * scale;
      if (tasks[i]) pulse(tasks[i], delay, run);
      (slots[i] || bar).animate({opacity: [.23, 1, 1], offset: [0, .15, 1]},
        {delay, duration: run, fill: 'backwards'});
    });
  }

  function routing(svg) {
    const endpoints = svg.querySelectorAll('.green');
    pulse(endpoints[0], 0);
    packet(svg.querySelector('.flow'), 150, 1650);
    pulse(endpoints[1], 1540);
  }

  function compiler(svg) {
    const [source, ...workers] = svg.querySelectorAll('rect');
    pulse(source, 0);
    svg.querySelectorAll('.flow').forEach((line, i) => {
      packet(line, 200 + i * 380, 540);
      pulse(workers[i], 620 + i * 380);
    });
  }

  function matrix(svg) {
    sweep(svg, 'translateY(69px)', 1600);
    svg.querySelectorAll('.on:not(.factor)').forEach(cell => {
      pulse(cell, (cell.y.baseVal.value - 19) * 23);
    });
    svg.querySelectorAll('.factor').forEach(cell => reveal(cell, 1550));
  }

  const demos = {serving, planning: schedule, routing, compiler, multicore: schedule, matrix};
  for (const diagram of document.querySelectorAll('.project-diagram[data-demo]')) {
    const svg = diagram.querySelector('svg');
    const demo = demos[diagram.dataset.demo];
    if (!demo) continue;
    const button = document.createElement('button');
    button.type = 'button';
    button.setAttribute('aria-label', 'Play animation for ' + diagram.closest('li').querySelector('h4').textContent);
    diagram.append(button);

    const animations = () => svg.getAnimations({subtree: true});
    function play() {
      if (!reduced.matches && !animations().length) demo(svg);
    }
    button.addEventListener('pointerenter', event => {
      if (event.pointerType === 'mouse') play();
    });
    button.addEventListener('click', play);
  }

  reduced.addEventListener('change', () => {
    if (!reduced.matches) return;
    document.querySelectorAll('.project-diagram svg').forEach(svg => {
      svg.getAnimations({subtree: true}).forEach(animation => animation.cancel());
    });
  });
})();
