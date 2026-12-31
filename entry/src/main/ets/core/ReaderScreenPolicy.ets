import { window } from '@kit.ArkUI'
import { hilog } from '@kit.PerformanceAnalysisKit'

/**
 * Window-scoped reading policy. The window stays awake only while the visible,
 * foreground reader actively listens. It never changes the system timeout or
 * requests a device-wide running lock. Operations are serialized; late start
 * completions cannot override a later hide, pause or stop.
 */
export class ReaderScreenPolicy {
  private target:window.Window|undefined=undefined
  private foreground:boolean=false
  private visible:boolean=false
  private listening:boolean=false
  private serial:Promise<void>=Promise.resolve()
  private lastValue:boolean|undefined=undefined

  private wanted():boolean {
    return this.foreground&&this.visible&&this.listening
  }
  bind(w:window.Window):void {
    const old=this.target
    if(old!==undefined&&old!==w)this.releaseWindow(old)
    this.target=w
    this.lastValue=undefined
    this.apply()
  }
  setForeground(on:boolean):void {
    this.foreground=on
    if(!on)this.listening=false
    this.apply()
  }
  setVisible(on:boolean):void {
    this.visible=on
    if(!on)this.listening=false
    this.apply()
  }
  setListening(on:boolean):void {
    this.listening=on
    this.apply()
  }
  unbind():void {
    const old=this.target
    this.target=undefined;this.listening=false;this.visible=false;this.foreground=false;this.lastValue=undefined
    AppStorage.setOrCreate('coast_screen_awake',false)
    if(old!==undefined)this.releaseWindow(old)
  }
  private releaseWindow(w:window.Window):void {
    this.serial=this.serial.then(async ()=>{
      try{await w.setWindowKeepScreenOn(false)}
      catch(e){hilog.warn(0xD035,'CoastReader','window release failed')}
    })
  }
  private apply():void {
    const w=this.target
    if(w===undefined)return
    this.serial=this.serial.then(async ()=>{
      if(this.target!==w)return
      const desired=this.wanted()
      if(this.lastValue===desired)return
      try{
        await w.setWindowKeepScreenOn(desired)
        if(this.target===w){
          this.lastValue=desired
          AppStorage.setOrCreate('coast_screen_awake',desired)
          hilog.info(0xD035,'CoastReader','window keep screen on: %{public}s',desired?'true':'false')
        }
      }catch(e){
        this.lastValue=undefined
        AppStorage.setOrCreate('coast_screen_awake',false)
        hilog.warn(0xD035,'CoastReader','window keep screen on request failed')
      }
    }).catch(()=>{})
  }
}
export const readerScreenPolicy:ReaderScreenPolicy=new ReaderScreenPolicy()
