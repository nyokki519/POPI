import Foundation
var failures=0,checks=0
func check(_ name:String,_ value:Bool) {checks += 1;if !value {failures += 1};print("\(value ? "PASS":"FAIL") \(name)")}
func line(_ text:String,_ x:Double,_ y:Double,_ width:Double=0.3)->OCRLine {OCRLine(text:text,confidence:0.9,x:x,y:y,width:width,height:0.025)}
func image(_ avatar:Bool=true,_ color:(UInt8,UInt8,UInt8)=(210,20,160),square:Bool=false)->LayoutRaster {
 let w=320,h=560;var bytes=Array(repeating:UInt8(0),count:w*h*4)
 for y in 0..<h {for x in 0..<w {
  var c:(UInt8,UInt8,UInt8)=(25,95,120)
  if x>=51,x<240,y>=235,y<300 {c=color}
  let dx=x-29,dy=y-221
  if avatar,(square ? abs(dx)<14 && abs(dy)<14:dx*dx+dy*dy<196) {c=(UInt8(120+(x%3)*40),160,220)}
  let p=(y*w+x)*4;bytes[p]=c.0;bytes[p+1]=c.1;bytes[p+2]=c.2;bytes[p+3]=255
 }}
 return LayoutRaster(width:w,height:h,rgba:bytes)
}
let analyzer=ChatLayoutAnalyzer()
let words=[line("太郎",0.16,0.37,0.20),line("こんばんは〜",0.16,0.44,0.45)]
for c:(UInt8,UInt8,UInt8) in [(210,20,160),(10,140,240),(0,0,0),(25,95,120)] {
 let result=analyzer.structuralMessages(in:image(true,c),lines:words)
 check("body extracted independently of bubble color \(c)",result.map{$0.text}==["こんばんは〜"])
}
check("square photo avatar accepted",analyzer.structuralMessages(in:image(true,square:true),lines:words).count==1)
check("bubble and username without image excluded",analyzer.structuralMessages(in:image(false),lines:words).isEmpty)
check("avatar-backed body survives missing username",analyzer.structuralMessages(in:image(),lines:[words[1]]).map{$0.text}==["こんばんは〜"])
check("missing-name square photo body retained",analyzer.structuralMessages(in:image(true,square:true),lines:[words[1]]).map{$0.text}==["こんばんは〜"])
check("username without body excluded",analyzer.structuralMessages(in:image(),lines:[words[0]]).isEmpty)
check("right seat texts excluded",analyzer.structuralMessages(in:image(),lines:[line("太郎",0.84,0.37),line("こんにちは",0.84,0.44)]).isEmpty)
check("input text excluded",analyzer.structuralMessages(in:image(),lines:words+[line("メッセージを送信",0.16,0.94)]).map{$0.text}==["こんばんは〜"])
let multi=words+[line("また来ます",0.16,0.475,0.3)]
check("multiline body joined without username",analyzer.structuralMessages(in:image(),lines:multi).first?.text=="こんばんは〜 また来ます")
// A real-looking name/image pair above a keyboard must not bless key text.
for tone:UInt8 in [55,250] {
 var keyboard=image();let w=keyboard.width,h=keyboard.height
 var bytes=keyboard.rgba
 func pixel(_ x:Int,_ y:Int,_ r:UInt8,_ g:UInt8,_ b:UInt8) {let p=(y*w+x)*4;bytes[p]=r;bytes[p+1]=g;bytes[p+2]=b}
 for y in 308..<336 {for x in 15..<43 {pixel(x,y,220,170,200)}}
 for row in 0..<3 {for col in 0..<9 {
  let x=Int((0.02+Double(col)*0.108)*Double(w)),y=Int((0.60+Double(row)*0.09)*Double(h))
  for dy in 0..<36 {for dx in 0..<27 {pixel(x+dx,y+dy,tone,tone,tone)}}
 }}
 keyboard=LayoutRaster(width:w,height:h,rgba:bytes)
 check("structural keyboard exclusion tone \(tone)",analyzer.structuralMessages(in:keyboard,lines:[line("太郎",0.16,0.55),line("あいうえお",0.16,0.64)]).isEmpty)
 let recallKeyboard=analyzer.readingLines(in:keyboard,lines:words+[line("あいうえお",0.16,0.64)])
 check("recall excludes keyboard while keeping chat \(tone)",recallKeyboard.map{$0.text}==words.map{$0.text})

}
check("missing-name multiline body stays one message",analyzer.structuralMessages(in:image(),lines:[words[1],line("また来ます",0.16,0.475)]).first?.text=="こんばんは〜 また来ます")
check("wide body retained",analyzer.structuralMessages(in:image(),lines:[words[0],line("幅の広いコメント",0.16,0.44,0.65)]).count==1)
check("own application controls excluded",analyzer.structuralMessages(in:image(),lines:[words[0],line("おしゃべりを、聞こう。",0.16,0.44),line("画面配信をはじめる",0.16,0.475)]).isEmpty)
let broad=analyzer.readingLines(in:image(false),lines:words)
check("recall selection does not require avatar or bubble",broad.map{$0.text}==["太郎","こんばんは〜"])
check("recall selection retains announcements",analyzer.readingLines(in:image(false),lines:[line("公式のお知らせ",0.04,0.3)]).count==1)
check("recall selection excludes fixed edge controls",analyzer.readingLines(in:image(false),lines:[line("上部ボタン",0.2,0.05),line("メッセージを送信",0.1,0.94),line("座席",0.84,0.4)]).isEmpty)
check("recall selection keeps wide body crossing right side",analyzer.readingLines(in:image(false),lines:[line("幅広いコメント",0.12,0.45,0.84)]).count==1)
let softBody=OCRLine(text:"本文",confidence:0.25,x:0.18,y:0.45,width:0.3,height:0.03)
check("recall selection keeps lower confidence body",analyzer.readingLines(in:image(false),lines:[softBody]).count==1)
var kana=image(false)
var kanaBytes=kana.rgba
for row in 0..<3 {for col in 0..<3 {
 let x=Int((0.05+Double(col)*0.31)*320),y=Int((0.60+Double(row)*0.09)*560)
 for dy in 0..<36 {for dx in 0..<80 {let i=((y+dy)*320+x+dx)*4;kanaBytes[i]=245;kanaBytes[i+1]=245;kanaBytes[i+2]=245}}
}}
kana=LayoutRaster(width:320,height:560,rgba:kanaBytes)
check("recall excludes three-column kana keyboard",analyzer.readingLines(in:kana,lines:words+[line("あかさ",0.16,0.64)]).map{$0.text}==words.map{$0.text})
let uncertain=OCRLine(text:"自信度だけでは落とさない",confidence:0.05,x:0.2,y:0.5,width:0.5,height:0.03)
check("recall region has no confidence rejection",analyzer.readingLines(in:image(false),lines:[uncertain]).count==1)
for color:(UInt8,UInt8,UInt8) in [(250,250,250),(55,55,55),(210,20,160)] {
 check("balanced bubble body without avatar \(color)",analyzer.balancedMessages(in:image(false,color),lines:words).map{$0.text}==["こんばんは〜"])
}
check("balanced no surface does not read names or background text",analyzer.balancedMessages(in:image(false,(25,95,120)),lines:words).isEmpty)
check("balanced multiline body grouped",analyzer.balancedMessages(in:image(false,(250,250,250)),lines:multi).map{$0.text}==["こんばんは〜 また来ます"])
check("balanced kana keys excluded",analyzer.balancedMessages(in:kana,lines:words+[line("あかさ",0.16,0.64)]).map{$0.text}==["こんばんは〜"])

