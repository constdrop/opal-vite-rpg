# 第6回　DOM操作でHPバーを描く

敵のHPをバーの長さと色で表示し、攻撃したときに画面を一瞬赤くします。DOMは、ブラウザがHTMLの要素をプログラムから扱えるようにした仕組みです。

## 起動する

```powershell
git switch step/06
npm.cmd run dev
```

バーと赤いパネルは [index.html](../index.html)、値の計算と表示の更新は [app/main.rb](../app/main.rb) にあります。

## 1. HTMLの要素を探す

`index.html` の `enemy-hp-bar` は、灰色の枠の中で伸び縮みする要素です。`flash-panel` は、普段は透明な赤いパネルです。Rubyから `document.getElementById` を呼び、HTMLの `id` で要素を探します。

```ruby
@hp_bar = `document.getElementById('enemy-hp-bar')`
@flash_panel = `document.getElementById('flash-panel')`
```

## 2. 残りHPを割合にする

`Monster` を作るとき、その敵の初期HPを `@max_hp` にも保存します。次は `update_enemy_display` の中で、バーの幅を更新する部分です。

```ruby
  percentage = (enemy.hp.to_f / enemy.max_hp * 100).to_i
  `#{@hp_bar}.style.width = #{percentage} + "%"`
```

たとえば最大HP50で残りHP25なら幅は `50%` です。`to_f` によって小数を含む割り算ができ、最後の `to_i` で小数部分を切り捨てます。割合が30%未満になると赤、30%以上なら緑を表示します。

`@max_hp` は敵が登場したときのHPを覚えています。`receive_damage` で減るのは現在の `@hp` です。最大HP50の敵が満タンで出てきたときは `50 ÷ 50 × 100` で、幅は `100%` になります。`.style.width` はCSSの幅を書き換えるので、数字の末尾に `%` を付けて渡しています。

攻撃した直後のほか、最初の敵や次の敵が出たときにも、同じメソッドでHP表示を更新します。

## 3. 攻撃を一瞬だけ赤く光らせる

攻撃メソッドでは、ダメージを適用してHPの表示を更新したあと、次の2行で画面を赤く光らせます。

```ruby
  `#{@flash_panel}.style.opacity = 0.5`
  `setTimeout(function() { #{@flash_panel}.style.opacity = 0 }, 100)`
```

`opacity` は要素の不透明さを指定します。`0.5` なら赤いパネルの下にある画面も透けて見え、`0` ならパネルが見えなくなります。`setTimeout` は100ミリ秒（0.1秒）後に1回だけ処理を実行します。オートバトルを繰り返す `setInterval` と、光を消す `setTimeout` は別々の仕事をしています。

## 動作チェック

1. バトルを始めます。攻撃のたびに画面が一瞬赤くなり、敵のHPバーが縮みます。
2. 残りHPが最大HPの30%未満になるとバーが赤くなります。
3. 次の敵が現れた瞬間と、クリア後に再スタートした直後は、敵のバーが満タンの緑色になります。

## チャレンジ

- **HPバーを3色にする**　残りHPの割合に応じて、緑、黄色、赤を使い分けましょう。黄色から赤に変わる境目を自分で決め、残りHPの数字と照らし合わせます。
- **勝利のお祝い**　すべての敵を倒したときに、ログ欄の背景を金色に変えてみましょう。もう一度始めたときは通常の色に戻るようにします。
