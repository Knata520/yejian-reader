import { makeBook } from './vendor/view.js';

const view = document.querySelector('foliate-view');
const call = (name, value) => window.flutter_inappwebview?.callHandler(name, value);
let config, lastEventTime = 0;
let ready = false;
let reportPosition = false;

function useSettings(options) {
  config = options;
  if (!view.renderer) return;
  reportPosition = false;
  const renderer = view.renderer;
  const dual = config.dual && innerWidth >= 900;
  const scrolling = config.motion === 'scroll';
  const preferred = config.font.replace(/[^\p{L}\p{N} _-]/gu, '');
  document.body.style.background = config.background;
  if (!view.isFixedLayout) renderer.setAttribute('no-marginals', '');
  renderer.setAttribute('flow', scrolling ? 'scrolled' : 'paginated');
  renderer.toggleAttribute('animated', config.motion === 'slide');
  renderer.setAttribute('max-column-count', dual && !scrolling ? '2' : '1');
  renderer.setAttribute('max-column-count-portrait', '1');
  renderer.setAttribute('max-inline-size', '690px');
  renderer.setAttribute('margin', config.margin + 'px');
  renderer.setAttribute('gap', '6%');
  if (view.isFixedLayout) {
    renderer.spread = dual && !scrolling ? 'landscape' : 'none';
  }
  const family = config.customFont ? 'ReaderImported' : preferred ? JSON.stringify(preferred) : 'serif';
  renderer.setStyles?.(`
    html, body {
      background: ${config.background} !important;
      color: ${config.foreground} !important;
      font-family: ${family}, serif !important;
      font-size: ${config.size}px !important;
      line-height: ${config.line} !important;
      color-scheme: ${config.dark ? 'dark' : 'light'};
    }
    body :is(p, div, span, li, blockquote, em, strong, h1, h2, h3, h4) {
      color: inherit !important; font-family: inherit !important; line-height: inherit !important;
    }
    p { margin-block-end: ${config.gap}px !important; }
    ${config.customFont ? "@font-face { font-family: ReaderImported; src: url('" + new URL('font', location.href).href + "?name=" + encodeURIComponent(config.font) + "'); }" : ''}
  `);
}

function touchOrKey(doc, index) {
  const win = doc.defaultView;
  const hasSelection = () => {
    const selected = win.getSelection();
    return !!selected && !selected.isCollapsed && !!selected.toString().trim();
  };
  let selectionActive = false;
  const publishSelection = () => {
    if (!view.renderer?.getContents().some(content => content.doc === doc)) return;
    selectionActive = hasSelection();
    if (!selectionActive) return void call('selection', null);
    const selected = win.getSelection().getRangeAt(0);
    const contents = selected.cloneContents();
    for (const ruby of contents.querySelectorAll('rt, rp')) ruby.remove();
    const text = contents.textContent.trim();
    if (!text) return void call('selection', null);
    const context = selected.commonAncestorContainer.parentElement?.closest('p,li,blockquote,div')?.textContent;
    call('selection', { text, context: context?.slice(0, 6000) ?? text,
      locator: view.getCFI(index, selected) });
  };
  let timer;
  doc.addEventListener('selectionchange', () => {
    if (hasSelection()) selectionActive = true;
    clearTimeout(timer);
    timer = setTimeout(publishSelection, 160);
  });
  doc.addEventListener('keydown', key);
  let press;
  const moved = event => Math.hypot(event.clientX - press.x, event.clientY - press.y) >= 12;
  doc.addEventListener('pointerdown', event => {
    call('interaction', true);
    press = event.pointerType === 'touch' && event.isPrimary ? {
      id: event.pointerId, x: event.clientX, y: event.clientY, time: event.timeStamp,
      hadSelection: selectionActive || hasSelection(), moved: false,
    } : null;
  }, true);
  doc.addEventListener('pointermove', event => {
    if (press && event.pointerId === press.id && moved(event)) press.moved = true;
  });
  doc.addEventListener('pointercancel', () => { press = null; });
  doc.addEventListener('touchmove', () => { reportPosition = true; }, { passive: true });
  doc.addEventListener('pointerup', event => {
    if (!press || press.id !== event.pointerId) return;
    const suppress = press.hadSelection || selectionActive || hasSelection() ||
      press.moved || moved(event) || event.timeStamp - press.time >= 350;
    press = null;
    if (suppress || event.target.closest?.('a, button, input')) return;
    const fraction = (event.clientX + (win.frameElement?.getBoundingClientRect().left ?? 0)) / innerWidth;
    const rtl = view.renderer?.isRtlPageOrder || view.renderer?.isVertical ||
      view.book?.dir === 'rtl';
    if (fraction < .16) turn(rtl ? 1 : -1);
    else if (fraction > .84) turn(rtl ? -1 : 1);
    else call('tapCenter', true);
  });
  doc.addEventListener('wheel', wheel, { passive: false });
}