func adaptiveRoom(filled:Bool=true,secondAvatar:Bool=false,keyboard:Bool=false)->LayoutRaster {
    let width=108,height=192
    var bytes=[UInt8](repeating:255,count:width*height*4)
    for y in 0..<height {
        for x in 0..<width {
            var color:(UInt8,UInt8,UInt8)=(15,32,48)
            if filled && x>=17 && x<64 && y>=107 && y<121 {color=(236,234,250)}
            if keyboard && y>=105 && y<156 && (y-105)%17<12 && x>=5 && x<101 && (x-5)%33<27 {
                color=(234,234,234)
            }
            for centerY in (secondAvatar ? [80,122]:[80]) {
                let dx=x-10,dy=y-centerY
                if dx*dx+dy*dy<=25 {color=dx<0 ? (195,225,247):(248,145,210)}
            }
            let index=(y*width+x)*4
            bytes[index]=color.0
            bytes[index+1]=color.1
            bytes[index+2]=color.2
        }
    }
    return LayoutRaster(width:width,height:height,rgba:bytes)
}
let transparent=[line("表示名",0.16,0.41,0.16),line("透過の本文",0.16,0.454),line("続きの本文",0.16,0.481),line("座席表示",0.80,0.454,0.11)]
let filledBody=line("色つきの本文",0.18,0.59)
let mixed=adaptiveRoom()
check("adaptive recovers transparent multiline body and keeps filled row",
      analyzer.adaptiveMessages(in:mixed,lines:transparent+[filledBody]).map(\.text)==["透過の本文 続きの本文","色つきの本文"])
check("isolated avatar alone does not trigger OCR",analyzer.adaptiveRegions(in:adaptiveRoom(filled:false)).isEmpty)
let repeated=adaptiveRoom(filled:false,secondAvatar:true)
check("two aligned avatars admit transparent rows without filled surfaces",
      analyzer.adaptiveMessages(in:repeated,lines:transparent+[line("別の本文",0.16,0.67)]).map(\.text)==["透過の本文 続きの本文","別の本文"])
check("an avatar beneath a detected keyboard is excluded",
      analyzer.adaptiveRegions(in:adaptiveRoom(filled:false,secondAvatar:true,keyboard:true)).isEmpty)
let boundaryLine=line("横にはみ出した案内",0.035,0.59,0.30)
check("center alone cannot admit a line outside its surface",
      analyzer.adaptiveMessages(in:mixed,lines:[boundaryLine,filledBody]).map(\.text)==["色つきの本文"])
let overlapping=[ChatRegion(x:0.15,y:0.55,width:0.5,height:0.1,isAvatarFallback:true),ChatRegion(x:0.15,y:0.55,width:0.5,height:0.1)]
check("overlapping regions do not duplicate one OCR observation",
      analyzer.adaptiveMessages(in:mixed,lines:[line("一度だけ",0.16,0.57)],regions:overlapping).map(\.text)==["一度だけ"])
check("reader overlay is suppressed when both exact labels appear",
      analyzer.adaptiveMessages(in:mixed,lines:[line("画面配信をはじめる",0.18,0.575),line("読まれないときの確認",0.18,0.601)]).isEmpty)
check("a single reader label remains eligible as a genuine comment",
      analyzer.adaptiveMessages(in:mixed,lines:[line("画面配信をはじめる",0.18,0.575)]).map(\.text)==["画面配信をはじめる"])
print("RESULT \(checks-failures)/\(checks) passed");exit(failures==0 ? 0:1)
