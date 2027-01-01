// Startup and input/HUD validation of the actual exported game, not a full gameplay test.
const { chromium } = require('playwright');
const fs = require('node:fs');
const { PNG } = require('pngjs');
const path = require('node:path');
(async () => {
  const out = process.argv[2];
  if (!out) throw new Error('Output folder required');
  fs.mkdirSync(out, {recursive:true});
  const errors = [];
  const loaded = new Set();
  const checks = [];
  function check(ok, name) {
    if (!ok) throw new Error('Visual input check failed: '+name);
    checks.push(name);
    console.log('PASS: '+name);
  }
  function near(p, color, tolerance=10) {
    return color.every((v,i)=>Math.abs(p[i]-v)<=tolerance);
  }
  function pixel(img,x,y) {
    return [...img.data.subarray((y*img.width+x)*4,(y*img.width+x)*4+3)];
  }
  function playerX(img) {
    let total=0,count=0;
    for(let y=375;y<433;y++) for(let x=0;x<408;x++) {
      if(near(pixel(img,x,y),[56,217,255])) {total+=x;count++;}
    }
    if(count<3) throw new Error('Player accent not detected in approach zone');
    return total/count;
  }
  async function frame(page,name) {
    await page.waitForTimeout(150);
    return PNG.sync.read(await page.screenshot({path:path.join(out,name+'.png')}));
  }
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
    const initial = await frame(page,'01-browser-start');
    await page.keyboard.down('ArrowRight');
    await page.waitForTimeout(600);
    await page.keyboard.up('ArrowRight');
    const afterKey = await frame(page,'02-browser-after-key');
    check(playerX(afterKey)>playerX(initial)+35,'keyboard moves visible player');
    await page.mouse.move(165,490);
    await page.mouse.down();
    await page.waitForTimeout(300);
    await page.mouse.up();
    const afterMouse=await frame(page,'03-browser-after-mouse');
    check(playerX(afterMouse)>playerX(afterKey)+15,'mouse control moves visible player');
    await page.mouse.click(880,30);
    const pause=await frame(page,'04-browser-paused');
    check(near(pixel(pause,318,175),[23,43,60]),'mouse pause renders overlay');
    await page.mouse.click(480,285);
    const resume=await frame(page,'05-browser-resumed');
    check(!near(pixel(resume,318,175),[23,43,60]),'mouse resume hides overlay');
    await page.mouse.click(760,30);
    const close=await frame(page,'06-browser-close-view');
    check(near(pixel(close,715,20),[49,86,108]),'mouse close-view renders active HUD state');
    check(near(pixel(close,400,470),[12,23,34]),'close view keeps lower control strip opaque');
    await page.keyboard.press('c');
    const wide=await frame(page,'07-browser-wide-view');
    check(near(pixel(wide,715,20),[32,57,76]),'keyboard restores wide view');
    await page.mouse.click(880,30);
    await page.mouse.click(480,240);
    const prefs=await frame(page,'08-browser-settings');
    check(near(pixel(prefs,530,264),[56,217,255]),'settings displays full volume');
    await page.mouse.click(380,253);
    await page.mouse.click(480,301);
    const adjusted=await frame(page,'09-browser-audio-adjusted');
    check(near(pixel(adjusted,535,264),[53,70,80]),'volume decrease updates rendered bar');
    check(near(pixel(adjusted,355,287),[49,86,108]),'mute toggles rendered state');
    await page.keyboard.press('Escape');
    const back=await frame(page,'10-browser-settings-back');
    check(near(pixel(back,318,175),[23,43,60]) && !near(pixel(back,355,287),[49,86,108]),'settings returns to paused game');
    // Allow the browser filesystem to synchronize before reloading.
    await page.waitForTimeout(6500);
    await page.reload({waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForFunction(() => {
      const status=document.getElementById('status');
      const canvas=document.querySelector('canvas');
      return (!status || getComputedStyle(status).display==='none') && canvas && canvas.width>0 && canvas.height>0;
    },null,{timeout:60000});
    await page.locator('canvas').click({position:{x:480,y:270}});
    await page.waitForTimeout(300);
    await page.mouse.click(880,30);
    await page.mouse.click(480,240);
    const reloaded=await frame(page,'11-browser-settings-reloaded');
    check(near(pixel(reloaded,535,264),[53,70,80]) && near(pixel(reloaded,355,287),[49,86,108]),'audio preferences survive browser reload');

    // Fresh mobile-emulated browser context; use real Chromium touch events,
    // not synthetic Godot events. A 16:9 viewport scales the original HUD.
    const mobile = await browser.newPage({viewport:{width:800,height:450},hasTouch:true,isMobile:true,deviceScaleFactor:1});
    mobile.on('pageerror', error=>errors.push(error.message));
    mobile.on('console', msg=>{if(msg.type()==='error') errors.push(msg.text());});
    await mobile.goto('http://127.0.0.1:8000/index.html',{waitUntil:'domcontentloaded',timeout:60000});
    await mobile.waitForFunction(()=>{
      const status=document.getElementById('status');
      const canvas=document.querySelector('canvas');
      return (!status || getComputedStyle(status).display==='none') && canvas && canvas.width>0 && canvas.height>0;
    },null,{timeout:60000});
    await mobile.touchscreen.tap(400,225);
    await mobile.waitForTimeout(300);
    const cdp=await mobile.context().newCDPSession(mobile);
    const point=(x,y,id)=>({x:x*800/960,y:y*450/540,id});
    const send=(type,touchPoints)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints});
    const mobilePixel=(img,x,y)=>pixel(img,Math.round(x*800/960),Math.round(y*450/540));
    const base=await frame(mobile,'12-mobile-start');
    check(near(mobilePixel(base,125,470),[32,57,76]),'scaled mobile HUD renders idle controls');
    await send('touchStart',[point(165,490,1),point(775,490,2)]);
    const held=await frame(mobile,'13-mobile-multitouch');
    check(near(mobilePixel(held,125,470),[49,86,108]) && near(mobilePixel(held,735,470),[49,86,108]),'simultaneous touch highlights movement and jump');
    await send('touchCancel',[]);
    const canceled=await frame(mobile,'14-mobile-canceled');
    check(near(mobilePixel(canceled,125,470),[32,57,76]) && near(mobilePixel(canceled,735,470),[32,57,76]),'touch cancellation releases both controls');
    await mobile.touchscreen.tap(880*800/960,30*450/540);
    const mobilePause=await frame(mobile,'15-mobile-pause');
    check(near(mobilePixel(mobilePause,318,175),[23,43,60]),'scaled touch pause opens overlay');
    await mobile.touchscreen.tap(480*800/960,285*450/540);
    const mobileResume=await frame(mobile,'16-mobile-resume');
    check(!near(mobilePixel(mobileResume,318,175),[23,43,60]),'scaled touch resume closes overlay');
    await mobile.close();

    for (const file of ['index.js','index.wasm','index.pck']) {
      if (!loaded.has(file)) errors.push('Required successful request absent: '+file);
    }
    if (errors.length) throw new Error(errors.join('\n'));
    console.log('BROWSER_STARTUP_COMPLETE');
  } finally {
    await browser.close();
    fs.writeFileSync(path.join(out,'browser-report.json'),JSON.stringify({loaded:[...loaded],errors,checks},null,2));
  }
})().catch(err=>{console.error(err);process.exitCode=1;});
