// 사용 가이드의 화면 사진을 한 장씩 넘겨 본다. 스크립트가 없는 환경에서는 각 촬영본을 문서 순서대로 모두 보여준다.
for (const gallery of document.querySelectorAll('.shots')) {
  const frames = Array.from(gallery.querySelectorAll('figure'));
  if (frames.length < 2) continue;
  const controls = document.createElement('div');
  controls.className = 'shot-controls';
  const buttons = frames.map((frame, index) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = frame.dataset.label;
    button.addEventListener('click', () => show(index));
    controls.append(button);
    return button;
  });
  function show(index) {
    frames.forEach((frame, i) => {
      frame.hidden = i !== index;
      buttons[i].setAttribute('aria-pressed', String(i === index));
    });
  }
  for (const mark of gallery.querySelectorAll('[data-next]')) {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = mark.className;
    button.style.cssText = mark.style.cssText;
    button.setAttribute('aria-label', mark.dataset.action);
    button.addEventListener('click', () => {
      const index = Number(mark.dataset.next);
      show(index);
      buttons[index].focus({preventScroll: true});
    });
    mark.replaceWith(button);
  }
  gallery.prepend(controls);
  show(0);
}
