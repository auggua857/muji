import fs from 'node:fs';
import assert from 'node:assert/strict';
import {stripTypeScriptTypes} from 'node:module';
const {PcmWindow,SessionEpoch}=await import('data:text/javascript;base64,'+Buffer.from(stripTypeScriptTypes(fs.readFileSync('entry/src/main/ets/core/PcmWindow.ets','utf8'))).toString('base64'));
let cases=0;
const source=Int16Array.from({length:160321},(_,i)=>(i*313+17)%65536-32768);
for(const stride of [1,127,320,999,4000,15999,16000,16791,64000,100001]){
  const ring=new PcmWindow();let previous=0;
  for(let at=0;at<source.length;){
    const end=Math.min(at+stride,source.length);
    const result=ring.push(source.subarray(at,end));
    const boundary=end>=64000?64000+16000*Math.floor((end-64000)/16000):0;
    if(boundary>previous){assert.deepEqual(result,source.slice(boundary-64000,boundary));previous=boundary}
    else assert.equal(result,undefined);
    at=end;
  }
  assert.deepEqual(ring.finish(),source.slice(-64000));assert.equal(ring.finish(),undefined);cases++;
}
const ring=new PcmWindow();
assert.equal(ring.push(source.subarray(0,63999)),undefined);
assert.deepEqual(ring.push(source.subarray(63999,64000)),source.slice(0,64000));
assert.equal(ring.finish(),undefined);cases++;
ring.reset();assert.equal(ring.push(source.subarray(70000,101999)),undefined);assert.equal(ring.finish(),undefined);
ring.push(source.subarray(101999,102000));assert.deepEqual(ring.finish(),source.slice(70000,102000));cases++;
ring.reset();ring.push(source.subarray(1,64001));ring.reset();assert.equal(ring.push(source.subarray(100000,115999)),undefined);assert.equal(ring.finish(),undefined);cases++;
const epoch=new SessionEpoch();const a=epoch.begin();assert(epoch.valid(a));epoch.cancel();assert(!epoch.valid(a));const b=epoch.begin();assert(epoch.valid(b));assert(!epoch.valid(a));cases++;
assert.throws(()=>new PcmWindow(0,1));assert.throws(()=>new PcmWindow(32,0));cases++;
console.log('PASS '+cases+' cases: uneven PCM chunks, exact 4s/1s sample clock, overload coalescing, final partial window, reset and stale session cancellation');
