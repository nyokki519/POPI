# オカマ読み上げスッキリアプリ v0.9

iPhoneでGRAVITYのルームコメントを自分用に読み上げます。Macからの導入は下記、Windowsからの導入は [Windows向け手順](WINDOWS.md) を参照してください。

[Mac・Xcode向けソースZIP](https://github.com/nyokki519/POPI/raw/refs/heads/main/gravity-iphone/dist/Okama-Sukkiri-v0.9-source.zip) ／ [Windows向け署名前IPA](https://github.com/nyokki519/POPI/raw/refs/heads/main/gravity-iphone/dist/Okama-Sukkiri-iPhone-unsigned.ipa)

[起動画面](preview-v0.9.jpg) ／ [検証記録](validation.json)

## 開始・停止

1. アプリ上部の配信アイコンをタップし、「ブロードキャストを開始」を押します。
2. 開始の声が聞こえたら、GRAVITYのルームを開きます。
3. 停止はiPhoneの画面配信表示、またはコントロールセンターから行います。

聞こえないときは、画面配信を停止してからアプリの「読まれないときの確認」を開きます。音声だけのテストと、スクリーンショットから認識したコメントの確認ができます。

## 読み上げの対象と負荷

- 色の付いた吹き出しの本文を優先します。透明な欄でも、左側の画像とほかのコメント行の並びが一致するときは本文候補にします。
- 本文候補の範囲に収まる文字を選びます。キーボードや操作欄を除外し、重なった候補で同じ認識行を二重に読み上げないようにします。
- 同じ縮小画像では、領域の再判定とOCRを省略します。縮小で消える細かな文字の変化も確認できるよう、端末温度が通常のときだけ候補の認識結果を45秒以上空けて再確認します。1回の確認につきOCRは範囲を絞った1回までで、長辺1000・22万画素以下です。確認は通常3秒以上の間隔を空け、処理時間と発熱に応じて間隔を広げます。
- 透明な欄で配置の手がかりが不足する場合や短時間で消える発言は見逃すことがあります。コメントと同じ見た目の案内は読み上げる場合があります。

## Macからの導入・更新

フルZIPを展開し、新しい `GravityReader.xcodeproj` を開きます。

1. `GravityReader` と `Upload` 両ターゲットの Signing & Capabilities → Team に自分のPersonal Teamを設定します。
2. 古いXcodeでdevice support files不足が出る場合は、実行先を **Any iOS Device (arm64)** にし、Product → Buildを実行します。
3. Product → Show Build Folder in Finder → Products → **Debug-iphoneos** の `GravityReader.app` を探します。
4. ⌘＋Shift＋2 → 接続したiPhoneを選び、ロック解除した状態で `.app` をInstalled Appsへドラッグします。必要ならiPhoneの設定 → 一般 → VPNとデバイス管理から自分の開発者を信頼します。

無料署名には期限があります。別のiPhoneにも、その端末用の署名が必要です。Windowsは [WINDOWS.md](WINDOWS.md) のAltStore Classicによる署名手順を使用します。署名前IPAを直接開いてもインストールできません。

## 確認範囲

実際のiPhoneでのGRAVITYの操作感、発熱、コメントの精度と音声出力は実機確認が必要です。合成画像のテストは文字認識の回帰と処理時間を比較するためのものです。実機で比較するときは、同じ端末・同じルームで読み上げを停止した状態と開始した状態を比較し、読まれなかった発言・余計に読まれた文字・操作の重さを確認してください。

Apple CIの合成画面では、同じ画面を処理する時間の中央値はv0.8の5.18msからv0.9の4.41msになりました。3件の本文をキャッシュなしで認識するケースでは0.55秒から0.68秒でした。透明な本文を補う場面を含め、画面の内容によって処理時間は変わります。

画面や認識文字は保存・送信しません。ログに記録するのは件数、処理時間、温度状態、音声の開始・完了状態です。読み上げ音声のルーム送出は未対応です。

## 開発

```
bash scripts/test-core.sh
python3 scripts/generate-project.py
```

Apple環境では `bash scripts/test-native.sh`。CIはアプリと拡張の両方をビルドします。旧版の判定経路はテストで明示して使用できます。Xcode 14.2でのネイティブビルドは未確認です。
