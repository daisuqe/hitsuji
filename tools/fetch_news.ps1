# ほのぼのニュースの見出しを Google ニュース(RSS) から集めて news.js に書き出す
# タスク「HitsujiNews」が3時間ごとに実行する。失敗したときは前回の news.js を残す
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$app = Split-Path $PSScriptRoot -Parent

# さがす言葉
$queries = 'ほっこり', '赤ちゃん 動物園', '水族館 赤ちゃん', '見ごろ 花', '猫 かわいい', '犬 癒やし', '園児 笑顔', 'ひつじ 牧場', 'カピバラ', 'パンダ', '季節の風物詩', '動物園 公開', '水族館 正月', '幼稚園 餅つき', '白鳥 飛来', '見頃 梅', '動物園 干支', '子ヤギ OR 子羊 誕生', '動物 仲良し'
# 主役（どれか1つが必ず入っている）
$who = '動物園|水族館|牧場|動物公園|どうぶつ|アニマル|赤ちゃん|ひな|ヒナ|子犬|子猫|子牛|子馬|子羊|ひつじ|羊|ヒツジ|ヤギ|カピバラ|パンダ|ペンギン|コアラ|アルパカ|カワウソ|ラッコ|アザラシ|イルカ|ゾウ|キリン|トラ(?!ック|ブル|イ|ン)|ライオン|ウサギ|うさぎ|ハムスター|フクロウ|白鳥|ハクチョウ|犬|猫|ネコ|柴|園児|幼稚園|保育園|小学生|見ごろ|見頃|満開|開花|梅|桜(?!井|田|木|庭|坂)|菜の花|ひまわり|紅葉|イルミネーション|初雪|風物詩|ゆず湯|餅つき|もちつき|えと|干支|初日の出|門松'
# ほのぼのした様子（どれか1つが必ず入っている）
$good = '赤ちゃん|誕生|命名|愛称|すくすく|かわい|可愛|カワイイ|ほっこり|癒|いやし|まったり|のんびり|いい湯|温泉|スヤスヤ|見ごろ|見頃|満開|開花|咲|笑顔|ほのぼの|仲良|なかよし|もふもふ|モフモフ|風物詩|ゆず湯|餅つき|もちつき|えと|干支|お披露目|お目見え|イルミネーション|初雪|にっこり|うっとり|絶景|縁起|幸せ|しあわせ|ほほえ|微笑|引き継ぎ|引継ぎ|楽し|にぎわ|よちよち|仲間入り|すてき|素敵|きれい|元気'
# 1つでも入っていたら外す言葉
$bad = '死|亡|殺|事故|事件|逮捕|容疑|被告|裁判|訴|判決|虐待|遺棄|放置|暴|襲|被害|火災|火事|全焼|地震|津波|台風|豪雨|避難|災害|警報|重傷|けが|怪我|負傷|病|がん|感染|コロナ|インフル|手術|余命|闘|保護犬|保護猫|多頭|捨て|悲|涙|号泣|別れ|お別れ|最後|閉園|閉館|閉店|引退|返還|戦|軍|ミサイル|攻撃|侵攻|政|首相|大統領|選挙|議員|知事|党|炎上|批判|謝罪|不倫|離婚|熱愛|破局|妊娠|結婚|詐欺|盗|違反|詐|脱走|逃走|クマ|熊|駆除|絶滅|危機|危険|注意|怖|恐|ホラー|苦|倒産|値上げ|株|投資|殺処分|行方不明|不明|遭難|虐|いじめ|美女|グラビア|水着|セクシー|胸|セール|クーポン|割引|OFF|発売|プレゼント|キャンペーン|ランキング|占い|無料|円|アニメ|声優|アイドル|漫画|マンガ|ドラマ|映画|女優|俳優|芸人|タレント|モデル|試合|選手|ゲーム|配信|画像|写真\d|動画|まとめ|【PR】|求人|レシピ|募集|通販|グッズ|ぬいぐるみ|債|外交|為替|皇室|皇族|スマホ|パズル|アプリ|楽天|ポイント|モチーフ|ショット|ファン|メンバー|購入|商品|登録|報道|最悪|違和感|競争|『|SEVEN|退職|退園|ネット|共演|出演|歌手|投稿|フォロワー|SNS|バズ|万人|インスタ|といえば|おすすめ|オススメ|\d選|とは|理由|中止|休園|休止|不足|減少|課題|問題|対策|調査|研究|増税|訃|供養|追悼|老衰|輸|市場|価格|ロボット|AI|ドーナツ|スイーツ|カフェ|ホテル|番組|視聴者|＜'
# 前向きでない言葉（けが・怒り・さびしさ・心配ごとなど）。これも1つでも入っていたら外す
$gloomy = 'ケガ|怪我|重篤|重症|瀕死|骨|肉|血|奇跡|回復|復活|治療|入院|障害|難病|ガン|衰弱|高齢|介護|看取|怒|激|叫|泣|寂|淋|さみし|さびし|哀|孤独|ひとりぼっち|心配|不安|悩|困|迷|保護|救|助け|レスキュー|密猟|違法|失踪|逃|噛|かみつ|嫌|ダメ|失敗|残念|ショック|衝撃|驚愕|絶句|騒|壊|破|損|罰|禁止|制限|延期|休業|停電|寒波|大雪|猛暑|熱中症|渋滞|遅|負|敗|切な|つらい|辛|痛|傷|毒|臭|汚|ゴミ|ごみ|獄|呪|霊|葬|墓|喪|さよなら|サヨナラ|卒業|見納め|ラスト|最期|旅立|天国|虹の橋|苦情|物議|疑|異変|貧|飢|痩|やせ|肥満|トラブル|ピンチ|危|壮絶|過酷|厳し|じとっ|無表情|塩対応|初売り|福袋|営業|💢|😢|😭|😡|💀|😱'
$badMedia = 'ウォーカープラス|PR TIMES|アットプレス|ドリームニュース|Amazon|楽天|価格|ファミ通|ORICON|オリコン|モデルプレス|YouTube|BuzzFeed|ABEMA|女性自身|文春|新潮|アサ芸|日刊ゲンダイ|東スポ'

