const { chromium } = require('playwright');

const TARGET_URL = process.env.TAANGA_URL || 'http://127.0.0.1:3001';

(async () => {
  const browser = await chromium.launch({ headless: false });
  const page = await browser.newPage();

  const requests = [];
  page.on('request', (request) => requests.push(request.url()));

  const failures = [];
  const check = (name, condition) => {
    console.log(`${condition ? 'PASS' : 'FAIL'}  ${name}`);
    if (!condition) failures.push(name);
  };

  await page.goto(TARGET_URL, { waitUntil: 'networkidle' });

  check(
    'no WASM client requested on page load (resumability)',
    !requests.some((url) => url.includes('/static/ui_demo_app')),
  );

  check('preset stylesheet served', requests.some((url) => url.endsWith('/taanga-ui.css')));

  const collapsibleTrigger = page.locator('.tg-collapsible__trigger').first();
  const collapsibleContent = page.locator('[data-tg-attr-hidden="!faq-1-open"]').first();
  check('collapsible starts collapsed', await collapsibleContent.isHidden());
  await collapsibleTrigger.click();
  await page.waitForFunction(() => !document.querySelector('[data-tg-attr-hidden="!faq-1-open"]').hidden);
  check('collapsible opens and aria-expanded is true', (await collapsibleTrigger.getAttribute('aria-expanded')) === 'true');
  await collapsibleTrigger.click();
  await page.waitForFunction(() => document.querySelector('[data-tg-attr-hidden="!faq-1-open"]').hidden);
  check('collapsible closes again', await collapsibleContent.isHidden());

  const tabTwo = page.locator('#demo-tabs-tab-details');
  const panelOne = page.locator('#demo-tabs-panel-overview');
  const panelTwo = page.locator('#demo-tabs-panel-details');
  await tabTwo.click();
  await page.waitForFunction(() => !document.querySelector('#demo-tabs-panel-details').hidden);
  check('tab two visible after click', await panelTwo.isVisible());
  check('panel one hidden after click', await panelOne.isHidden());
  check(
    'aria-selected patched on both tabs',
    (await tabTwo.getAttribute('aria-selected')) === 'true' &&
      (await page.locator('#demo-tabs-tab-overview').getAttribute('aria-selected')) === 'false',
  );

  await page.locator('#email-input').fill('hello@taanga.dev');
  await page.waitForFunction(
    () => document.querySelector('[data-tg-text="email-value"]').textContent === 'hello@taanga.dev',
  );
  check('input echo patches the bound text node', true);

  const switchControl = page.locator('#alerts-control');
  check('switch starts unchecked', (await switchControl.getAttribute('aria-checked')) === 'false');
  await switchControl.click();
  await page.waitForFunction(() => document.querySelector('#alerts-control').getAttribute('aria-checked') === 'true');
  check('switch toggles aria-checked to true', true);

  const dialogTrigger = page.locator('.tg-dialog > .tg-button');
  const overlay = page.locator('.tg-dialog__overlay');
  await dialogTrigger.click();
  await page.waitForFunction(() => !document.querySelector('.tg-dialog__overlay').hidden);
  check('dialog opens (overlay visible)', await overlay.isVisible());
  check('dialog has aria-modal', (await page.locator('.tg-dialog__panel').getAttribute('aria-modal')) === 'true');
  await page.keyboard.press('Escape');
  await page.waitForFunction(() => document.querySelector('.tg-dialog__overlay').hidden);
  check('Escape closes the dialog', await overlay.isHidden());
  await dialogTrigger.click();
  await page.waitForFunction(() => !document.querySelector('.tg-dialog__overlay').hidden);
  await page.locator('.tg-dialog__backdrop').click({ position: { x: 4, y: 4 } });
  await page.waitForFunction(() => document.querySelector('.tg-dialog__overlay').hidden);
  check('backdrop click closes the dialog', await overlay.isHidden());

  const toastSaved = page.locator('[data-tg-attr-hidden="!toast-saved-visible"]');
  const toastError = page.locator('[data-tg-attr-hidden="!toast-error-visible"]');
  await page.locator('button[data-tg-arg="Profile saved"]').click();
  await page.waitForFunction(() => !document.querySelector('[data-tg-attr-hidden="!toast-saved-visible"]').hidden);
  check('toast shows with message', (await page.locator('.tg-toast__message').first().textContent()) === 'Profile saved');
  await page.waitForTimeout(3500);
  check('toast auto-dismisses after timeout', await toastSaved.isHidden());

  await page.locator('button[data-tg-arg="Something went wrong"]').click();
  await page.waitForFunction(() => !document.querySelector('[data-tg-attr-hidden="!toast-error-visible"]').hidden);
  check('second toast instance works independently', await toastError.isVisible());

  check(
    'WASM client requested only after first interaction',
    requests.filter((url) => url.includes('/static/ui_demo_app')).length >= 2,
  );

  await page.screenshot({ path: '/tmp/taanga-ui-demo.png', fullPage: true });
  console.log('Screenshot saved to /tmp/taanga-ui-demo.png');

  await browser.close();

  if (failures.length > 0) {
    console.log(`RESULT: ${failures.length} failure(s): ${failures.join('; ')}`);
    process.exit(1);
  }
  console.log('RESULT: all checks passed');
})();
