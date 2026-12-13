import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { existsSync } from 'node:fs';
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { runInNewContext } from 'node:vm';

const source = await readFile(new URL('../assets/foliate/bridge.js', import.meta.url), 'utf8');
const paginatorSource = await readFile(new URL('../assets/foliate/vendor/paginator.js', import.meta.url), 'utf8');

function bridgeFor(book) {
  const calls = [];
  const renderer = Object.assign(new EventTarget(), {
    setAttribute() {},
    toggleAttribute() {},
  });
  const view = Object.assign(new EventTarget(), {
    renderer,
    async open(opened) { this.book = opened; },
    prev: () => calls.push(['turn', -1]),
    next: () => calls.push(['turn', 1]),
    deselect: () => calls.push(['deselect']),
    getCFI: () => 'selection-cfi',
    async init({ lastLocation }) {
      this.lastLocation = { cfi: lastLocation, fraction: 0.25 };
      relocate(lastLocation, 'navigation');
    },
  });
  function relocate(cfi, reason) {
    view.dispatchEvent(new CustomEvent('relocate', {
      detail: { cfi, fraction: 0.25, reason },
    }));
  }
  const window = Object.assign(new EventTarget(), {
    flutter_inappwebview: { callHandler: (...args) => calls.push(args) },
  });
  const foliateImport = "import { makeBook } from './vendor/view.js';";
  assert.ok(source.startsWith(foliateImport));
  runInNewContext(source.slice(foliateImport.length), {
    makeBook: async () => book,
    document: { querySelector: () => view, body: { style: {} } },
    window,
    URL,
    innerWidth: 800,
    location: { href: 'http://127.0.0.1/reader.html' },
    setTimeout,
    clearTimeout,
  });
  return { bridge: window.readerBridge, view, renderer, relocate, calls };
}

test('EPUB scroll interaction reports progress without replacing restored or reflowed positions', async () => {
  const { bridge, renderer, relocate, calls } = bridgeFor({ transformTarget: new EventTarget() });
  const settings = { motion: 'scroll', font: '', margin: 20 };
  await bridge.open('saved', settings);
  relocate('initial-reflow', 'anchor');
  assert.deepEqual(calls.filter(([name]) => name === 'location'), []);

  renderer.dispatchEvent(new Event('user-scroll'));
  relocate('scrollbar', 'scroll');
  relocate('font-reflow', 'anchor');
  bridge.useSettings(settings);
  relocate('settings-reflow', 'scroll');
  assert.deepEqual(
    calls.filter(([name]) => name === 'location').map(([, value]) => value.locator),
    ['scrollbar'],
  );
});

test('invalid EPUB reports a readable Chinese error', async () => {
  const { bridge, calls } = bridgeFor({});
  await bridge.open('', {});
  assert.deepEqual(calls.find(([name]) => name === 'readerError'), [
    'readerError', 'Error: 无法读取 EPUB 书籍',
  ]);
});

