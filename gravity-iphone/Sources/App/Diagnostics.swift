import UIKit
import PhotosUI
import CoreImage
import AVFoundation

/// Selected photos stay on-device and are never written to disk or logs.
final class DiagnosticsViewController:UIViewController,PHPickerViewControllerDelegate,AVSpeechSynthesizerDelegate {
    private let status=UILabel()
    private let audioStatus=UILabel()
    private let preview=UIImageView()
    private let body=UITextView()
    private let speech=AVSpeechSynthesizer()
    private let worker=DispatchQueue(label:"GravityReader.photo-check",qos:.userInitiated)
    private var generation=SessionGeneration()
    private var activeUtterance:AVSpeechUtterance?
    private lazy var readButton=button("認識した文字を試し読み",#selector(readBody))
    private var backgroundObserver:NSObjectProtocol?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        speech.delegate=self

        let scroll=UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints=false
        view.addSubview(scroll)
        let stack=UIStackView()
        stack.axis = .vertical
        stack.spacing=10
        stack.translatesAutoresizingMaskIntoConstraints=false
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),
            scroll.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo:scroll.contentLayoutGuide.leadingAnchor,constant:18),
            stack.trailingAnchor.constraint(equalTo:scroll.contentLayoutGuide.trailingAnchor,constant:-18),
            stack.topAnchor.constraint(equalTo:scroll.contentLayoutGuide.topAnchor,constant:12),
            stack.bottomAnchor.constraint(equalTo:scroll.contentLayoutGuide.bottomAnchor,constant:-16),
            stack.widthAnchor.constraint(equalTo:scroll.frameLayoutGuide.widthAnchor,constant:-36)
        ])
        backgroundObserver=NotificationCenter.default.addObserver(forName:UIApplication.didEnterBackgroundNotification,object:nil,queue:.main) { [weak self] _ in
            guard let self=self else {return}
            _ = self.generation.next()
            self.stopSpeech()
            self.clearResult()
            self.audioStatus.text=nil
            self.audioStatus.isHidden=true
            self.status.text="画像を解放しました。再確認する場合は画像を選び直してください。"
        }

        let title=UILabel()
        title.text="読み上げの確認"
        title.numberOfLines=0
        title.font = .preferredFont(forTextStyle:.title2)
        title.adjustsFontForContentSizeCategory=true
        title.accessibilityTraits.insert(.header)
        let instructions=UILabel()
        instructions.text="画面配信を停止してから、音声と文字認識を確認できます。"
        for label in [instructions,status,audioStatus] {
            label.numberOfLines=0
            label.font = .preferredFont(forTextStyle:.body)
            label.adjustsFontForContentSizeCategory=true
        }
        status.text="GRAVITYのルーム画像を選ぶと、配信と同じ認識処理を試せます。"
        audioStatus.isHidden=true
        preview.contentMode = .scaleAspectFit
        let previewHeight=preview.heightAnchor.constraint(equalToConstant:180)
        previewHeight.priority = .defaultHigh
        previewHeight.isActive=true
        body.isEditable=false
        body.isScrollEnabled=false
        body.font = .preferredFont(forTextStyle:.body)
        body.adjustsFontForContentSizeCategory=true
        body.backgroundColor = .secondarySystemBackground
        body.accessibilityLabel="認識した文字"

        let closeButton=button("閉じる",#selector(close))
        closeButton.setContentCompressionResistancePriority(.required,for:.horizontal)
        let header=UIStackView(arrangedSubviews:[title,closeButton])
        header.alignment = .center
        header.spacing=8
        stack.addArrangedSubview(header)
        stack.addArrangedSubview(instructions)
        stack.addArrangedSubview(button("音声だけテスト",#selector(testAudio)))
        stack.addArrangedSubview(audioStatus)
        stack.addArrangedSubview(button("スクリーンショットを選ぶ",#selector(selectPhoto)))
        stack.addArrangedSubview(status)
        stack.addArrangedSubview(readButton)
        stack.addArrangedSubview(preview)
        stack.addArrangedSubview(body)
        clearResult()
    }

    private func button(_ title:String,_ action:Selector)->UIButton {
        let button=UIButton(type:.system)
        var configuration=UIButton.Configuration.tinted()
        configuration.title=title
        configuration.titleLineBreakMode = .byWordWrapping
        button.configuration=configuration
        button.heightAnchor.constraint(greaterThanOrEqualToConstant:44).isActive=true
        button.addTarget(self,action:action,for:.touchUpInside)
        return button
    }

    private func clearResult() {
        preview.image=nil
        preview.isHidden=true
        body.text=""
        body.isHidden=true
        readButton.isEnabled=false
    }

    @objc private func selectPhoto() {
        stopSpeech()
        audioStatus.isHidden=true
        var configuration=PHPickerConfiguration();configuration.filter = .images;configuration.selectionLimit=1
        let picker=PHPickerViewController(configuration:configuration);picker.delegate=self;present(picker,animated:true)
    }
    func picker(_ picker:PHPickerViewController,didFinishPicking results:[PHPickerResult]) {
        picker.dismiss(animated:true)
        guard let provider=results.first?.itemProvider,provider.canLoadObject(ofClass:UIImage.self) else {return}
        let token=generation.next()
        clearResult()
        status.text="画像を読み取り中…"
        provider.loadObject(ofClass:UIImage.self) { [weak self] object,error in
            guard let image=object as? UIImage,error==nil else {
                DispatchQueue.main.async { [weak self] in
                    guard let self=self,self.generation.isCurrent(token) else {return}
                    self.status.text="画像を開けませんでした。別の画像でお試しください。"
                };return
            }
            self?.analyze(image,token:token)
        }
    }
    private func analyze(_ image:UIImage,token:Int) {
        worker.async { [weak self] in
            autoreleasepool {
                do {
                    // Rendering applies UIImage orientation and bounds photo memory.
                    let scale=min(1,1800/max(image.size.width,image.size.height))
                    let size=CGSize(width:image.size.width*scale,height:image.size.height*scale)
                    let format=UIGraphicsImageRendererFormat();format.scale=1;format.opaque=true
                    let photo=UIGraphicsImageRenderer(size:size,format:format).image { _ in image.draw(in:CGRect(origin:.zero,size:size)) }
                    guard let cg=photo.cgImage else {throw NSError(domain:"GravityReader",code:1)}
                    let processor=ChatFrameProcessor();let source=CIImage(cgImage:cg)
                    var result=try processor.process(source,orientation:.up)
                    for _ in 0..<5 where result.messages==nil {result=try processor.process(source,orientation:.up)}
                    let rows=result.messages ?? []
                    let recognized=rows.map{$0.text}.joined(separator:"\n\n")
                    // Mark recognized body bounds; unrecognized candidates remain unmarked.
                    let annotated=UIGraphicsImageRenderer(size:size,format:format).image { context in
                        photo.draw(at:.zero);context.cgContext.setStrokeColor(UIColor.systemGreen.cgColor);context.cgContext.setLineWidth(3)
                        for row in rows {
                            context.cgContext.stroke(CGRect(x:row.x*size.width,y:row.y*size.height,width:row.width*size.width,height:row.height*size.height))
                        }
                    }
                    let candidates=result.candidates
                    let textRows=result.textRows
                    DispatchQueue.main.async { [weak self] in
                        guard let self=self,self.generation.isCurrent(token),self.viewIfLoaded?.window != nil else {return}
                        self.preview.image=annotated
                        self.preview.isHidden=false
                        self.body.text=recognized
                        self.body.isHidden=recognized.isEmpty
                        self.readButton.isEnabled = !recognized.isEmpty
                        if candidates==0 {
                            self.status.text="コメント候補が見つかりませんでした。吹き出しや発言者のアイコンも写った画像でお試しください。"
                        } else if rows.isEmpty {
                            self.status.text=textRows==0
                                ? "コメント候補を検出しましたが、文字を認識できませんでした。"
                                : "文字を\(textRows)行認識しましたが、読み上げ対象のコメントは見つかりませんでした。"
                        } else {
                            self.status.text="読み上げ対象は\(rows.count)件です。緑枠がコメントとして認識した範囲です。"
                        }
                    }
                } catch {
                    DispatchQueue.main.async { [weak self] in
                        guard let self=self,self.generation.isCurrent(token) else {return}
                        self.status.text="文字認識に失敗しました。画像を選び直してください。"
                    }
                }
            }
        }
    }
    @objc private func testAudio() {speak("読み上げの音声テストです。")}
    @objc private func readBody() {
        guard let text=body.text,!text.isEmpty else {return}
        speak(String(text.prefix(1000)))
    }

    private func speak(_ value:String) {
        stopSpeech()
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback,options:[.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            let utterance=AVSpeechUtterance(string:value)
            utterance.voice=AVSpeechSynthesisVoice(language:"ja-JP")
            activeUtterance=utterance
            speech.speak(utterance)
            audioStatus.text="音が聞こえるか確認してください。"
        } catch {
            audioStatus.text="音声を開始できませんでした。画面配信が止まっているか確認してください。"
        }
        audioStatus.isHidden=false
    }

    private func stopSpeech() {
        guard activeUtterance != nil else {return}
        activeUtterance=nil
        speech.stopSpeaking(at:.immediate)
        try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation)
    }

    func speechSynthesizer(_ synthesizer:AVSpeechSynthesizer,didFinish utterance:AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    func speechSynthesizer(_ synthesizer:AVSpeechSynthesizer,didCancel utterance:AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    private func finishSpeech(_ utterance:AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self=self,self.activeUtterance===utterance else {return}
            self.activeUtterance=nil
            try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation)
        }
    }

    @objc private func close() {
        _ = generation.next()
        stopSpeech()
        dismiss(animated:true)
    }

    deinit {if let observer=backgroundObserver {NotificationCenter.default.removeObserver(observer)}}

    override func viewDidDisappear(_ animated:Bool) {
        super.viewDidDisappear(animated)
        if presentingViewController==nil {
            _ = generation.next()
            stopSpeech()
            clearResult()
        }
    }
}
