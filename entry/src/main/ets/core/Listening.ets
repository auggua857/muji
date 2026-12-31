import { audio } from '@kit.AudioKit'
import { abilityAccessCtrl, common } from '@kit.AbilityKit'
import systemDateTime from '@ohos.systemDateTime'
import { PcmWindow, SessionEpoch } from './PcmWindow'

export class Listening {
  private capturer: audio.AudioCapturer | undefined = undefined
  private window: PcmWindow = PcmWindow.recognition()
  private active:boolean=false
  private epoch:SessionEpoch=new SessionEpoch()
  private callback: (data: Int16Array, early:boolean, capturedAt:number) => void
  constructor(callback: (data: Int16Array, early:boolean, capturedAt:number) => void) { this.callback = callback }
  private async close(c:audio.AudioCapturer):Promise<void>{
    try{c.off('readData')}catch(e){}
    try{await c.stop()}catch(e){}
    try{await c.release()}catch(e){}
  }
  async start(context: common.UIAbilityContext): Promise<boolean> {
    if(this.capturer!==undefined)await this.stop()
    const token=this.epoch.begin()
    const permission=await abilityAccessCtrl.createAtManager().requestPermissionsFromUser(context,['ohos.permission.MICROPHONE'])
    if(permission.authResults[0]!==0||!this.epoch.valid(token))return false
    this.window.reset()
    const options: audio.AudioCapturerOptions = {
      streamInfo: { samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000, channels: audio.AudioChannel.CHANNEL_1,
        sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE, encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW },
      capturerInfo: { source: audio.SourceType.SOURCE_TYPE_MIC, capturerFlags: 0 }
    }
    const capturer=await audio.createAudioCapturer(options)
    if(!this.epoch.valid(token)){await this.close(capturer);return false}
    try{
      capturer.on('readData',(data:ArrayBuffer)=>{
        if(!this.active||!this.epoch.valid(token)||data.byteLength%2!==0)return
        const receivedAt=systemDateTime.getUptime(systemDateTime.TimeType.ACTIVE)
        const query=this.window.push(new Int16Array(data))
        if(query!==undefined){
          // The query may end before the last sample in this callback.
          const capturedAt=Math.max(0,receivedAt-this.window.samplesSinceQuery()/16)
          this.callback(query,this.window.lastWasEarly(),capturedAt)
        }
      })
      await capturer.start()
      if(!this.epoch.valid(token)){await this.close(capturer);return false}
      this.capturer=capturer;this.active=true
      return true
    }catch(e){await this.close(capturer);if(!this.epoch.valid(token))return false;throw new Error('无法启动麦克风')}
  }
  async stop():Promise<void>{
    this.epoch.cancel();this.active=false;this.window.reset()
    const c=this.capturer;this.capturer=undefined
    if(c!==undefined)await this.close(c)
  }
}