$year = (Get-Date).Year
$items = @(); $ok = 0
foreach ($q in $queries) {
  try {
    $u = 'https://news.google.com/rss/search?q=' + [uri]::EscapeDataString("$q when:3d") + '&hl=ja&gl=JP&ceid=JP:ja'
    $wc = New-Object Net.WebClient; $wc.Encoding = [Text.Encoding]::UTF8; $wc.Headers['User-Agent'] = 'Mozilla/5.0 (RSS reader)'
    $xml = New-Object Xml.XmlDocument; $xml.XmlResolver = $null; $xml.LoadXml($wc.DownloadString($u)); $ok++
    foreach ($i in $xml.SelectNodes('//item')) {
      $src = $i.SelectSingleNode('source').InnerText.Trim()
      $t = $i.SelectSingleNode('title').InnerText.Trim()
      if ($t.EndsWith(" - $src")) { $t = $t.Substring(0, $t.Length - $src.Length - 3) }
      $t = ($t -replace '\s*[（(][^（()）]*(新聞|ニュース|通信|放送|テレビ|NEWS|news)[^（()）]*[)）]\s*$', '' -replace '\s*[|｜].*$', '' -replace '\s+', ' ').Trim()
      $link = $i.SelectSingleNode('link').InnerText.Trim(); $d = [datetime]::Parse($i.SelectSingleNode('pubDate').InnerText)
      if ("$t$src" -match '[\uAC00-\uD7AF]') { continue }
      if ($t.Length -lt 10 -or $t.Length -gt 52) { continue }
      if ($t -notmatch $who -or $t -notmatch $good -or $t -match $bad -or $t -match $gloomy -or $src -match $badMedia -or $link -notmatch '^https://') { continue }
      if ($d -lt (Get-Date).AddDays(-3)) { continue }
      $old = [regex]::Matches($t, '20\d\d') | Where-Object { [int]$_.Value -lt $year }; if ($old) { continue } # 昔の記事の出し直し
      $items += [pscustomobject]@{ t = $t; s = $src; u = $link; d = $d.ToString('yyyy-MM-dd HH:mm') }
    }
  } catch { }
  Start-Sleep -Milliseconds 400
}
if ($ok -eq 0) { exit 1 }

# 新しい順に、似た見出しと同じ媒体の偏りを除いて30件まで
$pairs = { param($s) $h = @{}; for ($k = 0; $k -lt $s.Length - 1; $k++) { $h[$s.Substring($k, 2)] = 1 }; $h }
$keep = @(); $grams = @(); $per = @{}
foreach ($i in ($items | Sort-Object d -Descending)) {
  if ($per[$i.s] -ge 4) { continue }
  $g = & $pairs $i.t; $dup = $false
  foreach ($o in $grams) { $c = 0; foreach ($k in $g.Keys) { if ($o.ContainsKey($k)) { $c++ } }; if ($c / [Math]::Min($g.Count, $o.Count) -gt .45) { $dup = $true; break } }
  if ($dup) { continue }
  $keep += $i; $grams += $g; $per[$i.s]++
  if ($keep.Count -ge 30) { break }
}
if ($keep.Count -eq 0) { exit 2 }
$json = ConvertTo-Json -Compress -InputObject @{ at = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss'); items = @($keep) }
$tmp = Join-Path $app 'news.js.tmp'
[IO.File]::WriteAllText($tmp, "window.NEWS_LIVE=$json;`n", (New-Object Text.UTF8Encoding $false))
Move-Item -Force $tmp (Join-Path $app 'news.js')
