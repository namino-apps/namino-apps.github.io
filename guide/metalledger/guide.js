// 한 개를 제외하고 다시 넣는 연습만 제공하며 입력 상태는 저장하지 않는다.
const byId = id => document.getElementById(id);
const lock = byId('lock');
const minus = byId('minus');
const plus = byId('plus');
let locked = false;
let included = true;

function render() {
  lock.hidden = false;
  lock.textContent = locked ? '鍵を開ける' : '鍵を閉じる';
  minus.hidden = plus.hidden = locked;
  minus.disabled = !included;
  plus.disabled = included;
  byId('sum').textContent = included ? '1点　40,000円' : '0点　0円';
  byId('ring').hidden = locked && !included;
  byId('number').textContent = included ? '1個' : '0個';
  byId('hint').textContent = locked
    ? (included ? '鍵を開けると数量を変更できます。' : '明細が隠れました。鍵を開けて「＋」で戻せます。')
    : (included ? '「−」を押して指輪を外してみましょう。' : '買取対象外です。鍵を閉じてみましょう。');
}

lock.onclick = () => { locked = !locked; render(); };
minus.onclick = () => { included = false; render(); };
plus.onclick = () => { included = true; render(); };
render();