test('center taps open the toolbar, edge taps follow reading order, and selection suppresses both', async () => {
  const book = { transformTarget: new EventTarget() };
  const { bridge, view, renderer, calls } = bridgeFor(book);
  const doc = new EventTarget();
  renderer.getContents = () => [{ doc }];
  let selected = null;
  doc.defaultView = {
    innerWidth: 1600,
    frameElement: { getBoundingClientRect: () => ({ left: -400 }) },
    getSelection: () => selected,
  };
  await bridge.open('saved', { motion: 'instant', font: '' });
  view.dispatchEvent(new CustomEvent('load', { detail: { doc, index: 0 } }));

  function pointer(type, x, timeStamp) {
    const event = new Event(type);
    Object.defineProperty(event, 'timeStamp', { value: timeStamp });
    Object.assign(event, {
      pointerType: 'touch', pointerId: 1, isPrimary: true, clientX: x + 400, clientY: 50,
    });
    doc.dispatchEvent(event);
  }
  function tap(x) {
    pointer('pointerdown', x, 0);
    pointer('pointerup', x, 90);
  }
  for (const [vertical, dir] of [[false, 'ltr'], [true, 'ltr'], [false, 'rtl']]) {
    renderer.isVertical = vertical;
    book.dir = dir;
    tap(25);
    tap(780);
    const rtl = vertical || dir === 'rtl';
    assert.deepEqual(calls.splice(0).filter(([name]) => name === 'turn' || name === 'tapCenter'),
      [['turn', rtl ? 1 : -1], ['turn', rtl ? -1 : 1]]);
  }
  for (const x of [128, 400, 672]) tap(x);
  assert.deepEqual(calls.splice(0).filter(([name]) => name === 'tapCenter'),
    Array.from({ length: 3 }, () => ['tapCenter', true]));

  const rubyNodes = new Set(['きんぱく', '(', ')']);
  const fragment = {
    querySelectorAll(selector) {
      assert.equal(selector, 'rt, rp');
      return [...rubyNodes].map(reading => ({ remove: () => rubyNodes.delete(reading) }));
    },
    get textContent() { return '緊迫' + [...rubyNodes].join(''); },
  };
  selected = {
    isCollapsed: false,
    toString: () => '緊迫きんぱく',
    getRangeAt: () => ({ cloneContents: () => fragment, commonAncestorContainer: {} }),
  };
  doc.dispatchEvent(new Event('selectionchange'));
  await new Promise(resolve => setTimeout(resolve, 180));
  assert.equal(calls.find(([name]) => name === 'selection')?.[1].text, '緊迫');

  tap(20);
  tap(400);
  pointer('pointerdown', 400, 0);
  selected = null;
  pointer('pointerup', 400, 90);
  doc.dispatchEvent(new Event('selectionchange'));
  await new Promise(resolve => setTimeout(resolve, 180));
  assert.deepEqual(calls.filter(([name]) => name === 'turn'), []);

  pointer('pointerdown', 400, 0);
  pointer('pointerup', 400, 350);
  pointer('pointerdown', 400, 0);
  pointer('pointerup', 412, 90);
  pointer('pointerdown', 400, 0);
  pointer('pointermove', 460, 20);
  pointer('pointerup', 400, 90);
  doc.closest = selector => selector.includes('a') ? {} : null;
  tap(400);
  assert.deepEqual(calls.filter(([name]) => name === 'turn' || name === 'tapCenter'), []);
  bridge.clearSelection();
  assert.deepEqual(calls.slice(-2), [['deselect'], ['selection', null]]);
});

const chromium = [
  process.env.READER_TEST_CHROMIUM,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/usr/bin/google-chrome', '/usr/bin/chromium',
].find(path => path && existsSync(path));
const externalBrowser = process.env.READER_TEST_EXTERNAL_BROWSER === '1';

