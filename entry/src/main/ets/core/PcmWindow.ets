// A single sample-clock for actual capture and local file replay.
export class SessionEpoch {
  private value: number = 0
  begin(): number { return ++this.value }
  cancel(): void { this.value++ }
  valid(token: number): boolean { return token === this.value }
}
export class PcmWindow {
  private buffer: Int16Array
  private position: number = 0
  private total: number = 0
  private next: number
  private emitted: number = 0
  private hop: number
  private initial: number
  private warmupHop: number
  private early: boolean=false
  static recognition():PcmWindow {return new PcmWindow(64000,8000,32000,8000)}
  constructor(length:number=64000, hop:number=16000,initial:number=length,warmupHop:number=length) {
    if(length<=0||hop<=0||hop>length||initial<=0||initial>length||warmupHop<=0)throw new Error('Invalid PCM window')
    this.buffer=new Int16Array(length);this.hop=hop;this.next=initial;this.initial=initial;this.warmupHop=warmupHop
  }
  lastWasEarly():boolean{return this.early}
  lastEndSample():number{return this.emitted}
  samplesSinceQuery():number{return this.total-this.emitted}
  reset():void {this.position=0;this.total=0;this.emitted=0;this.next=this.initial;this.early=false;this.buffer.fill(0)}
  private snapshot():Int16Array {
    const n=Math.min(this.total,this.buffer.length)
    const out=new Int16Array(n)
    const start=(this.position-n+this.buffer.length)%this.buffer.length
    const first=Math.min(n,this.buffer.length-start)
    out.set(this.buffer.subarray(start,start+first))
    if(first<n)out.set(this.buffer.subarray(0,n-first),first)
    return out
  }
  // At most one (latest complete) query per callback. A very large callback
  // drops intermediate windows rather than queue stale queries, retaining
  // exact sample-aligned boundaries and any trailing samples for the next hop.
  push(samples:Int16Array):Int16Array|undefined {
    let i=0
    let result:Int16Array|undefined=undefined
    while(i<samples.length){
      const count=Math.min(samples.length-i,this.buffer.length-this.position,this.next-this.total)
      this.buffer.set(samples.subarray(i,i+count),this.position)
      this.position=(this.position+count)%this.buffer.length
      this.total+=count;i+=count
      if(this.total===this.next){
        this.emitted=this.total
        const early=this.total<this.buffer.length
        this.next=early?Math.min(this.buffer.length,this.total+this.warmupHop):this.total+this.hop
        if(samples.length-i<this.next-this.total){this.early=early;result=this.snapshot()}
      }
    }
    return result
  }
  // File verification may check a shorter final tail; live capture never calls this.
  finish(minimum:number=32000):Int16Array|undefined {
    if(this.total<minimum||this.emitted===this.total)return undefined
    this.emitted=this.total;this.early=false
    return this.snapshot()
  }
}
