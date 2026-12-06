# GRAVITY コメント読み上げ（iPhone版）

画面配信を使い、ルームのコメントを自分用に読み上げます。iOS 16以降に対応します。

[最新版と導入・操作手順](gravity-iphone/README.md) ／ [Windowsでの署名と導入](gravity-iphone/WINDOWS.md)

---

# GRAVITY コメント読み上げ（Mac用初版）

[起動ランチャー付きZIPを保存](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/GRAVITY_Reader_Mac_Source_v0.1.zip) — 展開して「起動.command」を開きます。macOS14以降・初回はApple Command Line Toolsが必要です。

[操作手順と確認範囲](gravity-reader/README.md)。コメント処理30テストと模擬再生は検証済み。Mac上のビルド・画面OCR・音声出力、iPhone／ROOMへの送信は実機確認待ちです。ROOMは音声出力先の選択であり、iPhoneに自動送信する機能ではありません。

---

# ドゥメルスマン「アンダンテとボレロ」ピアノ伴奏・全曲版

1866年 Adolphe Sax A.S.164／IMSLP #567628 の総譜全6ページを採譜した、B♭テナーサックス用のピアノ伴奏です。冒頭の弱起から最終二重線まで収録し、サックスの音は含みません。

## まず音源を保存する

リンクを開いて保存してください。ZIPを開いたときの「プレビュー未対応」は再生画面ではありません。保存・展開して、中のMP3またはWAVを開いてください。

|版|MP3だけ保存|WAV・MP3・MIDI・MusicXMLのZIP|
|---|---|---|
|A 表現・速度変化あり（約3分06秒）|[MP3](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_original_performance.mp3)|[A 全曲セット](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_full_A.zip)|
|B 各区間一定テンポ（約3分06秒）|[MP3](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_practice_stable.mp3)|[B 全曲セット](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_full_B.zip)|
|C Bの80％テンポ（約3分52秒）|[MP3](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_practice_80percent.mp3)|[C 全曲セット](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_full_C.zip)|

- [3版まとめて保存：MP3・MIDI・MusicXML・報告](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_full_MP3_MIDI_XML.zip)
- [採譜・小節検査・テンポ時刻・スクリプトの検証資料](https://github.com/nyokki519/POPI/raw/refs/heads/main/downloads/Demersseman_full_knowledge.zip)
- [制作・検証報告を読む](downloads/Demersseman_full_report.md)

WAVは44.1kHz／24bit、MP3は320kbps。全WAVをまとめるとGitHubの1ファイル上限を超えるため、版ごとの独立ZIPにしています。分割アーカイブの結合操作は不要です。

## 確認範囲と演奏設定

原譜管理0–95の96区間（弱起・自由カデンツァを含む）、左右手の音価検査192件。採譜・独立照合で見つかった訂正を反映。MusicXML音符2574、タイ結合後MIDI打鍵2561、音程・開始位置・長さの変換一致と全音声デコードを検査。

原譜に数値テンポはありません。承認された制作値：Andante付点四分50、Allegretto四分100、Boléro四分120、Presto四分160。カデンツァは固定待機、トリルの速さは演奏上の選択です。詳細な秒数・解釈・検査範囲は報告に記載しています。歴史的演奏や数値テンポの唯一の再現を保証するものではありません。

Salamander Grand Piano：Alexander Holm／FreePats Roberto、CC BY 3.0。ピアノのみ、リバーブ・コーラスなし。

以前のexcerpt・revision_auditファイルは旧試作品／途中報告です。今回の全曲版はファイル名に `full` が付いたセットを使用してください。
