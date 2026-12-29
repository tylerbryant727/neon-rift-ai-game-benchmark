// Startup validation of an exported Godot game, not a device or full gameplay test.
const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');
(async () => {
  const out = process.argv[2];
  if (!out) throw new Error('Output folder required');
  fs.mkdirSync(out, {recursive:true});
  const errors = [];
  const loaded = new Set();
  const browser = await chromium.launch({headless:true,args:[
    '--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader'
  ]});
  try {
    const page = await browser.newPage({viewport:{width:960,height:540}});
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', msg => { console.log(msg.type()+': '+msg.text()); if(msg.type()==='error') errors.push(msg.text()); });
    page.on('response', response => {
      const file = new URL(response.url()).pathname.split('/').pop();
      if (response.ok()) loaded.add(file);
      else if (response.status()>=400 && ['index.js','index.wasm','index.pck'].includes(file))
        errors.push(response.status()+' '+file);
    });
    await page.goto('http://127.0.0.1:8000/index.html', {waitUntil:'domcontentloaded',timeout:60000});
    // Godot's standard shell hides the #status overlay only after successful startup.
    await page.waitForFunction(() => {
      const status = document.getElementById('status');
      const canvas = document.querySelector('canvas');
      return (!status || getComputedStyle(status).display==='none') && canvas && canvas.width>0 && canvas.height>0;
    }, null, {timeout:60000});
    await page.locator('canvas').click({position:{x:480,y:270}});
    await page.waitForTimeout(500);
    await page.screenshot({path:path.join(out,'01-browser-start.png')});
    await page.keyboard.down('ArrowRight');
    await page.waitForTimeout(600);
    await page.keyboard.up('ArrowRight');
    await page.screenshot({path:path.join(out,'02-browser-after-key.png')});
    for (const file of ['index.js','index.wasm','index.pck']) {
      if (!loaded.has(file)) errors.push('Required successful request absent: '+file);
    }
    if (errors.length) throw new Error(errors.join('\n'));
    console.log('BROWSER_STARTUP_COMPLETE');
  } finally {
    await browser.close();
    fs.writeFileSync(path.join(out,'browser-report.json'),JSON.stringify({loaded:[...loaded],errors},null,2));
  }
})().catch(err=>{console.error(err);process.exitCode=1;});
