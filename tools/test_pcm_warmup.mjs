import fs from 'node:fs';import assert from 'node:assert/strict';import {stripTypeScriptTypes} from 'node:module';
const {PcmWindow}=await import('data:text/javascript;base64,'+Buffer.from(stripTypeScriptTypes(fs.readFileSync('entry/src/main/ets/core/PcmWindow.ets','utf8'))).toString('base64'));
const source=Int16Array.from({length:160321},(_,i)=>(i*313+17)%65536-32768);
let tests=0;
for(const stride of [1,127,320,999,4000,15999,16000,16791,24000,40000,47999,64000,100001]){
 const ring=new PcmWindow(64000,16000,40000);let previous=0;
 for(let at=0;at<source.length;){
  const end=Math.min(at+stride,source.length),result=ring.push(source.subarray(at,end));
  const boundary=end>=64000?64000+16000*Math.floor((end-64000)/16000):end>=40000?40000:0;
  if(boundary>previous){
   assert.deepEqual(result,source.slice(Math.max(0,boundary-64000),boundary));
   assert.equal(ring.lastWasEarly(),boundary===40000);
   previous=boundary;
  }else assert.equal(result,undefined);
  at=end;
 }
 assert.deepEqual(ring.finish(),source.slice(-64000));assert.equal(ring.lastWasEarly(),false);
 assert.equal(ring.finish(),undefined);tests++;
}
const ring=new PcmWindow(64000,16000,40000);
assert.equal(ring.push(source.subarray(0,39999)),undefined);
assert.deepEqual(ring.push(source.subarray(39999,40000)),source.slice(0,40000));
assert(ring.lastWasEarly());assert.equal(ring.finish(),undefined);
ring.reset();assert.equal(ring.lastWasEarly(),false);
ring.push(source.subarray(10000,42001));assert.deepEqual(ring.finish(),source.slice(10000,42001));assert(!ring.lastWasEarly());tests++;
ring.reset();
assert.deepEqual(ring.push(source.subarray(0,64000)),source.slice(0,64000));assert(!ring.lastWasEarly());tests++;
assert.throws(()=>new PcmWindow(64000,16000,64001));assert.throws(()=>new PcmWindow(64000,16000,0));tests++;
// Run the live/replay factory with the same uneven and oversized input.
for(const stride of [127,4000,16791,47999,100001]){
 const clock=PcmWindow.recognition();let previous=0;
 for(let at=0;at<source.length;){
  const end=Math.min(at+stride,source.length),result=clock.push(source.subarray(at,end));
  const boundary=end<32000?0:32000+8000*Math.floor((end-32000)/8000);
  if(boundary>previous){
   assert.deepEqual(result,source.slice(Math.max(0,boundary-64000),boundary));
   assert.equal(clock.lastWasEarly(),boundary<64000);
   assert.equal(clock.lastEndSample(),boundary);
   assert.equal(clock.samplesSinceQuery(),end-boundary);
   previous=boundary;
  }else assert.equal(result,undefined);
  at=end;
 }
 assert.deepEqual(clock.finish(),source.slice(-64000));
 assert.equal(clock.lastEndSample(),source.length);
 assert.equal(clock.samplesSinceQuery(),0);
 assert.equal(clock.finish(),undefined);
 clock.reset();assert.equal(clock.lastEndSample(),0);assert.equal(clock.samplesSinceQuery(),0);tests++;
}
const tail=PcmWindow.recognition();
assert.deepEqual(tail.push(source.subarray(0,32007)),source.slice(0,32000));
assert.equal(tail.samplesSinceQuery(),7);
assert.deepEqual(tail.finish(),source.slice(0,32007));
assert.equal(tail.lastEndSample(),32007);tests++;
console.log('PASS '+tests+' warm-start window cases: exact 2/2.5/3/3.5/4s clock, 500ms hops, coalescing, callback overshoot, final tail and reset.');
