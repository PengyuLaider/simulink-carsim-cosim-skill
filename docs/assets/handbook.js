'use strict';

if (location.protocol === 'file:') {
  for (const anchor of document.querySelectorAll('a[data-local]')) {
    anchor.href = anchor.dataset.local;
  }
}

const nav = document.querySelector('.stage-nav');
const tabs = [...nav.querySelectorAll('[data-tab]')];
const panels = tabs.map(tab => document.getElementById(tab.hash.slice(1)));
nav.setAttribute('role', 'tablist');
panels[0].parentElement.dataset.tabs = '';
for (const [i, tab] of tabs.entries()) {
  tab.setAttribute('role', 'tab');
  tab.setAttribute('aria-controls', panels[i].id);
  panels[i].setAttribute('role', 'tabpanel');
  panels[i].setAttribute('aria-labelledby', tab.id);
  panels[i].tabIndex = 0;
  tab.addEventListener('click', event => {
    event.preventDefault();
    selectTab(i);
    try { history.replaceState(null, '', tab.hash); } catch { /* Local file URLs can restrict history. */ }
  });
  tab.addEventListener('keydown', event => {
    const n = tabs.length;
    const next = { ArrowRight:(i+1)%n, ArrowDown:(i+1)%n, ArrowLeft:(i+n-1)%n,
      ArrowUp:(i+n-1)%n, Home:0, End:n-1 }[event.key];
    if (next === undefined) return;
    event.preventDefault();
    tabs[next].click();
    tabs[next].focus();
  });
}
function selectTab(index) {
  tabs.forEach((tab,i) => {
    tab.setAttribute('aria-selected', String(i === index));
    tab.tabIndex = i === index ? 0 : -1;
    panels[i].hidden = i !== index;
  });
}
function selectFromLocation() {
  const i = panels.findIndex(panel => '#' + panel.id === location.hash);
  if (i !== -1) selectTab(i);
}
selectTab(0);
selectFromLocation();
window.addEventListener('hashchange', selectFromLocation);

for (const button of document.querySelectorAll('[data-copy]')) {
  button.hidden = false;
  button.addEventListener('click', async () => {
    const source = document.getElementById(button.dataset.copy);
    const status = document.getElementById('copy-status');
    try {
      await navigator.clipboard.writeText(source.textContent);
      status.textContent = '已复制，可以随参考材料一起提问。';
    } catch {
      source.focus();
      const selection = window.getSelection();
      if (selection) {
        const range = document.createRange();
        range.selectNodeContents(source);
        selection.removeAllRanges();
        selection.addRange(range);
      }
      status.textContent = '请用 Ctrl+C 或 ⌘C 复制选中的内容。';
    }
  });
}