function wheel(event) {
  if (event.ctrlKey) return;
  if (config.motion === 'scroll') {
    if (event.deltaY) reportPosition = true;
    return;
  }
  const now = performance.now();
  event.preventDefault();
  if (now - lastEventTime < 235) return;
  lastEventTime = now;
  if (event.deltaY > 0) turn(1);
  if (event.deltaY < 0) turn(-1);
}

function key(event) {
  if (!ready) return;
  const translate = event.ctrlKey && event.key.toLowerCase() === 't';
  const direction = ['ArrowLeft', 'PageUp', 'AudioVolumeUp'].includes(event.key) ? -1 :
    ['ArrowRight', 'PageDown', ' ', 'AudioVolumeDown'].includes(event.key) ? 1 : 0;
  if (!direction && !translate) return;
  event.preventDefault();
  if (translate) call('translate', true);
  else if (!event.key.startsWith('Audio') || config.volume) {
    turn(direction);
    call('interaction', true);
  }
}

function turn(direction) {
  if (!ready) return;
  clearSelection();
  reportPosition = true;
  return direction < 0 ? view.prev() : view.next();
}

function clearSelection() {
  if (view.renderer) view.deselect?.();
  call('selection', null);
}

function publishLocation(detail) {
  if (!detail?.cfi) return;
  call('location', {
    locator: detail.cfi,
    percent: Number.isFinite(detail.fraction) ? Math.min(1, Math.max(0, detail.fraction)) : 0,
  });
}

function outline(entries, depth = 0) {
  return (entries ?? []).flatMap(item => [
    ...(item.href ? [{ label: item.label, locator: item.href, depth }] : []),
    ...outline(item.subitems, depth + 1),
  ]);
}

view.addEventListener('load', ({ detail }) => touchOrKey(detail.doc, detail.index));
view.addEventListener('link', () => { reportPosition = true; });
view.addEventListener('external-link', event => event.preventDefault());
view.addEventListener('relocate', ({ detail }) => {
  if (ready && reportPosition && detail.reason !== 'anchor') publishLocation(detail);
});
window.addEventListener('resize', () => config && useSettings(config));
window.addEventListener('keydown', key);
window.addEventListener('wheel', wheel, { passive: false });

window.readerBridge = {
  async open(initial, settings) {
    try {
      const book = await makeBook(new URL('book.epub', location.href).href);
      if (!book.transformTarget) throw new Error('无法读取 EPUB 书籍');
      book.transformTarget.addEventListener('load', ({ detail }) => {
        if (detail.isScript) detail.allow = false;
      });
      await view.open(book);
      view.renderer.addEventListener('user-scroll', () => {
        if (ready && config.motion === 'scroll') reportPosition = true;
      });
      useSettings(settings);
      call('contents', outline(book.toc));
      await view.init({ lastLocation: initial || null, showTextStart: false });
      ready = true;
      // Restoring a saved CFI can change the displayed spread on a different
      // viewport. Preserve the saved CFI until the reader actually navigates.
      if (!initial) publishLocation(view.lastLocation);
    } catch (error) {
      call('readerError', String(error));
    }
  },
  useSettings,
  turn,
  clearSelection,
  jump(locator) {
    if (!ready) return;
    reportPosition = true;
    return view.goTo(locator);
  },
};

if (window.flutter_inappwebview?.callHandler) call('bridgeReady', true);
else window.addEventListener('flutterInAppWebViewPlatformReady', () => call('bridgeReady', true), { once: true });