function paginatorFor(direction) {
  const nodeFilter = { SHOW_ELEMENT: 1, SHOW_TEXT: 4, SHOW_CDATA_SECTION: 8,
    FILTER_ACCEPT: 1, FILTER_REJECT: 2, FILTER_SKIP: 3 };
  const dimensions = { width: 380, height: 500 };
  const frames = [];

  class Element extends EventTarget {
    style = {
      setProperty: (key, value) => { this.style[key] = value; },
      getPropertyValue: key => this.style[key] ?? '',
      getPropertyPriority: () => '',
    };
    classList = { toggle() {} };
    children = [];
    attributes = new Map();
    clientWidth = dimensions.width;
    scrollLeft = 0;
    #top = 0;
    get scrollTop() { return this.#top; }
    set scrollTop(value) {
      assert.ok(value >= 0, 'requested a negative scrollTop');
      this.#top = Math.max(0, value);
    }
    append(child) { this.children.push(child); }
    removeChild(child) { this.children.splice(this.children.indexOf(child), 1); }
    replaceChildren(...children) { this.children = children; }
    getBoundingClientRect() {
      return { left: 0, top: 0, ...dimensions,
        height: parseFloat(this.style.height) || dimensions.height };
    }
    getAttribute(name) { return this.attributes.get(name); }
    setAttribute(name, value) { this.attributes.set(name, value); }
    hasAttribute(name) { return this.attributes.has(name); }
    animate(keyframes) {
      frames.push(keyframes);
      return { finished: Promise.resolve(), cancel() {} };
    }
    attachShadow() {
      const elements = new Map(['top', 'container', 'background', 'header', 'footer']
        .map(name => [name, new Element()]));
      this.container = elements.get('container');
      return { getElementById: id => elements.get(id) };
    }
  }

  const makeRange = () => ({
    selectNodeContents() {},
    getBoundingClientRect: () => ({ ...dimensions, height: 3 * dimensions.height }),
    setStart(node) { this.startContainer = node; },
    setEnd() {},
    cloneRange() { return { ...this }; },
    collapse() {},
  });
  function makeChapter() {
    const nodes = Array.from({ length: 3 }, (_, index) => ({
      nodeType: 1, index,
      getBoundingClientRect: () => ({ left: 12, right: 325,
        top: index * dimensions.height + 10, bottom: (index + 1) * dimensions.height - 10 }),
    }));
    const body = new Element();
    body.dir = direction;
    body.querySelectorAll = () => [];
    const selection = { isCollapsed: true, toString: () => selection.isCollapsed ? '' : '本文' };
    const doc = Object.assign(new EventTarget(), {
      body, selection, hasFocus: () => false, createRange: makeRange,
      documentElement: new Element(),
      fonts: { ready: Promise.resolve() },
      defaultView: {
        getComputedStyle: () => ({ writingMode: 'vertical-rl', direction }),
        getSelection: () => selection,
      },
      getSelection: () => selection,
      createTreeWalker(_, __, { acceptNode }) {
        const visible = nodes.filter(node => acceptNode(node) === nodeFilter.FILTER_ACCEPT);
        return { nextNode: () => visible.shift() };
      },
    });
    selection.removeAllRanges = selection.addRange = () => {};
    for (const node of [body, ...nodes]) node.ownerDocument = doc;
    return doc;
  }
  const document = {
    hidden: false,
    createRange: makeRange,
    createElement(tag) {
      const element = new Element();
      if (tag === 'iframe') Object.defineProperty(element, 'src', {
        set() {
          element.contentDocument = makeChapter();
          queueMicrotask(() => element.dispatchEvent(new Event('load')));
        },
      });
      return element;
    },
  };
  let Paginator;
  runInNewContext(paginatorSource.replace('export class Paginator', 'class Paginator'), {
    HTMLElement: Element, NodeFilter: nodeFilter,
    ResizeObserver: class { observe() {} unobserve() {} },
    getComputedStyle: () => ({ getPropertyValue: name => ({
      '--_max-inline-size': 690, '--_max-column-count-spread': 1,
      '--_margin': 20, '--_gap': 6,
    })[name] }),
    customElements: { define: (_, impl) => { Paginator = impl; } },
    matchMedia: () => new EventTarget(), visualViewport: { scale: 1 },
    document, Event, CustomEvent, console, setTimeout, clearTimeout,
    requestAnimationFrame: action => queueMicrotask(action),
  });
  const paginator = new Paginator();
  return { paginator, frames, dimensions };
}

test('paginated selection rejects external scroll offsets synchronously on both axes', async () => {
  const { paginator, dimensions: { height } } = paginatorFor('ltr');
  paginator.open({ sections: [{ load: () => 'chapter' }] });
  await paginator.goTo({ index: 0 });
  await paginator.next();
  const doc = paginator.getContents()[0].doc;
  const container = paginator.container;
  doc.selection.isCollapsed = false;
  doc.dispatchEvent(new Event('selectionchange'));
  const events = [];
  for (const type of ['relocate', 'user-scroll']) {
    paginator.addEventListener(type, () => events.push(type));
  }
  container.scrollTop = height;
  container.scrollLeft = 14;
  container.dispatchEvent(new Event('scroll'));
  assert.equal(container.scrollTop, 2 * height);
  assert.equal(container.scrollLeft, 0);
  assert.equal(paginator.page, 2);
  await new Promise(resolve => setTimeout(resolve, 270));
  assert.deepEqual(events, []);
});

test('vertical pages use positive scrollTop and top/bottom coordinates, with safe chapter bounds', async () => {
  for (const direction of ['ltr', 'rtl']) {
    const { paginator, frames, dimensions: { height } } = paginatorFor(direction);
    let fail = true;
    paginator.open({ dir: direction, sections: [
      { load: () => 'one' },
      { load: () => fail ? Promise.reject(new Error('fixture load error')) : 'two' },
    ] });
    let detail;
    paginator.addEventListener('relocate', e => {
      assert.ok(!paginator.container.children[0].style.transform);
      detail = e.detail;
    });
    await paginator.goTo({ index: 0 });
    const doc = paginator.getContents()[0].doc;
    const offset = () => paginator.container.scrollTop;
    const send = (type, x, y, fingers) => {
      const point = { identifier: 1, screenX: x, screenY: y };
      const event = Object.assign(new Event(type, { cancelable: true }), {
        changedTouches: [point], touches: fingers ? [point] : [],
      });
      doc.dispatchEvent(event);
      return event.defaultPrevented;
    };
    const turnGesture = (dx, dy, duringDrag = () => {}) => {
      send('touchstart', 160, 160, 1);
      const consumed = send('touchmove', 160 + dx, 160 + dy, 1);
      duringDrag();
      send('touchend', 160 + dx, 160 + dy, 0);
      return consumed;
    };
    const settle = () => new Promise(resolve => setImmediate(resolve));
    assert.equal(offset(), height);
    assert.equal(detail.range.startContainer.index, 0);
    assert.equal(paginator.isVertical, true);
    assert.equal(paginator.isRtlPageOrder, true);
    if (direction === 'rtl') {
      assert.equal(doc.documentElement.style.direction, 'ltr');
      assert.equal(doc.body.style.direction, 'rtl');
    }
    await paginator.prev();
    assert.equal(offset(), height);
    await paginator.next();
    assert.equal(offset(), 2 * height);
    assert.equal(detail.range.startContainer.index, 1);
    await paginator.prev();
    assert.equal(offset(), height);
    assert.equal(turnGesture(22, 120), false);
    assert.equal(offset(), height);
    assert.equal(turnGesture(100, 5), true);
    send('touchstart', 160, 160, 1);
    assert.equal(offset(), 2 * height);
    send('touchend', 160, 160, 0);
    await settle();
    assert.equal(turnGesture(-100, 5), true);
    assert.equal(offset(), height);
    await settle();

    doc.selection.isCollapsed = false;
    doc.dispatchEvent(new Event('pointerdown'));
    doc.dispatchEvent(new Event('selectionchange'));
    assert.equal(turnGesture(100, 0), false);
    await new Promise(resolve => setTimeout(resolve, 730));
    assert.equal(offset(), height);
    doc.selection.isCollapsed = true;

    paginator.setAttribute('animated', '');
    turnGesture(100, 0, () => {
      assert.equal(paginator.container.children[0].style.transform, 'translateX(100px)');
    });
    assert.equal(offset(), 2 * height);
    await settle();
    assert.equal(frames.at(-1)[0].transform, 'translateX(-280px)');

    await paginator.goTo({ index: 0, anchor: 1 });
    await assert.rejects(paginator.next(), /fixture load error/);
    fail = false;
    await paginator.next();
    assert.equal(detail.index, 1);
    await paginator.goTo({ index: 1, anchor: 1 });
    await paginator.next();
    assert.equal(detail.index, 1);
    assert.equal(offset(), 3 * height);
  }
});

// Runs in Chromium so real CSS columns and browser scroll clamping are exercised.
async function checkVerticalPages() {
  const check = (condition, message) => { if (!condition) throw new Error(message); };
  const { Paginator } = await import('/paginator.js');
  const roots = new WeakMap();
  const attach = Element.prototype.attachShadow;
  Element.prototype.attachShadow = function (options) {
    const shadow = attach.call(this, options);
    roots.set(this, shadow);
    return shadow;
  };
  const pageSource = direction => URL.createObjectURL(new Blob([
    '<!doctype html><html dir="' + direction + '"><meta charset="utf-8">' +
    '<style>html { writing-mode: vertical-rl } p { margin: 0; font: 22px serif }</style>' +
    Array.from({ length: 60 }, (_, i) => '<p id="p' + i + '">' +
      '日本語の縦書きでページを読み進めます。'.repeat(8) + '</p>').join(''),
  ], { type: 'text/html' }));
  const pause = (ms = 0) => new Promise(resolve => setTimeout(resolve, ms));
  const afterLayout = () => new Promise(resolve =>
    requestAnimationFrame(() => requestAnimationFrame(resolve)));
  function touch(doc, type, x, y, fingers) {
    const point = { identifier: 1, screenX: x, screenY: y };
    const event = Object.assign(new Event(type, { cancelable: true }), {
      changedTouches: [point],
      touches: fingers ? [point] : [],
    });
    doc.dispatchEvent(event);
    return event.defaultPrevented;
  }
  function swipe(doc, dx, dy) {
    touch(doc, 'touchstart', 160, 160, 1);
    const prevented = touch(doc, 'touchmove', 160 + dx, 160 + dy, 1);
    touch(doc, 'touchend', 160 + dx, 160 + dy, 0);
    return prevented;
  }

  for (const direction of ['ltr', 'rtl']) {
    const paginator = new Paginator();
    paginator.style.cssText = 'width: 380px; height: 760px';
    paginator.setAttribute('no-marginals', '');
    paginator.setAttribute('max-inline-size', '690px');
    paginator.setAttribute('max-column-count', '1');
    paginator.setAttribute('margin', '20px');
    document.body.append(paginator);
    const root = roots.get(paginator);
    const container = root.getElementById('container');
    let fail = true;
    const src = pageSource(direction);
    paginator.open({ dir: direction, sections: [
      { load: () => src },
      { load: () => fail ? Promise.reject(new Error('chapter load failed')) : src },
    ] });
    let visible, pageEvents = 0, relocateEvents = 0, userScrollEvents = 0;
    paginator.addEventListener('user-scroll', () => userScrollEvents++);
    paginator.addEventListener('relocate', ({ detail }) => {
      relocateEvents++;
      visible = detail.range.startContainer;
      if (detail.reason === 'page') pageEvents++;
      check(container.scrollTop >= 0, 'negative vertical scrollTop');
      check(!container.firstElementChild?.style.transform, 'transform during location calculation');
    });
    await paginator.goTo({ index: 0 });
    await pause();
    const doc = paginator.getContents()[0].doc;
    const size = paginator.size;
    check(size === 760, 'empty marginals still consume vertical viewport space');
    check(root.getElementById('header').childElementCount === 0 &&
      root.getElementById('footer').childElementCount === 0, 'unused marginals were rendered');
    const padding = doc.defaultView.getComputedStyle(doc.documentElement);
    check(padding.paddingTop === '20px' && padding.paddingBottom === '20px',
      'vertical pagination does not honor the configured top and bottom margin');
    check(getComputedStyle(container).overscrollBehavior === 'none', 'overscroll chaining enabled');
    const first = visible;
    const atPage = page => paginator.page === page &&
      Math.abs(container.scrollTop - size * page) < 1;
    check(paginator.isVertical && paginator.isRtlPageOrder, 'wrong reading direction');
    check(paginator.pages > 3 && atPage(1), 'wrong first page: ' +
      [paginator.pages, container.scrollTop, size, direction]);
    await paginator.prev();
    check(atPage(1), 'previous at beginning changed page');
    await paginator.next();
    check(atPage(2) && visible !== first && visible !== doc.body,
      'next did not update scroll or visible range');
    await paginator.prev();
    check(atPage(1), 'previous did not restore page');
    check(!swipe(doc, 20, 130), 'vertical swipe consumed');
    check(atPage(1), 'vertical swipe turned the page');
    const beforeRight = pageEvents;
    check(swipe(doc, 120, 5), 'right swipe ignored');
    // A new touch in the same frame must not invalidate the released swipe.
    touch(doc, 'touchstart', 160, 160, 1);
    check(atPage(2) && pageEvents === beforeRight + 1, 'right swipe did not advance at touchend');
    touch(doc, 'touchend', 160, 160, 0);
    await afterLayout();
    check(atPage(2), 'unchanged layout moved the page after a right swipe');
    const beforeLeft = [paginator.page, container.scrollTop, paginator.size, pageEvents];
    check(swipe(doc, -120, 5), 'left swipe ignored');
    check(atPage(1), 'left swipe did not go back at touchend: ' +
      `${beforeLeft} -> ${[paginator.page, container.scrollTop, paginator.size, pageEvents]} (${direction})`);
    await pause();

    const selection = doc.getSelection();
    const range = doc.createRange();
    range.setStart(doc.querySelector('#p0').firstChild, 0);
    range.setEnd(doc.querySelector('#p59').firstChild, 5);
    doc.dispatchEvent(new Event('pointerdown'));
    selection.removeAllRanges();
    selection.addRange(range);
    const before = pageEvents;
    check(!swipe(doc, 120, 0), 'native selection touch consumed');
    await pause(760);
    check(pageEvents === before && atPage(1), 'selection caused page turn');
    selection.removeAllRanges();

    await paginator.next();
    await afterLayout();
    const word = doc.createRange();
    word.selectNodeContents(visible === doc.body ? doc.querySelector('#p0') : visible);
    selection.addRange(word);
    await afterLayout();
    check(!selection.isCollapsed && atPage(2), 'failed to select text on the current page');
    const beforeScroll = relocateEvents;
    container.scrollTop = size;
    check(container.scrollTop === size, 'fixture did not move the native scroll offset');
    container.dispatchEvent(new Event('scroll'));
    check(atPage(2), 'external scroll did not synchronously restore the selected page');
    await pause(300);
    check(atPage(2) && relocateEvents === beforeScroll && userScrollEvents === 0,
      'external scroll reported a relocation or user scroll');
    selection.removeAllRanges();
    await paginator.prev();

    paginator.setAttribute('animated', '');
    const element = container.firstElementChild;
    const animate = element.animate;
    const started = new Promise(resolve => {
      element.animate = (...args) => {
        element.animate = animate;
        const animation = animate.call(element, ...args);
        resolve(animation);
        return animation;
      };
    });
    touch(doc, 'touchstart', 120, 150, 1);
    touch(doc, 'touchmove', 225, 151, 1);
    check(container.firstElementChild.style.transform === 'translateX(105px)', 'drag did not follow horizontally');
    touch(doc, 'touchend', 225, 151, 0);
    const animation = await started;
    check(animation.effect.getKeyframes()[0].transform.startsWith('translateX'),
      'animated page transition is not horizontal');
    await animation.finished;
    await pause();
    paginator.removeAttribute('animated');

    await paginator.goTo({ index: 0, anchor: 1 });
    try {
      await paginator.next();
      throw new Error('expected chapter load failure');
    } catch (error) {
      check(error.message === 'chapter load failed', error.message);
    }
    fail = false;
    await paginator.next();
    check(paginator.getContents()[0].index === 1, 'failed chapter load stranded navigation');
    const chapterTurn = new Promise(resolve => {
      const onRelocate = ({ detail }) => {
        if (detail.reason !== 'navigation' || detail.index !== 0) return;
        paginator.removeEventListener('relocate', onRelocate);
        resolve();
      };
      paginator.addEventListener('relocate', onRelocate);
    });
    check(swipe(paginator.getContents()[0].doc, -120, 0), 'chapter swipe ignored');
    await chapterTurn;
    await pause();
    check(paginator.getContents()[0].index === 0, 'swipe did not move to previous chapter');
    paginator.destroy();
    paginator.remove();
    URL.revokeObjectURL(src);
  }
}

test('Chromium vertical EPUB pages, gestures, selection, animation and recovery', {
  skip: !chromium && !externalBrowser && 'Chromium executable not available',
  timeout: externalBrowser ? 65000 : 25000,
}, async () => {
  let finish;
  const result = new Promise(resolve => { finish = resolve; });
  const server = createServer((request, response) => {
    if (request.url === '/paginator.js') {
      response.writeHead(200, { 'content-type': 'text/javascript' });
      response.end(paginatorSource);
    } else if (request.url === '/') {
      response.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
      response.end(`<!doctype html><body><pre id="result">pending</pre><script type="module">
        let result;
        try {
          await (${checkVerticalPages})();
          result = 'passed';
        } catch (error) {
          result = error.stack;
        }
        document.querySelector('#result').textContent = result;
        await fetch('/result', { method: 'POST', body: result });
      </script>`);
    } else if (request.method === 'POST' && request.url === '/result') {
      request.setEncoding('utf8');
      let body = '';
      request.on('data', chunk => { body += chunk; });
      request.on('end', () => {
        response.writeHead(204).end();
        finish(body);
      });
    } else {
      response.writeHead(404).end();
    }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const url = `http://127.0.0.1:${server.address().port}/`;
  let profile;
  let browser;
  let closed;
  let timer;
  try {
    const deadline = new Promise((_, reject) => {
      timer = setTimeout(() => reject(new Error('Chromium did not report a test result')),
        externalBrowser ? 60000 : 20000);
    });
    const outcomes = [result, deadline];
    if (externalBrowser) {
      console.log(`Open the Chromium regression fixture at ${url}`);
    } else {
      profile = await mkdtemp(join(tmpdir(), 'reader-chromium-'));
      browser = spawn(chromium, [
        '--headless', '--disable-gpu', '--no-first-run', '--disable-background-networking',
        ...(process.getuid?.() === 0 ? ['--no-sandbox'] : []),
        `--user-data-dir=${profile}`, url,
      ], { stdio: 'ignore', windowsHide: true });
      closed = once(browser, 'close');
      outcomes.push(closed.then(([code, signal]) => {
        throw new Error(`Chromium exited before reporting a result (code ${code}, signal ${signal})`);
      }));
    }
    assert.equal(await Promise.race(outcomes), 'passed');
  } finally {
    clearTimeout(timer);
    browser?.kill();
    await closed?.catch(() => {});
    server.close();
    server.closeAllConnections();
    if (profile) await rm(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 150 });
  }
});
