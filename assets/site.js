// 언어 메뉴에서 직접 고른 언어를 이 브라우저에만 기억한다. 첫 화면(/)에서 다음에 쓸 언어를 정할 때 읽는다.
document.addEventListener('click', function (event) {
  var link = event.target.closest('a[data-language]');
  if (!link) return;
  // 읽던 위치(#…)를 같은 페이지의 다른 언어에서도 이어 간다.
  if (location.hash && !link.hash) link.hash = location.hash;
  try { localStorage.setItem('language', link.dataset.language); } catch (e) { /* 저장을 막아도 이동은 된다. */ }
});
