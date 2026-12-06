import UIKit
import ReplayKit

@main final class AppDelegate:UIResponder,UIApplicationDelegate {
    var window:UIWindow?
    func application(_ application:UIApplication,didFinishLaunchingWithOptions options:[UIApplication.LaunchOptionsKey:Any]?)->Bool {
        let window=UIWindow(frame:UIScreen.main.bounds)
        window.rootViewController=ReaderViewController();window.makeKeyAndVisible();self.window=window
        return true
    }
}

final class ReaderViewController:UIViewController {
    private let photograph=UIImageView()
    private let shade=CAGradientLayer()
    private let pink=UIColor(red:0.69,green:0.04,blue:0.31,alpha:1)
    private let ink=UIColor(red:0.19,green:0.06,blue:0.18,alpha:1)
    private var observers:[NSObjectProtocol]=[]
    override var preferredStatusBarStyle:UIStatusBarStyle {.lightContent}

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor=UIColor(red:0.10,green:0.025,blue:0.08,alpha:1)
        photograph.contentMode = .scaleAspectFill;photograph.clipsToBounds=true
        photograph.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(photograph)
        NSLayoutConstraint.activate([photograph.leadingAnchor.constraint(equalTo:view.leadingAnchor),photograph.trailingAnchor.constraint(equalTo:view.trailingAnchor),photograph.topAnchor.constraint(equalTo:view.topAnchor),photograph.bottomAnchor.constraint(equalTo:view.bottomAnchor)])
        loadPhoto()
        shade.colors=[UIColor.black.withAlphaComponent(0.08).cgColor,UIColor(red:0.12,green:0.015,blue:0.08,alpha:0.35).cgColor,UIColor.black.withAlphaComponent(0.8).cgColor]
        shade.locations=[0,0.35,1];photograph.layer.addSublayer(shade)
        let scroll=UIScrollView();scroll.translatesAutoresizingMaskIntoConstraints=false
        scroll.alwaysBounceVertical=true;view.addSubview(scroll)
        let content=UIStackView();content.axis = .vertical;content.spacing=18;content.translatesAutoresizingMaskIntoConstraints=false;scroll.addSubview(content)
        NSLayoutConstraint.activate([scroll.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),scroll.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),scroll.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),scroll.bottomAnchor.constraint(equalTo:view.bottomAnchor),content.leadingAnchor.constraint(equalTo:scroll.contentLayoutGuide.leadingAnchor,constant:22),content.trailingAnchor.constraint(equalTo:scroll.contentLayoutGuide.trailingAnchor,constant:-22),content.topAnchor.constraint(equalTo:scroll.contentLayoutGuide.topAnchor,constant:20),content.bottomAnchor.constraint(equalTo:scroll.contentLayoutGuide.bottomAnchor,constant:-28),content.widthAnchor.constraint(equalTo:scroll.frameLayoutGuide.widthAnchor,constant:-44)])

        let title=label("オカマ読み上げ\nスッキリアプリ",size:30,weight:.heavy,color:.white)
        title.accessibilityTraits.insert(.header)
        title.layer.shadowColor=UIColor.black.cgColor
        title.layer.shadowOpacity=0.6
        title.layer.shadowRadius=10
        title.layer.shadowOffset=CGSize(width:0,height:2)
        content.addArrangedSubview(title)

        let startTitle=label("画面配信をはじめる",size:20,weight:.bold,color:.white)
        startTitle.accessibilityTraits.insert(.header)
        let startHelp=label("配信アイコンをタップ",size:14,weight:.medium,color:.white)
        let startLabels=UIStackView(arrangedSubviews:[startTitle,startHelp])
        startLabels.axis = .vertical
        startLabels.spacing=6
        let action=UIStackView(arrangedSubviews:[startLabels])
        action.axis = .horizontal
        action.alignment = .center
        action.spacing=12
        action.isLayoutMarginsRelativeArrangement=true
        action.layoutMargins=UIEdgeInsets(top:12,left:16,bottom:12,right:12)
        action.backgroundColor=pink
        action.layer.cornerRadius=20
        let instructions=label("「ブロードキャストを開始」を押すと開始の声が流れます。その後、GRAVITYのルームを開きます。",size:15,weight:.medium,color:ink)
        if let extensionID=bundledUploadIdentifier(applicationURL:Bundle.main.bundleURL) {
            let picker=RPSystemBroadcastPickerView(frame:CGRect(x:0,y:0,width:60,height:60))
            picker.preferredExtension=extensionID
            picker.showsMicrophoneButton=false
            picker.backgroundColor = .white
            picker.layer.cornerRadius=30
            picker.translatesAutoresizingMaskIntoConstraints=false
            picker.widthAnchor.constraint(equalToConstant:60).isActive=true
            picker.heightAnchor.constraint(equalToConstant:60).isActive=true
            action.addArrangedSubview(picker)
        } else {
            startHelp.text="配信機能を開けません"
            instructions.text="配信拡張を含むアプリをインストールし、もう一度お試しください。"
        }
        let stop=label("停止するには、iPhoneの画面配信表示かコントロールセンターを開きます。",size:14,weight:.regular,color:ink)
        let note=label("読み上げは自分用です。",size:14,weight:.semibold,color:ink)
        let main=UIStackView(arrangedSubviews:[action,instructions,stop,note])
        main.axis = .vertical
        main.spacing=14
        content.addArrangedSubview(card(main,color:UIColor.white.withAlphaComponent(0.97)))

        let diagnose=UIButton(type:.system)
        var configuration=UIButton.Configuration.tinted()
        configuration.title="読まれないときの確認"
        configuration.titleLineBreakMode = .byWordWrapping
        configuration.image=UIImage(systemName:"speaker.wave.2")
        configuration.imagePadding=8
        configuration.baseForegroundColor=pink
        configuration.baseBackgroundColor=UIColor(red:1,green:0.94,blue:0.96,alpha:1)
        diagnose.configuration=configuration
        diagnose.heightAnchor.constraint(greaterThanOrEqualToConstant:48).isActive=true
        diagnose.accessibilityHint="音声テストとスクリーンショットの読み取り結果を確認できます"
        diagnose.addTarget(self,action:#selector(openDiagnostics),for:.touchUpInside)
        content.addArrangedSubview(diagnose)
        let privacy=label("画面やコメントは保存・送信しません。",size:13,weight:.medium,color:.white)
        content.addArrangedSubview(privacy)
        if let version=Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String {
            content.addArrangedSubview(label("バージョン \(version)",size:12,weight:.medium,color:.white))
        }
        // No animated background. Release the decoded photograph while GRAVITY is
        // foreground; the broadcast extension never bundles or loads this asset.
        observers.append(NotificationCenter.default.addObserver(forName:UIApplication.didEnterBackgroundNotification,object:nil,queue:.main) { [weak self] _ in self?.photograph.image=nil })
        observers.append(NotificationCenter.default.addObserver(forName:UIApplication.willEnterForegroundNotification,object:nil,queue:.main) { [weak self] _ in self?.loadPhoto() })
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews();CATransaction.begin();CATransaction.setDisableActions(true);shade.frame=photograph.bounds;CATransaction.commit()
    }
    @objc private func openDiagnostics() {present(DiagnosticsViewController(),animated:true)}
    private func loadPhoto() {
        if let path=Bundle.main.path(forResource:"FloralBackground",ofType:"png") {photograph.image=UIImage(contentsOfFile:path)}
    }
    private func label(_ text:String,size:CGFloat,weight:UIFont.Weight,color:UIColor)->UILabel {
        let label=UILabel();label.text=text;label.numberOfLines=0;label.textColor=color
        label.font=UIFontMetrics(forTextStyle:.body).scaledFont(for:UIFont.systemFont(ofSize:size,weight:weight));label.adjustsFontForContentSizeCategory=true
        return label
    }
    private func card(_ content:UIView,color:UIColor)->UIView {
        let card=UIView();card.backgroundColor=color;card.layer.cornerRadius=28
        card.layer.shadowColor=UIColor.black.cgColor;card.layer.shadowOpacity=0.20;card.layer.shadowRadius=16;card.layer.shadowOffset=CGSize(width:0,height:8)
        content.translatesAutoresizingMaskIntoConstraints=false;card.addSubview(content)
        NSLayoutConstraint.activate([content.leadingAnchor.constraint(equalTo:card.leadingAnchor,constant:20),content.trailingAnchor.constraint(equalTo:card.trailingAnchor,constant:-20),content.topAnchor.constraint(equalTo:card.topAnchor,constant:22),content.bottomAnchor.constraint(equalTo:card.bottomAnchor,constant:-22)])
        return card
    }
    deinit {for observer in observers {NotificationCenter.default.removeObserver(observer)}}
}
