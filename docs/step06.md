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

攻撃した直後のほか、最初の敵や次の敵が出たときにも、同じメソッドでHP表示を更新します。

## 3. 攻撃を一瞬だけ赤く光らせる

攻撃メソッドでは、パネルの透明度を `0.5` にしてから、`setTimeout` で100ミリ秒後に `0` に戻します。前回までの `setInterval` は繰り返し用、ここで使う `setTimeout` は1回だけの予約です。

## 動作チェック

1. バトルを始めます。攻撃のたびに画面が一瞬赤くなり、敵のHPバーが縮みます。
2. 残りHPが最大HPの30%未満になるとバーが赤くなります。
3. 次の敵が現れた瞬間と、クリア後に再スタートした直後は、敵のバーが満タンの緑色になります。
