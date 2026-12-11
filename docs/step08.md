# 第8回　CSSのクラスでピンチを知らせる

勇者のHPが20%以下になると背景が赤く明滅し、HPバーが赤くなります。「かいふく」も使いながら、スライム、ゴブリン、ドラゴンのこどもの3体を倒します。

## 起動する

```powershell
git switch step/08
npm.cmd run dev
```

ピンチ時の色とアニメーションは [index.html](../index.html)、切り替えの条件は [app/main.rb](../app/main.rb) にあります。

## 1. ピンチの見た目をCSSに用意する

`index.html` の `<style>` にあるルールの抜粋です。`#player-area.danger-state` は、IDが `player-area` で `danger-state` クラスも持つ要素に適用されます。`alternate` が付いているので、背景色が通常の色から赤へ変わり、次の1秒で通常の色へ戻ります。

```css
    #player-area.danger-state {
      animation: blink-red 1s infinite alternate;
    }

    #player-hp-bar.bar-danger {
      background-color: #f44336;
    }

    @keyframes blink-red {
      0% { background-color: #e0f0ff; }
      100% { background-color: #ffcccc; border-color: red; }
    }
```

## 2. HPに合わせてクラスを付け外しする

次は `update_player_display` の条件分岐です。`classList.add` でクラスを付け、`classList.remove` で外します。反撃、回復、リセットのたびにこのメソッドを呼ぶので、数値と見た目が一緒に切り替わります。

```ruby
  if percent <= 20
    `#{@player_area}.classList.add('danger-state')`
    `#{@player_hp_bar}.classList.add('bar-danger')`
  else
    `#{@player_area}.classList.remove('danger-state')`
    `#{@player_hp_bar}.classList.remove('bar-danger')`
  end
```

「かいふく」を押すと8〜15の回復量を選び、最大HPの50まで回復してから反撃を待ちます。ログには実際に増えたHPが表示されます。

次は `Player` の `heal` です。たとえば残りHPが47のときに10回復すると、一度57になりますが、次の行で最大HPの50に戻します。回復ボタンの処理では、回復後の50から元の47を引くので、ログには実際に増えた3が表示されます。

```ruby
  def heal(amount)
    @hp += amount
    @hp = @max_hp if @hp > @max_hp
  end
```

## 3. 敵を順番に出す

`ENEMIES` は、各モンスターの `[名前, 最大HP, 攻撃力]` を並べた配列です。`@enemy_index` は配列の位置を表し、最初は `0` です。敵を倒すたびに `1` 増やします。次のデータがあれば `show_enemy` で敵を作って名前とHPを表示し、3体とも倒したらクリアを表示します。

```ruby
def show_enemy
  @enemy = Monster.new(*ENEMIES[@enemy_index])
  update_enemy_display(@enemy)
end
```

`@enemy_index` が `0` のとき、`ENEMIES[0]` はスライムのデータです。先頭の `*` は配列の3つの値を順番に展開し、`Monster.new` に名前、HP、攻撃力として渡します。敵の反撃は攻撃力をもとに計算するので、敵を入れ替えると与えてくるダメージの範囲も変わります。

## 動作チェック

1. 勇者のHPが1〜10になると、背景が赤く明滅し、バーが赤になります。「かいふく」で11以上になった時点で、元の色に戻ります。
2. 敵を倒すと次の敵が満タンで現れます。倒した敵からは反撃を受けません。
3. 3体目を倒すとクリアが表示され、コマンドが消えます。勇者のHPが0になった場合はゲームオーバーになります。
4. リセットすると、勇者のHPが50に戻り、再び最初のスライムから戦えます。

## チャレンジ

- **4体目の敵**　`ENEMIES` に好きな名前、HP、攻撃力の敵を加えましょう。3体目を倒したあとに登場し、4体目を倒すとクリアになることを確かめます。
- **敵にもピンチの演出**　敵のHPが少ないとき、モンスターの表示を半透明にしてみましょう。次の敵が満タンで出てきたら元の見た目に戻します。
