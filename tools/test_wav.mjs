import fs from 'node:fs';
import assert from 'node:assert/strict';
import {stripTypeScriptTypes} from 'node:module';
const {readWav16k}=await import('data:text/javascript;base64,'+Buffer.from(stripTypeScriptTypes(fs.readFileSync('entry/src/main/ets/core/Wav.ets','utf8'))).toString('base64'));
function wave(){const b=new ArrayBuffer(64044),v=new DataView(b);v.setUint32(0,0x52494646);v.setUint32(4,b.byteLength-8,true);v.setUint32(8,0x57415645);v.setUint32(12,0x666d7420);v.setUint32(16,16,true);v.setUint16(20,1,true);v.setUint16(22,1,true);v.setUint32(24,16000,true);v.setUint32(28,32000,true);v.setUint16(32,2,true);v.setUint16(34,16,true);v.setUint32(36,0x64617461);v.setUint32(40,64000,true);v.setInt16(44,-14723,true);v.setInt16(64042,18321,true);return b}
const good=wave();let p=readWav16k(good);assert.equal(p.length,32000);assert.equal(p[0],-14723);assert.equal(p[31999],18321);
const alterations=[[0,0,4],[4,999999,4],[20,3,2],[22,2,2],[24,48000,4],[34,8,2],[40,63999,4],[40,999999,4]];
for(const [at,value,len] of alterations){const b=wave(),v=new DataView(b);if(len===4)v.setUint32(at,value,true);else v.setUint16(at,value,true);assert.throws(()=>readWav16k(b));}
assert.throws(()=>readWav16k(good.slice(0,70)));
console.log('PASS 10 WAV parser cases (1 positive, 9 rejection)');
