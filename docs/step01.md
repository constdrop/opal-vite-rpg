# 第1回　ブラウザでRubyを動かす

Windowsで開発環境を準備し、入力した名前を使って「ゆうきは 旅に 出た！」と表示します。OpalがRubyをJavaScriptに変換し、Viteの開発サーバーがその結果をブラウザに届けます。

## 1. 道具をそろえる

1. [RubyInstaller](https://rubyinstaller.org/downloads/)から **Ruby+Devkit** を入れます。インストーラーでRubyをPATHに追加し、最後に案内される `ridk install` で開発ツールをセットアップします。
2. [Node.js](https://nodejs.org/en/download)のWindowsインストーラーでLTS版を入れます。Node.jsはViteの実行に、同梱のnpmはパッケージの管理に使います。
3. [Git for Windows](https://git-scm.com/install/windows)を入れます。Gitを使って教材を取得し、回ごとの完成例に切り替えます。

インストール後、PowerShellを開き直して、各コマンドでバージョンが表示されることを確かめます。`npm.cmd` は、Windowsでnpmを呼び出す方法の一つです。

```powershell
ruby -v
bundle -v
node -v
npm.cmd -v
git --version
```

## 2. 教材を取得して起動する

PowerShellで、教材を置きたいフォルダに移動してから実行します。

```powershell
git clone https://github.com/constdrop/opal-vite-rpg.git
cd opal-vite-rpg
git switch step/01
bundle install
npm.cmd ci
npm.cmd run dev
```

`bundle install` は `Gemfile` を見てRubyのライブラリを入れます。`npm.cmd ci` は `package-lock.json` に記録されたNode.jsのパッケージを入れます。`bundle` が見つからない場合は、`gem install bundler` を実行してからやり直します。

起動時に表示された `Local` のURLをブラウザで開きます。PowerShellで `Ctrl+C` を押すと開発サーバーを止められます。

## 3. 名前を表示する仕組みを読む

[index.html](../index.html) が入力欄とボタンを用意し、[app/main_loader.js](../app/main_loader.js) を通じて [app/main.rb](../app/main.rb) を読み込みます。Rubyはボタンがクリックされたときに入力欄の値を読み取ります。

`app/main.rb` の最初では、ブラウザの画面から操作したい要素を探します。たとえば `player-name` は、HTMLの入力欄につけた `id` です。`getElementById` はその `id` を探し、見つかった入力欄を `player_name_input` に入れます。

```ruby
message_div = `document.getElementById('message-area')`
button = `document.getElementById('action-button')`
player_name_input = `document.getElementById('player-name')`
```

`addEventListener` は、クリックなどの出来事（イベント）が起きたときに実行する処理を登録します。次はボタンを押すたびに実行される部分です。

```ruby
  player_name = `#{player_name_input}.value.trim()`

  # Rubyのコードでメッセージを作成
  greeting = "#{player_name}は 旅に 出た！"

  # 画面を書き換える
  `#{message_div}.innerText = #{greeting}`
```

1. 1行目の `=` は、右側で読み取った値を左側の変数に入れます。`.value` で入力欄の文字を読み、`.trim()` で前後の空白を取り除きます。
2. `greeting` に表示する文章を入れます。Rubyの文字列の中に `#{player_name}` と書くと、入力された名前がそこに入ります。
3. `innerText` に `greeting` を渡すと、`message-area` で表示していた文字が新しい文章に置き換わります。

バッククォートで囲んだ部分は、Opalがブラウザで実行するJavaScriptです。その中の `#{...}` にはRubyの値を渡せます。たとえば3番目の処理では、Rubyで作った文章をJavaScriptが画面に書き込みます。

## 動作チェック

1. 名前欄に「ゆうき」と入力して「冒険に出る！」を押します。
2. 画面に「ゆうきは 旅に 出た！」と表示されることを確かめます。
3. 名前を「さくら」に変えてもう一度押し、新しい名前で表示されることを確かめます。

## チャレンジ

- **冒険の行き先**　`greeting` の文章を変えて、勇者が森や洞窟へ向かうようにしましょう。誰の冒険か分かるように、入力した名前も表示します。
- **ボタンを自分の言葉にする**　`index.html` のボタンに表示される文字を変えましょう。新しい表示のボタンで、同じように冒険を始められるか確かめます。

次の回へ進むときは開発サーバーを止め、編集した内容を残す場合はコミットするなどして保存してから、次のブランチに切り替えます。
