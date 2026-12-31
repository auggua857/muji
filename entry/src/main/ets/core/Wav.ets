// Read short local PCM test files. No file is retained or uploaded.
export function readWav16k(buffer: ArrayBuffer): Int16Array {
  const v = new DataView(buffer)
  if (v.byteLength < 44 || v.getUint32(0,false) !== 0x52494646 || v.getUint32(8,false) !== 0x57415645) throw new Error('不是 WAV')
  const end = v.getUint32(4,true)+8
  if (end > v.byteLength || end < 44) throw new Error('WAV 长度错误')
  let rate=0,channels=0,bits=0,format=0,block=0,data=-1,size=0
  for (let at=12;at+8<=end;) {
    const id=v.getUint32(at,false),length=v.getUint32(at+4,true),start=at+8
    if (length>end-start) throw new Error('WAV 块长度错误')
    if (id===0x666d7420 && length>=16) {
      format=v.getUint16(start,true); channels=v.getUint16(start+2,true); rate=v.getUint32(start+4,true)
      block=v.getUint16(start+12,true); bits=v.getUint16(start+14,true)
    } else if (id===0x64617461 && data<0) { data=start; size=length }
    at=start+length+(length%2)
  }
  if(format!==1||rate!==16000||bits!==16||channels!==1||block!==2||data<0||size%2!==0||size<64000||size>1920000)
    throw new Error('需要 2–60 秒、16kHz 单声道 16位 PCM WAV')
  const pcm=new Int16Array(size/2)
  for(let i=0;i<pcm.length;i++)pcm[i]=v.getInt16(data+i*2,true)
  return pcm
}
